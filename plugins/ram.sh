#!/usr/bin/env bash

source "$HOME/.config/sketchybar/globals.sh"

export PATH="/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin"

POPUP_SCRIPT="$PLUGIN_DIR/ram.sh"
POPUP_BG="0xff1b1e28"
[[ "$OX_THEME" == "light" ]] && POPUP_BG="0xfff0f0f0"

get_ram_stats() {
  local page_size mem_size
  page_size=$(/usr/sbin/sysctl -n hw.pagesize 2>/dev/null)
  mem_size=$(/usr/sbin/sysctl -n hw.memsize 2>/dev/null)

  /usr/bin/vm_stat 2>/dev/null | awk -v ps="$page_size" -v total="$mem_size" '
    BEGIN { a=0; w=0; c=0; f=0 }
    /Pages active/ { v=$NF; gsub(/\./, "", v); a=v }
    /Pages wired down/ { v=$NF; gsub(/\./, "", v); w=v }
    /Pages occupied by compressor/ { v=$NF; gsub(/\./, "", v); c=v }
    /Pages free/ { v=$NF; gsub(/\./, "", v); f=v }
    END {
      if (ps <= 0 || total <= 0) { print "0|0|0|0|0"; exit }
      used=(a+w+c)*ps
      free=f*ps
      active=a*ps
      wired=w*ps
      compressed=c*ps
      printf "%.0f|%.1f|%.1f|%.1f|%.1f|%.1f\n", (used/total)*100, used/1073741824, total/1073741824, active/1073741824, wired/1073741824, compressed/1073741824
    }
  '
}

get_swap_usage() {
  sysctl -n vm.swapusage 2>/dev/null | awk '{gsub(/M/, "", $3); gsub(/M/, "", $6); printf "%.1f/%.1fGB", $3/1024, $6/1024}'
}

ram_stats=$(get_ram_stats)
ram_percent=$(echo "$ram_stats" | cut -d'|' -f1)
ram_used=$(echo "$ram_stats" | cut -d'|' -f2)
ram_total=$(echo "$ram_stats" | cut -d'|' -f3)
ram_active=$(echo "$ram_stats" | cut -d'|' -f4)
ram_wired=$(echo "$ram_stats" | cut -d'|' -f5)
ram_compressed=$(echo "$ram_stats" | cut -d'|' -f6)

popup_init() {
  sketchybar --set ram \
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

  sketchybar --add item ram.hdr popup.ram --set ram.hdr \
    icon="􀫦" icon.font="SF Pro:Bold:14" icon.color="$OX_MG" icon.padding_left=12 \
    label="Memory" label.font="Hack Nerd Font Mono:Bold:12" label.color="$OX_FG" label.padding_left=8 \
    background.drawing=off width=180

  sketchybar --add item ram.usage popup.ram --set ram.usage \
    icon.drawing=off label="--%" label.font="Hack Nerd Font Mono:Bold:11" label.color="$OX_FG" \
    label.padding_left=12 background.drawing=off width=180

  sketchybar --add item ram.used popup.ram --set ram.used \
    icon.drawing=off label="--" label.font="Hack Nerd Font Mono:Bold:11" label.color="$OX_DIM" \
    label.padding_left=12 background.drawing=off width=180

  sketchybar --add item ram.active popup.ram --set ram.active \
    icon.drawing=off label="--" label.font="Hack Nerd Font Mono:Bold:10" label.color="$OX_DIM" \
    label.padding_left=12 background.drawing=off width=180

  sketchybar --add item ram.wired popup.ram --set ram.wired \
    icon.drawing=off label="--" label.font="Hack Nerd Font Mono:Bold:10" label.color="$OX_DIM" \
    label.padding_left=12 background.drawing=off width=180

  sketchybar --add item ram.compressed popup.ram --set ram.compressed \
    icon.drawing=off label="--" label.font="Hack Nerd Font Mono:Bold:10" label.color="$OX_DIM" \
    label.padding_left=12 background.drawing=off width=180

  sketchybar --add item ram.swap popup.ram --set ram.swap \
    icon.drawing=off label="--" label.font="Hack Nerd Font Mono:Bold:10" label.color="$OX_DIM" \
    label.padding_left=12 background.drawing=off width=180

  sketchybar --add item ram.spacer popup.ram --set ram.spacer \
    width=180 height=8 background.drawing=off label.drawing=off icon.drawing=off
}

popup_update() {
  local swap=$(get_swap_usage)

  sketchybar \
    --set ram.usage label="${ram_percent}% used" \
    --set ram.used label="󰍛  ${ram_used}GB / ${ram_total}GB" \
    --set ram.active label="  Active: ${ram_active}GB" \
    --set ram.wired label="  Wired: ${ram_wired}GB" \
    --set ram.compressed label="  Compressed: ${ram_compressed}GB" \
    --set ram.swap label="󰯍  Swap: ${swap}"
}

case "$SENDER" in
  "mouse.entered")
    popup_update
    sketchybar --set ram popup.drawing=on
    ;;
  "mouse.exited"|"mouse.exited.global")
    sketchybar --set ram popup.drawing=off
    ;;
  *)
    # Default update - just update bar
    sketchybar --set "$NAME" \
      icon="􀫦" \
      icon.color="$OX_FG" \
      label="${ram_percent}%" \
      label.color="$OX_FG"
    ;;
esac

case "$1" in
  init) popup_init ;;
esac
