#!/usr/bin/env bash

source "$HOME/.config/sketchybar/globals.sh"

POPUP_SCRIPT="$PLUGIN_DIR/cpu.sh"
POPUP_BG="0xff1b1e28"
[[ "$OX_THEME" == "light" ]] && POPUP_BG="0xfff0f0f0"

get_logical_cores() {
  sysctl -n hw.logicalcpu 2>/dev/null || echo "1"
}

get_cpu_usage_percent() {
  local cores="$1"
  ps -A -o %cpu | awk -v cores="$cores" 'NR>1 {sum+=$1} END {printf "%0.f", sum/cores}'
}

get_top_processes() {
  ps -Arcwwwxo "pid %cpu comm" | head -4 | tail -3 | awk '{printf "%s (%.0f%%)\n", $3, $2}'
}

get_load_avg() {
  sysctl -n vm.loadavg 2>/dev/null | awk '{print $2, $3, $4}'
}

cores="$(get_logical_cores)"
cpu_usage="$(get_cpu_usage_percent "$cores")"

popup_init() {
  sketchybar --set cpu \
    popup.drawing=off \
    popup.horizontal=off \
    popup.align=center \
    popup.height=24 \
    popup.background.drawing=on \
    popup.background.color="$POPUP_BG" \
    popup.background.border_color="$OX_BORDER" \
    popup.background.border_width=1 \
    popup.background.corner_radius=10 \
    popup.y_offset=6

  sketchybar --add item cpu.hdr popup.cpu --set cpu.hdr \
    icon="􀫥" icon.font="SF Pro:Bold:14" icon.color="$OX_MG" icon.padding_left=12 \
    label="CPU" label.font="Hack Nerd Font Mono:Bold:12" label.color="$OX_FG" label.padding_left=8 \
    background.drawing=off width=180

  sketchybar --add item cpu.usage popup.cpu --set cpu.usage \
    icon.drawing=off label="--%" label.font="Hack Nerd Font Mono:Bold:11" label.color="$OX_FG" \
    label.padding_left=12 background.drawing=off width=180

  sketchybar --add item cpu.cores popup.cpu --set cpu.cores \
    icon.drawing=off label="-- cores" label.font="Hack Nerd Font Mono:Bold:11" label.color="$OX_DIM" \
    label.padding_left=12 background.drawing=off width=180

  sketchybar --add item cpu.load popup.cpu --set cpu.load \
    icon.drawing=off label="Load: --" label.font="Hack Nerd Font Mono:Bold:11" label.color="$OX_DIM" \
    label.padding_left=12 background.drawing=off width=180

  sketchybar --add item cpu.top1 popup.cpu --set cpu.top1 \
    icon.drawing=off label="--" label.font="Hack Nerd Font Mono:Bold:10" label.color="$OX_DIM" \
    label.padding_left=12 background.drawing=off width=180

  sketchybar --add item cpu.top2 popup.cpu --set cpu.top2 \
    icon.drawing=off label="--" label.font="Hack Nerd Font Mono:Bold:10" label.color="$OX_DIM" \
    label.padding_left=12 background.drawing=off width=180

  sketchybar --add item cpu.top3 popup.cpu --set cpu.top3 \
    icon.drawing=off label="--" label.font="Hack Nerd Font Mono:Bold:10" label.color="$OX_DIM" \
    label.padding_left=12 background.drawing=off width=180

  sketchybar --add item cpu.spacer popup.cpu --set cpu.spacer \
    width=180 height=8 background.drawing=off label.drawing=off icon.drawing=off
}

popup_update() {
  local load_avg=$(get_load_avg)
  local top_procs=$(get_top_processes)
  local top1=$(echo "$top_procs" | sed -n '1p')
  local top2=$(echo "$top_procs" | sed -n '2p')
  local top3=$(echo "$top_procs" | sed -n '3p')

  sketchybar \
    --set cpu.usage label="${cpu_usage}% usage" \
    --set cpu.cores label="󰘚  ${cores} logical cores" \
    --set cpu.load label="󰔛  Load: ${load_avg}" \
    --set cpu.top1 label="  ${top1:-idle}" \
    --set cpu.top2 label="  ${top2:-idle}" \
    --set cpu.top3 label="  ${top3:-idle}"
}

case "$SENDER" in
  "mouse.entered")
    popup_update
    sketchybar --set cpu popup.drawing=on
    ;;
  "mouse.exited"|"mouse.exited.global")
    sketchybar --set cpu popup.drawing=off
    ;;
  *)
    # Default update - just update bar
    sketchybar --set "$NAME" \
      icon="􀫥" \
      icon.color="$OX_FG" \
      label="${cpu_usage}%" \
      label.color="$OX_FG"
    ;;
esac

case "$1" in
  init) popup_init ;;
esac
