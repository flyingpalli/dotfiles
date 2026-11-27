#!/usr/bin/env python3
"""Switch display profiles (laptop, desktop, mirror) without dirtying git."""

from argparse import ArgumentParser
from pathlib import Path
import os


PROFILES = {
    "laptop": {
        "rofi_dpi": 169,
        "rofi_font": "Inter Medium 13",
        "rofi_width": "520px",
        "rofi_y_offset": "220px",
        "alacritty_font": 14.0,
    },
    "desktop": {
        "rofi_dpi": 96,
        "rofi_font": "Inter Medium 12",
        "rofi_width": "580px",
        "rofi_y_offset": "140px",
        "alacritty_font": 14.0,
    },
    "mirror": {
        "rofi_dpi": 130,
        "rofi_font": "Inter Medium 13",
        "rofi_width": "540px",
        "rofi_y_offset": "140px",
        "alacritty_font": 16.0,
    },
}


def main() -> None:
    parser = ArgumentParser(prog="switcher.py")
    parser.add_argument("value", type=str, choices=sorted(PROFILES.keys()))
    args = parser.parse_args()
    profile = args.value.lower()
    cfg = PROFILES[profile]

    cache_dir = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache"))
    cache_dir.mkdir(parents=True, exist_ok=True)

    (cache_dir / "hlwm-profile").write_text(f"{profile}\n", encoding="utf-8")

    rofi_profile = (
        f"configuration {{\n"
        f"    dpi: {cfg['rofi_dpi']};\n"
        f"    font: \"{cfg['rofi_font']}\";\n"
        f"}}\n"
        f"window {{\n"
        f"    width: {cfg['rofi_width']};\n"
        f"    y-offset: {cfg['rofi_y_offset']};\n"
        f"}}\n"
    )
    (cache_dir / "rofi-profile.rasi").write_text(rofi_profile, encoding="utf-8")

    alacritty_font = f"[font]\nsize = {cfg['alacritty_font']}\n"
    (cache_dir / "alacritty-font.toml").write_text(alacritty_font, encoding="utf-8")


if __name__ == "__main__":
    main()
