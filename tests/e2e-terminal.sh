#!/bin/bash
# Live test: dictating into a terminal must paste text but never press Enter.
# A foot window runs `tty-probe.py`; if the terminal never receives CR/LF the line was never submitted.
set -uo pipefail
clip=$(readlink -f "${1:?usage: e2e-terminal.sh clip.wav}")
T=$(mktemp -d); prev_src=$(pactl get-default-source); prev_win=$(hyprctl activewindow -j | jq -r '.address // empty')
mod=$(pactl load-module module-null-sink sink_name=justsay_vmic channel_map=mono rate=16000)
footpid=""; addr=""
focus_window() {
  hyprctl dispatch "hl.dsp.focus({window=\"address:$1\"})" >/dev/null 2>&1 ||
    hyprctl dispatch focuswindow "address:$1" >/dev/null 2>&1 || true
}
cleanup() {
  [[ -n ${footpid:-} ]] && kill "$footpid" 2>/dev/null || true
  pactl set-default-source "$prev_src" >/dev/null 2>&1
  pactl unload-module "$mod" >/dev/null 2>&1
  [[ -n $prev_win ]] && focus_window "$prev_win"
  rm -rf "$T"
}
trap cleanup EXIT
pactl set-default-source justsay_vmic.monitor
probe="$(dirname "$(readlink -f "$0")")/tty-probe.py"
# Use the normal `foot` window class so Voxtype detects a terminal and pastes with Ctrl+Shift+V.
foot --title=justsay-e2e-term -e python3 -I -B "$probe" "$T/raw" 14 >/dev/null 2>&1 &
footpid=$!
for _ in $(seq 1 100); do
  addr=$(hyprctl clients -j | jq -r --argjson pid "$footpid" '.[] | select(.pid == $pid) | .address' | head -1)
  [[ -n $addr ]] && break
  sleep 0.1
done
[[ -n $addr ]] || { echo "FAIL: test window did not start"; exit 1; }
sleep 0.3; focus_window "$addr"; sleep 0.2
[[ $(hyprctl activewindow -j | jq -r .address) == "$addr" ]] || { echo "FAIL: could not focus test window"; exit 1; }
( while sleep 0.1; do [[ -e $T/raw || -e $T/stop ]] && break; c=$(hyprctl activewindow -j | jq -r '.address // empty'); [[ $c == "$addr" ]] || { voxtype record cancel; touch "$T/aborted"; echo "ABORT: focus moved to $c" >&2; break; }; done ) &
guard=$!
omarchy-dictation toggle; sleep 0.3; pw-play --target justsay_vmic "$clip"
[[ -e $T/aborted ]] && { echo "SKIPPED: focus changed during the test (keep hands off for ~10 s)"; exit 2; }; sleep 0.3; omarchy-dictation toggle
for _ in $(seq 1 100); do [[ $(voxtype status) == idle ]] && break; sleep 0.1; done
sleep 1; touch "$T/stop"; wait "$guard" 2>/dev/null
for _ in $(seq 1 200); do [[ -e $T/raw ]] && break; sleep 0.1; done
[[ -e $T/aborted ]] && { echo "SKIPPED: focus changed"; exit 2; }
text=$(tr -d '\r\n' <"$T/raw")
echo "typed=[$text]  bytes=$(wc -c <"$T/raw")  CR=$(tr -cd '\r' <"$T/raw" | wc -c)  LF=$(tr -cd '\n' <"$T/raw" | wc -c)"
if [[ -n $text ]] && [[ $(tr -cd '\r\n' <"$T/raw" | wc -c) == 0 ]]; then
  echo "PASS: text pasted into the terminal, Enter never sent"
else echo "FAIL"; exit 1; fi
