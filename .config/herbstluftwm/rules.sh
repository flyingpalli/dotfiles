#!/usr/bin/env bash
# Shared herbstluftwm window rules

# Allow existing apps (browser links, clicked notifications) to switch tags and focus
hc set focus_stealing_prevention off

hc unrule -F
hc rule focus=on switchtag=on
hc rule floatplacement=smart

hc rule windowtype~'_NET_WM_WINDOW_TYPE_(DIALOG|UTILITY|SPLASH)' floating=on
hc rule windowtype='_NET_WM_WINDOW_TYPE_DIALOG' focus=on
hc rule windowtype~'_NET_WM_WINDOW_TYPE_(NOTIFICATION|DOCK|DESKTOP)' manage=off

# Picture-in-Picture floating
hc rule title~'Picture-in-Picture' floating=on floatplacement=smart

# Zoom screen share overlays
hc rule instance~'cpt_frame_window|cpt_frame_xcb_window' manage=off
hc rule class~'zoom|Zoom' floating=on

# Spotifast on last tag
hc rule class~'[Ss]potifast' tag="ι"
