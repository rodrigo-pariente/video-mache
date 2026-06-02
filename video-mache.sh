#!/usr/bin/env bash
# video-mache
#   - Almagamate random sections of defined lenght in given videos.
# rodrigo-pariente
#   - github: github.com/rodrigo-pariente

shopt -s nullglob
shopt -s extglob

set -eu

debug=false

die() {
  echo "ERROR: $1" >&2
  exit 1
}

debug() {
  if $debug; then
    echo "[DEBUG]" "$@" >&2
  fi
}

show_help() {
  echo -e "\e[1;39mVideo Mache\e[0m"
  echo -e "\tAlmagamate random sections of defined lenght in given videos."
  echo
  echo -e "\e[1;39mUsage:\e[0m $0 <cut-duration> <video-file ...>"
  echo -e "\tcut-duration\tThe duration of each cut in seconds."
  echo -e "\tvideo-file\tThe video sources filepaths."
  echo
  echo -e "\e[1;39mOptions:\e[0m"
  echo -e "\t-h\tShow this help message."
  echo -e "\t-o\tDefine the name of the output video."
}

get_random_start_point() {
  local video=$1
  local duration=$2

  local video_duration=$(
    ffprobe -v error                                                     \
      -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 \
      "$video" |
    cut -d '.' -f 1
  )

  local safe_interval=$((video_duration - duration))

  if ((safe_interval < 0)); then
    echo "Video $video is shorter than duration $duration" >&2
    exit 1
  fi

  if ((safe_interval == 0)); then
    local start_point=$safe_interval
  else
    local start_point=$((RANDOM % safe_interval))
  fi

  debug "safe_interval: $safe_interval"
  debug "start_point: $start_point"

  echo "$start_point"
}

cut_video() {
  local video=$1
  local start_point=$2
  local duration=$3
  local output=$4

  ffmpeg -ss "$start_point" -i "$video" -c copy -t "$duration" "$output"
}

# Validation
output_video="video-mache.$(date +'%d-%m-%Y_%H-%M-%S').mp4"
while getopts "dho:" opt; do
  case "$opt" in
    d) debug=true           ;;
    h) show_help; exit      ;;
    o) output_video=$OPTARG ;;
  esac
done

shift $((OPTIND - 1))

if (($# < 2)); then
  show_help
  return 1
fi

duration="$1"
if [[ ! "$duration" =~ ^[[:digit:]]*$ ]]; then
  die "Duration must be a positive integer"
fi
shift

 videos=()
for video in "$@"; do
  if [[ ! -f "$video" ]]; then
    die "Couldn't find video $video"
  fi
  videos+=("$video")
done

# Algorithm
temp_dir="$(mktemp -d --tmpdir video-mache.XXXX)"

temp_video_list="$temp_dir/video_list.txt"

for video in "${videos[@]}"; do
  start_point=$(get_random_start_point "$video" "$duration")

  temp_video="$(mktemp -u XXX.${video##*/})"

  temp_output="$temp_dir/$temp_video"

  cut_video "$video" "$start_point" "$duration" "$temp_output"

  echo "file '$temp_output'" >> "$temp_video_list"
done

ffmpeg -f concat -safe 0 -i "$temp_video_list" -c copy "$output_video"

rm -rf -- "$temp_dir"
