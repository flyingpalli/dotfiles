#!/usr/bin/env bash
# Catppuccin Mocha Mauve herbstluftwm theme

GAP="${HLWM_GAP:-10}"
BORDER="${HLWM_BORDER:-2}"
TITLE_PX="${HLWM_TITLE_PX:-13}"

hc attr theme.tiling.reset 1
hc attr theme.floating.reset 1

# Frame styling (subtle Mauve outline only when empty/split)
hc set frame_border_active_color '#cba6f7'
hc set frame_border_normal_color '#313244'
hc set frame_bg_active_color '#cba6f718'
hc set frame_bg_normal_color '#1e1e2e00'
hc set frame_border_width 0
hc set always_show_frame off
hc set frame_bg_transparent on
hc set frame_transparent_width 0
hc set frame_gap 0

# Clean modern borders (Mauve active, Surface0 normal, Red urgent)
hc attr theme.border_width "$BORDER"
hc attr theme.floating.border_width "$BORDER"
hc attr theme.inner_width 0
hc attr theme.outer_width 0
hc attr theme.floating.outer_width 0

hc attr theme.active.color '#cba6f7'
hc attr theme.normal.color '#313244'
hc attr theme.urgent.color '#f38ba8'
hc attr theme.background_color '#1e1e2e'

# Hide bulky titlebars on normal tiled windows, show cleanly only for tabbed frames
hc attr theme.title_height "$((TITLE_PX + 8))"
hc attr theme.title_when multiple_tabs
hc attr theme.title_align center
hc attr theme.title_font "Inter:style=SemiBold:pixelsize=${TITLE_PX}"
hc attr theme.title_depth 5
hc attr theme.title_color '#11111b'
hc attr theme.normal.title_color '#cdd6f4'
hc attr theme.urgent.title_color '#11111b'
hc attr theme.tab_color '#181825'
hc attr theme.tab_outer_color '#313244'
hc attr theme.tab_title_color '#a6adc8'

# Clean gaps (collapse gracefully when only one window is open)
hc set window_gap "$GAP"
hc set frame_padding 0
hc set smart_window_surroundings on
hc set smart_frame_surroundings on
hc set mouse_recenter_gap 0
hc set tree_style '╾│ ├└╼─┐'
