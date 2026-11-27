#!/usr/bin/env python3
"""Event-driven auto-hide daemon for floating bottom Polybar.

Shows Polybar on bottom-edge mouse hover or herbstluftwm tag changes.
Sleeps with zero polling wakeups while hidden using an X11 InputOnly edge trigger.
"""

import ctypes
import os
import select
import signal
import subprocess
import sys
import time

PID_FILE = "/tmp/polybar-autohide.pid"


# X11 constants
INPUT_ONLY = 2
CW_OVERRIDE_REDIRECT = 1 << 9
CW_EVENT_MASK = 1 << 11
ENTER_WINDOW_MASK = 1 << 4
ENTER_NOTIFY = 7

TAG_SHOW_SECONDS = 1.8
LEAVE_GRACE_SECONDS = 0.35
VISIBLE_POLL_SECONDS = 0.15

BAR_KEEP_ZONE = {
    "laptop": 84,
    "desktop": 62,
    "mirror": 62,
}


class XSetWindowAttributes(ctypes.Structure):
    _fields_ = [
        ("background_pixmap", ctypes.c_ulong),
        ("background_pixel", ctypes.c_ulong),
        ("border_pixmap", ctypes.c_ulong),
        ("border_pixel", ctypes.c_ulong),
        ("bit_gravity", ctypes.c_int),
        ("win_gravity", ctypes.c_int),
        ("backing_store", ctypes.c_int),
        ("backing_planes", ctypes.c_ulong),
        ("backing_pixel", ctypes.c_ulong),
        ("save_under", ctypes.c_int),
        ("event_mask", ctypes.c_long),
        ("do_not_propagate_mask", ctypes.c_long),
        ("override_redirect", ctypes.c_int),
        ("colormap", ctypes.c_ulong),
        ("cursor", ctypes.c_ulong),
    ]


class XEvent(ctypes.Union):
    _fields_ = [("type", ctypes.c_int), ("pad", ctypes.c_long * 24)]


def get_monitor_rect() -> tuple[int, int, int, int]:
    out = subprocess.check_output(["herbstclient", "monitor_rect", "0"], text=True).strip()
    x, y, w, h = (int(v) for v in out.split())
    return x, y, w, h


def polybar_cmd(cmd: str) -> bool:
    res = subprocess.run(
        ["polybar-msg", "cmd", cmd],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    return res.returncode == 0


def wait_for_polybar_and_hide(timeout: float = 4.0) -> None:
    end = time.monotonic() + timeout
    while time.monotonic() < end:
        if polybar_cmd("hide"):
            return
        time.sleep(0.1)


def main() -> None:
    profile = sys.argv[1] if len(sys.argv) > 1 else "desktop"
    keep_height = BAR_KEEP_ZONE.get(profile, 64)

    with open(PID_FILE, "w", encoding="utf-8") as f:
        f.write(f"{os.getpid()}\n")

    x11 = ctypes.CDLL("libX11.so.6")
    x11.XOpenDisplay.restype = ctypes.c_void_p
    x11.XOpenDisplay.argtypes = [ctypes.c_char_p]
    x11.XDefaultScreen.argtypes = [ctypes.c_void_p]
    x11.XRootWindow.restype = ctypes.c_ulong
    x11.XRootWindow.argtypes = [ctypes.c_void_p, ctypes.c_int]
    x11.XConnectionNumber.argtypes = [ctypes.c_void_p]
    x11.XCreateWindow.restype = ctypes.c_ulong
    x11.XCreateWindow.argtypes = [
        ctypes.c_void_p,
        ctypes.c_ulong,
        ctypes.c_int,
        ctypes.c_int,
        ctypes.c_uint,
        ctypes.c_uint,
        ctypes.c_uint,
        ctypes.c_int,
        ctypes.c_uint,
        ctypes.c_void_p,
        ctypes.c_ulong,
        ctypes.POINTER(XSetWindowAttributes),
    ]
    x11.XMapRaised.argtypes = [ctypes.c_void_p, ctypes.c_ulong]
    x11.XUnmapWindow.argtypes = [ctypes.c_void_p, ctypes.c_ulong]
    x11.XRaiseWindow.argtypes = [ctypes.c_void_p, ctypes.c_ulong]
    x11.XDestroyWindow.argtypes = [ctypes.c_void_p, ctypes.c_ulong]
    x11.XFlush.argtypes = [ctypes.c_void_p]
    x11.XPending.argtypes = [ctypes.c_void_p]
    x11.XNextEvent.argtypes = [ctypes.c_void_p, ctypes.POINTER(XEvent)]
    x11.XQueryPointer.argtypes = [
        ctypes.c_void_p,
        ctypes.c_ulong,
        ctypes.POINTER(ctypes.c_ulong),
        ctypes.POINTER(ctypes.c_ulong),
        ctypes.POINTER(ctypes.c_int),
        ctypes.POINTER(ctypes.c_int),
        ctypes.POINTER(ctypes.c_int),
        ctypes.POINTER(ctypes.c_int),
        ctypes.POINTER(ctypes.c_uint),
    ]
    x11.XCloseDisplay.argtypes = [ctypes.c_void_p]

    dpy = x11.XOpenDisplay(None)
    if not dpy:
        sys.exit(1)

    screen = x11.XDefaultScreen(dpy)
    root = x11.XRootWindow(dpy, screen)
    x11_fd = x11.XConnectionNumber(dpy)

    mon_x, mon_y, mon_w, mon_h = get_monitor_rect()
    trigger_h = 2
    keep_top_y = mon_y + mon_h - keep_height

    attrs = XSetWindowAttributes()
    attrs.override_redirect = 1
    attrs.event_mask = ENTER_WINDOW_MASK

    trigger = x11.XCreateWindow(
        dpy,
        root,
        mon_x,
        mon_y + mon_h - trigger_h,
        mon_w,
        trigger_h,
        0,
        0,
        INPUT_ONLY,
        None,
        CW_OVERRIDE_REDIRECT | CW_EVENT_MASK,
        ctypes.byref(attrs),
    )

    hc_proc = subprocess.Popen(
        ["herbstclient", "--idle", "(tag_changed|focus_changed)"],
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
        text=True,
        bufsize=1,
    )
    assert hc_proc.stdout is not None
    hc_fd = hc_proc.stdout.fileno()

    running = True

    def handle_stop(_signum: int, _frame: object) -> None:
        nonlocal running
        running = False

    signal.signal(signal.SIGTERM, handle_stop)
    signal.signal(signal.SIGINT, handle_stop)

    wait_for_polybar_and_hide()
    x11.XMapRaised(dpy, trigger)
    x11.XFlush(dpy)

    visible = False
    tag_deadline = 0.0
    left_zone_since = 0.0

    def pointer_in_zone() -> bool:
        r_ret = ctypes.c_ulong()
        c_ret = ctypes.c_ulong()
        rx = ctypes.c_int()
        ry = ctypes.c_int()
        wx = ctypes.c_int()
        wy = ctypes.c_int()
        mask = ctypes.c_uint()
        ok = x11.XQueryPointer(
            dpy,
            root,
            ctypes.byref(r_ret),
            ctypes.byref(c_ret),
            ctypes.byref(rx),
            ctypes.byref(ry),
            ctypes.byref(wx),
            ctypes.byref(wy),
            ctypes.byref(mask),
        )
        if not ok:
            return False
        return (mon_x <= rx.value < mon_x + mon_w) and (ry.value >= keep_top_y)

    def show_bar() -> None:
        nonlocal visible, left_zone_since
        if not visible:
            x11.XUnmapWindow(dpy, trigger)
            x11.XFlush(dpy)
            polybar_cmd("show")
            visible = True
            left_zone_since = 0.0

    def hide_bar() -> None:
        nonlocal visible, tag_deadline, left_zone_since
        if visible:
            polybar_cmd("hide")
            x11.XMapRaised(dpy, trigger)
            x11.XFlush(dpy)
            visible = False
            tag_deadline = 0.0
            left_zone_since = 0.0

    event = XEvent()

    try:
        while running:
            timeout = VISIBLE_POLL_SECONDS if visible else None
            try:
                readable, _, _ = select.select([x11_fd, hc_fd], [], [], timeout)
            except InterruptedError:
                continue

            if x11_fd in readable:
                while x11.XPending(dpy) > 0:
                    x11.XNextEvent(dpy, ctypes.byref(event))
                    if event.type == ENTER_NOTIFY:
                        show_bar()

            if hc_fd in readable:
                line = hc_proc.stdout.readline()
                if not line:
                    break
                if line.startswith("tag_changed"):
                    tag_deadline = max(tag_deadline, time.monotonic() + TAG_SHOW_SECONDS)
                    show_bar()
                elif not visible:
                    x11.XRaiseWindow(dpy, trigger)
                    x11.XFlush(dpy)

            if visible:
                now = time.monotonic()
                if pointer_in_zone():
                    left_zone_since = 0.0
                elif now >= tag_deadline:
                    if left_zone_since == 0.0:
                        left_zone_since = now
                    elif now - left_zone_since >= LEAVE_GRACE_SECONDS:
                        hide_bar()
    finally:
        hc_proc.terminate()
        try:
            hc_proc.wait(timeout=1.0)
        except subprocess.TimeoutExpired:
            hc_proc.kill()
        x11.XDestroyWindow(dpy, trigger)
        x11.XCloseDisplay(dpy)
        try:
            os.remove(PID_FILE)
        except OSError:
            pass


if __name__ == "__main__":
    main()
