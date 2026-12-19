#!/bin/bash
set -euo pipefail

for dependency in hb-view chafa; do
	if ! command -v "$dependency" >/dev/null 2>&1; then
		printf 'Font previews require hb-view and chafa: brew install harfbuzz chafa\n' >&2
		exit 1
	fi
done

sample='Aa Bb Cc 0123456789
The quick brown fox
jumps over the lazy dog.
ABCDEFGHIJKLMNOPQRSTUVWXYZ
abcdefghijklmnopqrstuvwxyz
!@#$%&*()[]{} +-= ?'

hb-view --font-file="$1" --text="$sample" --font-size=48 \
	--margin=12 --line-space=10 --background=181818 --foreground=f0f0f0 \
	--output-format=png |
	chafa --format=symbols --colors=full --probe=off --animate=off --scale=max -
