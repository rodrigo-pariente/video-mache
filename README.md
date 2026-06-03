# Video Mâché

Bash script to amalgamate random sections of defined lenght in given videos.

Particularly useful for creating condensed versions of long videos, such as travel footage, timelapses, or screen recordings.


## How to Use

`$ ./video-mache <cut-duration-seconds> <video-file ...>`

The expected output is random sections of given duration joined in a single video.


## Dependencies

This script depends on the programs:
- date
- mktemp
- ffmpeg
- ffprobe


## Extra

On directory `extras/`, a helper script to generate solid color videos with given length.
