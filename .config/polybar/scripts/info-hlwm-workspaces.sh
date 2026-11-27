#!/usr/bin/env bash
# Catppuccin Mocha Mauve compact rounded-rectangle workspace badges for herbstluftwm

BAR_BG="#181825"
LEFT_CAP=""
RIGHT_CAP=""

render_badge() {
    local name="$1"
    local bg="$2"
    local fg="$3"
    printf '%%{A1:herbstclient use %s:}%%{T4}%%{F%s}%s%%{F-}%%{T-}%%{B%s}%%{o%s}%%{+o}%%{u%s}%%{+u}%%{T3}%%{F%s}%s%%{F-}%%{T-}%%{-u}%%{-o}%%{B-}%%{T4}%%{F%s}%s%%{F-}%%{T-}%%{A} ' \
        "$name" "$bg" "$LEFT_CAP" "$bg" "$BAR_BG" "$BAR_BG" "$fg" "$name" "$bg" "$RIGHT_CAP"
}

herbstclient --idle "tag_*" 2>/dev/null | {
    while true; do
        IFS=$'\t' read -ra tags <<< "$(herbstclient tag_status)"
        out=""
        for i in "${tags[@]}"; do
            state="${i:0:1}"
            name="${i:1}"
            case "$state" in
                '#')
                    # Active tag on focused monitor (Mauve badge, Crust bold glyph)
                    out+="$(render_badge "$name" "#cba6f7" "#11111b")"
                    ;;
                ':')
                    # Occupied tag (Surface0 badge, Text glyph)
                    out+="$(render_badge "$name" "#313244" "#cdd6f4")"
                    ;;
                '!')
                    # Urgent tag (Red badge, Crust bold glyph)
                    out+="$(render_badge "$name" "#f38ba8" "#11111b")"
                    ;;
                '-')
                    # Visible on unfocused monitor (Surface1 badge, Subtext1 glyph)
                    out+="$(render_badge "$name" "#45475a" "#bac2de")"
                    ;;
                *)
                    # Empty tag (minimal Overlay0 glyph)
                    out+="%{A1:herbstclient use ${name}:}%{O4}%{F#6c7086}${name}%{F-}%{O4}%{A} "
                    ;;
            esac
        done
        printf '%s\n' "$out"
        read -r || break
    done
} 2>/dev/null
