#!/bin/bash

source "$HOME/.config/sketchybar/globals.sh"

POPUP_SCRIPT="$PLUGIN_DIR/battery.sh"
POPUP_BG="0xff1b1e28"
[[ "$OX_THEME" == "light" ]] && POPUP_BG="0xfff0f0f0"

PERCENTAGE="$(pmset -g batt | grep -Eo "\d+%" | cut -d% -f1)"
CHARGING="$(pmset -g batt | grep 'AC Power')"
TIME_REMAINING="$(pmset -g batt | grep -Eo '\d+:\d+' | head -1)"
CYCLE_COUNT="$(system_profiler SPPowerDataType 2>/dev/null | grep "Cycle Count" | awk '{print $3}')"
CONDITION="$(system_profiler SPPowerDataType 2>/dev/null | grep "Condition" | awk '{print $2}')"

if [ "$PERCENTAGE" = "" ]; then
  exit 0
fi

case "${PERCENTAGE}" in
  9[0-9]|100) ICON="" ;;
  [6-8][0-9]) ICON="" ;;
  [3-5][0-9]) ICON="" ;;
  [1-2][0-9]) ICON="" ;;
  *) ICON="" ;;
esac

if [[ "$CHARGING" != "" ]]; then
  ICON=""
fi

popup_init() {
  sketchybar --set battery \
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

  sketchybar --add item battery.hdr popup.battery --set battery.hdr \
    icon="" icon.font="Hack Nerd Font Mono:Bold:14" icon.color="$OX_MG" icon.padding_left=12 \
    label="Battery" label.font="Hack Nerd Font Mono:Bold:12" label.color="$OX_FG" label.padding_left=8 \
    background.drawing=off width=180

  sketchybar --add item battery.status popup.battery --set battery.status \
    icon.drawing=off label="--%" label.font="Hack Nerd Font Mono:Bold:11" label.color="$OX_FG" \
    label.padding_left=12 background.drawing=off width=180

  sketchybar --add item battery.time popup.battery --set battery.time \
    icon.drawing=off label="--" label.font="Hack Nerd Font Mono:Bold:11" label.color="$OX_DIM" \
    label.padding_left=12 background.drawing=off width=180

  sketchybar --add item battery.health popup.battery --set battery.health \
    icon.drawing=off label="--" label.font="Hack Nerd Font Mono:Bold:11" label.color="$OX_DIM" \
    label.padding_left=12 background.drawing=off width=180

  sketchybar --add item battery.spacer popup.battery --set battery.spacer \
    width=180 height=8 background.drawing=off label.drawing=off icon.drawing=off
}

popup_update() {
  local status_label="${PERCENTAGE}%"
  local time_label
  local health_label

  if [[ "$CHARGING" != "" ]]; then
    status_label="${PERCENTAGE}% · Charging"
  fi

  if [[ -n "$TIME_REMAINING" ]]; then
    time_label="󰔚  ${TIME_REMAINING} remaining"
  else
    time_label="󰔚  Calculating..."
  fi

  if [[ -n "$CYCLE_COUNT" ]]; then
    health_label="󰒿  ${CYCLE_COUNT} cycles · ${CONDITION:-Normal}"
  else
    health_label="󰒿  Health info unavailable"
  fi

  sketchybar \
    --set battery.status label="$status_label" \
    --set battery.time label="$time_label" \
    --set battery.health label="$health_label"
}

case "$SENDER" in
  "mouse.entered")
    popup_update
    sketchybar --set battery popup.drawing=on
    ;;
  "mouse.exited"|"mouse.exited.global")
    sketchybar --set battery popup.drawing=off
    ;;
  *)
    # Default update - just update bar icon
    sketchybar --set "$NAME" icon="$ICON" label="${PERCENTAGE}%"
    ;;
esac

case "$1" in
  init) popup_init ;;
esac
