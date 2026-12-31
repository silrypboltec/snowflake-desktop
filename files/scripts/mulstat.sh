#!/usr/bin/env bash

status() {
    state=$(mullvad status 2>/dev/null | head -n 1)
    if [[ -z "$state" || "$state" == "Disconnected" ]]; then
        echo "false"
    else
        echo "true"
    fi
}

location() {
    echo "$(mullvad status | awk 'NR==4 {print $3" "$4}' | sed 's/\.//g')"
}
flag() {
    local code=$(mullvad status | grep "Relay" | sed 's/.*[[:space:]]//g;s/-.*$//g')
    code="${code^^}"
    printf -v c1 "%d" "'${code:0:1}"
    printf -v c2 "%d" "'${code:1:1}"
    printf -v hex1 "%x" "$((c1 + 101))"
    printf -v hex2 "%x" "$((c2 + 101))"
    printf "\xf0\x9f\x87\x${hex1}\xf0\x9f\x87\x${hex2}"
}

if [[ "$(status)" == "false" ]]; then
    echo "󰒍 Disconnected"
else
    echo "$(location) $(flag)"
fi
