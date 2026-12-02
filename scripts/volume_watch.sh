#!/usr/bin/env bash
# Usage: keycapture.sh [seconds]
dur=${1:-20}
dir=/tmp/keyboard-capture-$(date +%Y%m%d-%H%M%S)
mkdir -p "$dir"

notify-send -u low "Key capture" "Recording ${dur}s, reproduce the bug now"

# Context snapshot
cp /proc/bus/input/devices "$dir/devices.txt"
ps aux | grep -iE 'kanata|keyd|kmonad|xremap|input-remapper|sunshine|steam|rustdesk|barrier|input-leap' |
	grep -v grep >"$dir/remappers.txt"
ls -l /dev/input/by-id/ >"$dir/by-id.txt"

# One evtest per node, in parallel
for ev in /dev/input/event*; do
	timeout "$dur" evtest "$ev" >"$dir/$(basename "$ev").log" 2>&1 &
done
wait

# Summary: volume events per node
{
	echo "Volume key events per node:"
	for f in "$dir"/event*.log; do
		n=$(grep -c 'EV_KEY.*KEY_VOLUME' "$f")
		[ "$n" -gt 0 ] && echo "  $(basename "$f"): $n"
	done
} >"$dir/summary.txt"

notify-send "Key capture done" "$(cat "$dir/summary.txt")\n$dir"
echo "$dir" | wl-copy 2>/dev/null
