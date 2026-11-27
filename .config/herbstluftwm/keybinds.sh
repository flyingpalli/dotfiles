#!/usr/bin/env bash
# Shared herbstluftwm keybindings and mouse bindings

hc keyunbind --all

Mod=Mod4

# Core session and launchers
hc keybind $Mod-Shift-q quit
hc keybind $Mod-Shift-r reload
hc keybind $Mod-x close
hc keybind $Mod-Return spawn "${TERMINAL:-alacritty}"
hc keybind $Mod-p spawn rofi -show drun
hc keybind $Mod-s spawn flameshot gui
hc keybind $Mod-n spawn /home/paskal/py_envs/bin/python /home/paskal/scripts/herbstluftwm/networkmanager_dmenu
hc keybind $Mod-c spawn /home/paskal/scripts/herbstluftwm/windowmenu.sh
hc keybind $Mod-b spawn /home/paskal/.local/bin/rofi-bluetooth
hc keybind $Mod-e spawn rofi -show power-menu -modi power-menu:/home/paskal/.local/bin/rofi-power-menu
hc keybind $Mod-Escape spawn /home/paskal/.config/herbstluftwm/scripts/lock.sh

# Hardware audio, media, and brightness keys (with Dunst OSD)
OSD="/home/paskal/.config/herbstluftwm/scripts/osd.sh"
hc keybind XF86AudioRaiseVolume spawn "$OSD" vol-up
hc keybind XF86AudioLowerVolume spawn "$OSD" vol-down
hc keybind XF86AudioMute spawn "$OSD" vol-mute
hc keybind XF86AudioMicMute spawn "$OSD" mic-mute
hc keybind XF86MonBrightnessUp spawn "$OSD" bright-up
hc keybind XF86MonBrightnessDown spawn "$OSD" bright-down
hc keybind XF86AudioPlay spawn playerctl play-pause
hc keybind XF86AudioNext spawn playerctl next
hc keybind XF86AudioPrev spawn playerctl previous

# Focus movement
hc keybind $Mod-h focus left
hc keybind $Mod-j focus down
hc keybind $Mod-k focus up
hc keybind $Mod-l focus right

# Moving clients
hc keybind $Mod-Shift-h shift left
hc keybind $Mod-Shift-j shift down
hc keybind $Mod-Shift-k shift up
hc keybind $Mod-Shift-l shift right

# Splitting frames
hc keybind $Mod-u split bottom 0.5
hc keybind $Mod-o split right 0.5
hc keybind $Mod-Control-space split explode

# Resizing frames and floating clients
resizestep=0.02
hc keybind $Mod-Control-h resize left +$resizestep
hc keybind $Mod-Control-j resize down +$resizestep
hc keybind $Mod-Control-k resize up +$resizestep
hc keybind $Mod-Control-l resize right +$resizestep

# Tags (Greek letters)
tag_names=( α β γ δ ε ζ η θ ι )
tag_keys=( {1..9} 0 )

hc rename default "${tag_names[0]}" || true
for i in "${!tag_names[@]}" ; do
    hc add "${tag_names[$i]}"
    key="${tag_keys[$i]}"
    if [ -n "$key" ] ; then
        hc keybind "$Mod-$key" use_index "$i"
        hc keybind "$Mod-Shift-$key" move_index "$i"
    fi
done

# Cycle through tags
hc keybind $Mod-period use_index +1 --skip-visible
hc keybind $Mod-comma use_index -1 --skip-visible

# Layouting
hc keybind $Mod-r remove
hc keybind $Mod-f floating toggle
hc keybind $Mod-Shift-f set_attr clients.focus.floating toggle
hc keybind $Mod-t fullscreen toggle
hc keybind $Mod-Shift-m set_attr clients.focus.minimized true
hc keybind $Mod-Control-m jumpto last-minimized

hc keybind $Mod-space \
    or , and . compare tags.focus.curframe_wcount = 2 \
             . cycle_layout +1 vertical horizontal max vertical grid \
       , cycle_layout +1

# Mouse
hc mouseunbind --all
hc mousebind $Mod-Button1 move
hc mousebind $Mod-Button2 zoom
hc mousebind $Mod-Button3 resize

# Focus cycling
hc keybind $Mod-BackSpace cycle_monitor
hc keybind $Mod-Tab cycle_all +1
hc keybind $Mod-Shift-Tab cycle_all -1
hc keybind $Mod-i jumpto urgent
