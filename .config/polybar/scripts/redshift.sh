#!/usr/bin/env bash
# Fixed redshift toggle script (expands $HOME properly)

envFile="${XDG_CONFIG_HOME:-$HOME/.config}/polybar/scripts/env.sh"
[ -r "$envFile" ] && source "$envFile"
changeValue=300

changeMode() {
    sed -i "s/REDSHIFT=$1/REDSHIFT=$2/g" "$envFile"
    REDSHIFT="$2"
    echo "$REDSHIFT"
}

changeTemp() {
    if [ "$2" -gt 1000 ] && [ "$2" -lt 25000 ]; then
        sed -i "s/REDSHIFT_TEMP=$1/REDSHIFT_TEMP=$2/g" "$envFile"
        redshift -P -O "$2"
    fi
}

case "${1:-}" in
    toggle)
        if [ "${REDSHIFT:-off}" = "on" ]; then
            changeMode "$REDSHIFT" off
            redshift -x
        else
            changeMode "${REDSHIFT:-off}" on
            redshift -O "${REDSHIFT_TEMP:-5600}"
        fi
        ;;
    increase)
        changeTemp "$REDSHIFT_TEMP" "$((REDSHIFT_TEMP + changeValue))"
        ;;
    decrease)
        changeTemp "$REDSHIFT_TEMP" "$((REDSHIFT_TEMP - changeValue))"
        ;;
    temperature)
        case "${REDSHIFT:-off}" in
            on) printf "%dK\n" "$REDSHIFT_TEMP" ;;
            off) printf "off\n" ;;
        esac
        ;;
esac
