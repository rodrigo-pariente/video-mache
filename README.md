# Video Mâché

Bash script to almagamate random sections of defined lenght in given videos.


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
