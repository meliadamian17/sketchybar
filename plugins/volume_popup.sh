#!/bin/bash

# Volume Popup Plugin - Simple (Volume + Bluetooth only)
CONFIG_DIR="$HOME/.config/sketchybar"
. "$CONFIG_DIR/globals.sh"

POPUP_SCRIPT="$PLUGIN_DIR/volume_popup.sh"
POPUP_BG="0xff1b1e28"
[[ "$OX_THEME" == "light" ]] && POPUP_BG="0xfff0f0f0"

# ── Helpers ──
get_volume() { osascript -e 'output volume of (get volume settings)'; }
get_muted() { osascript -e 'output muted of (get volume settings)'; }
set_volume() { osascript -e "set volume output volume $1"; }
toggle_mute() { osascript -e 'set volume output muted (not output muted of (get volume settings))'; }

get_bluetooth_audio_device() {
  system_profiler SPBluetoothDataType 2>/dev/null | awk '
    /^[[:space:]]+Connected:/ { in_connected=1; next }
    /^[[:space:]]+Not Connected:/ { in_connected=0 }
    in_connected && /^[[:space:]]{10}[A-Za-z]/ { gsub(/^[[:space:]]+|:$/,""); device=$0 }
    in_connected && /Minor Type:.*([Hh]eadset|[Hh]eadphones|[Ss]peaker)/ { print device; exit }
  '
}

# ── Toggle/Close/Hover ──
popup_toggle() { sketchybar --set volume popup.drawing=toggle; popup_update; }
popup_open() { sketchybar --set volume popup.drawing=on; popup_update; }
popup_close() { sketchybar --set volume popup.drawing=off; }

# ── Update ──
popup_update() {
  local vol=$(get_volume) muted=$(get_muted)
  if [ "$muted" = "true" ]; then
    sketchybar --set volume.slider slider.percentage=0 --set volume.vol label="Muted" icon="󰖁" icon.color="$OX_MG"
  else
    sketchybar --set volume.slider slider.percentage="$vol" --set volume.vol label="${vol}%" icon="󰕾" icon.color="$OX_FG"
  fi

  local bt=$(get_bluetooth_audio_device)
  [ -n "$bt" ] && sketchybar --set volume.bt label="󰋋  $bt" label.color="$OX_ORG" || sketchybar --set volume.bt label="󰋌  No Audio Device" label.color="$OX_DIM"
}

# ── Handlers ──
handle_vol() {
  [ -n "$PERCENTAGE" ] && {
    set_volume "$PERCENTAGE"; osascript -e 'set volume output muted false' 2>/dev/null
    local i="󰕾"; [ "$PERCENTAGE" -lt 30 ] && i="󰕿"; [ "$PERCENTAGE" -lt 10 ] && i="󰖁"
    sketchybar --set volume icon="$i" label="${PERCENTAGE}%"; popup_update
  }
}

handle_mute() {
  toggle_mute; local m=$(get_muted) v=$(get_volume)
  [ "$m" = "true" ] && sketchybar --set volume icon="󰖁" label="--" || sketchybar --set volume icon="󰕾" label="${v}%"
  popup_update
}

# ── Init ──
popup_init() {
  sketchybar --set volume \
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

  # Header
  sketchybar --add item volume.hdr popup.volume --set volume.hdr \
    icon="󰕾" icon.font="Hack Nerd Font Mono:Bold:14" icon.color="$OX_MG" icon.padding_left=12 \
    label="Audio Control" label.font="Hack Nerd Font Mono:Bold:12" label.color="$OX_FG" label.padding_left=8 \
    background.drawing=off width=250

  # Volume label
  sketchybar --add item volume.vol popup.volume --set volume.vol \
    icon="󰕾" icon.font="Hack Nerd Font Mono:Bold:16" icon.color="$OX_FG" icon.padding_left=12 \
    label="50%" label.font="Hack Nerd Font Mono:Bold:11" label.color="$OX_FG" label.padding_left=8 \
    background.drawing=off width=250 click_script="$POPUP_SCRIPT mute"

  # Volume slider
  sketchybar --add slider volume.slider popup.volume 180 --set volume.slider \
    slider.highlight_color="$OX_MG" slider.background.color="$OX_DIM" \
    slider.background.height=6 slider.background.corner_radius=3 slider.knob.drawing=off \
    padding_left=12 padding_right=12 background.drawing=off width=250 \
    script="$POPUP_SCRIPT vol" --subscribe volume.slider mouse.clicked

  # Bluetooth
  sketchybar --add item volume.bt popup.volume --set volume.bt \
    icon.drawing=off label="󰋋  No Audio Device" label.font="Hack Nerd Font Mono:Bold:11" label.color="$OX_DIM" \
    label.padding_left=12 background.drawing=off width=250

  # Spacer
  sketchybar --add item volume.spacer popup.volume --set volume.spacer \
    width=250 height=8 background.drawing=off label.drawing=off icon.drawing=off

  popup_update
}

# Handle SENDER events (hover + volume_change)
case "$SENDER" in
  "mouse.entered") popup_open ;;
  "mouse.exited"|"mouse.exited.global") popup_close ;;
  "volume_change")
    # Update bar icon based on volume
    VOLUME="$INFO"
    case "$VOLUME" in
      [6-9][0-9]|100) ICON="󰕾" ;;
      [3-5][0-9]) ICON="󰖀" ;;
      [1-9]|[1-2][0-9]) ICON="󰕿" ;;
      *) ICON="󰖁" ;;
    esac
    sketchybar --set "$NAME" icon="$ICON" label="$VOLUME%"
    popup_update
    ;;
esac

# Handle argument-based calls
case "$1" in
  init) popup_init ;; toggle) popup_toggle ;; open) popup_open ;; close) popup_close ;; update) popup_update ;;
  vol) handle_vol ;; mute) handle_mute ;;
esac
