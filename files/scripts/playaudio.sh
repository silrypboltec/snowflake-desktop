#!/usr/bin/env bash

mpv --input-conf=<(printf "UP add volume 5 DOWN add volume -5") --no-config --volume=50 --force-window=no --audio-display=no --no-video
