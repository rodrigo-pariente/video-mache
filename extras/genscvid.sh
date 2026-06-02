#!/usr/bin/env bash

ffmpeg -f lavfi -i "color=c=0x$1" -s 1280x720 -r 30 -c:v libx264 -crf 31 -t "$2" "$3"
