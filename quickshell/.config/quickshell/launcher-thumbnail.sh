#!/bin/sh

# The launcher only sends local file paths or numeric cliphist IDs.
case "$1" in
    file) input=$2 ;;
    clipboard)
        case "$2" in ""|*[!0-9]*) exit 1 ;; esac
        input=
        ;;
    *) exit 1 ;;
esac

workdir=$(mktemp -d) || exit 1
trap 'rm -rf -- "$workdir"' EXIT
trap 'exit 1' HUP INT TERM

if [ -z "$input" ]; then
    input="$workdir/clipboard"
    # Limit temporary data from large clipboard entries.
    (ulimit -f 65536 && timeout -k 1s 3s cliphist decode "$2" > "$input") || exit 1
fi

{
    if command -v ffmpeg >/dev/null 2>&1; then
        timeout -k 1s 4s ffmpeg -nostdin -loglevel error -protocol_whitelist file \
            -i "$input" -map 0:v:0 -frames:v 1 -an -sn \
            -vf 'scale=80:80:force_original_aspect_ratio=decrease' "$workdir/00000001.png"
    elif command -v mpv >/dev/null 2>&1; then
        timeout -k 1s 4s mpv --no-config --load-scripts=no --no-ytdl --no-access-references \
            --no-autoload-files --really-quiet --aid=no --ao=null --no-sub \
            --frames=1 --vo=image --vo-image-format=png --vo-image-outdir="$workdir" \
            '--vf=lavfi=[scale=80:80:force_original_aspect_ratio=decrease]' -- "$input"
    fi
} >/dev/null 2>&1

[ -s "$workdir/00000001.png" ] || exit 1
base64 -w 0 "$workdir/00000001.png"
