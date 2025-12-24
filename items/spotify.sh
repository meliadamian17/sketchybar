#!/bin/bash

# Spotify Item Configuration - Ported from reference
# https://github.com/slano-ls/SketchyBar

CONFIG_DIR="$HOME/.config/sketchybar"
. "$CONFIG_DIR/globals.sh"

PLUGIN_DIR="$HOME/.config/sketchybar/plugins"

# ── Configuration ──
SPOTIFY_EVENT="com.spotify.client.PlaybackStateChanged"
POPUP_SCRIPT="sketchybar --set spotify.anchor popup.drawing=toggle"

# Colors (using your theme)
BACKGROUND="$OX_BG"
BACKGROUND_BORDER="$OX_BORDER"
ACCENT_COLOR="$OX_MG"
SECONDARY_COLOR="$OX_DIM"
TERTIARY_COLOR="$OX_DIM"
DISABLED_COLOR="$OX_DIM"

# Layout
POPUP_HEIGHT=120
IMAGE_SCALE=0.15
Y_OFFSET=-5

# ── Define Items ──

spotify_anchor=(
  script="$PLUGIN_DIR/spotify_popup.sh"
  click_script="$POPUP_SCRIPT"
  popup.horizontal=on
  popup.align=center
  popup.height=$POPUP_HEIGHT
  popup.background.color=0xff1b1e28
  popup.background.border_color="$OX_BORDER"
  popup.background.border_width=1
  popup.background.corner_radius=10
  icon="󰓃"
  icon.font="Hack Nerd Font Mono:Bold:18"
  icon.color="$OX_ORG"
  label.drawing=off
  drawing=on
  y_offset=2
)

spotify_cover=(
  script="$PLUGIN_DIR/spotify_popup.sh"
  click_script="open -a 'Spotify'; $POPUP_SCRIPT"
  label.drawing=off
  icon.drawing=off
  padding_left=12
  padding_right=10
  background.image.scale=$IMAGE_SCALE
  background.image.drawing=on
  background.drawing=on
)

spotify_title=(
  icon.drawing=off
  padding_left=0
  padding_right=0
  width=0
  label.font="Hack Nerd Font Mono:Bold:13"
  label.color="$OX_FG"
  y_offset=$((50 + Y_OFFSET))
)

spotify_artist=(
  icon.drawing=off
  y_offset=$((30 + Y_OFFSET))
  padding_left=0
  padding_right=0
  width=0
  label.font="Hack Nerd Font Mono:Regular:11"
  label.color="$OX_DIM"
)

spotify_album=(
  icon.drawing=off
  padding_left=0
  padding_right=0
  y_offset=$((15 + Y_OFFSET))
  width=0
  label.font="Hack Nerd Font Mono:Regular:11"
  label.color="$OX_DIM"
)

ICON_WIDTH=50
LABEL_WIDTH=50
SLIDER_WIDTH=100
STATE_WIDTH=0

spotify_state=(
  icon.drawing=on
  icon.font="Hack Nerd Font Mono:Regular:10"
  icon.width=$ICON_WIDTH
  icon.color="$OX_DIM"
  icon="0:00"
  label.drawing=on
  label.font="Hack Nerd Font Mono:Regular:10"
  label.width=$LABEL_WIDTH
  label.color="$OX_DIM"
  label="0:00"
  label.padding_left=20
  y_offset=$Y_OFFSET
  width=$STATE_WIDTH
  slider.background.height=6
  slider.background.corner_radius=3
  slider.background.color="$OX_DIM"
  slider.highlight_color="$OX_ORG"
  slider.percentage=0
  slider.width=$SLIDER_WIDTH
  script="$PLUGIN_DIR/spotify_popup.sh"
  update_freq=1
  updates=when_shown
)

# Controls Y offset
CONTROLS_Y_OFFSET=$((-30 + Y_OFFSET))

spotify_shuffle=(
  icon="󰒟"
  icon.padding_left=5
  icon.padding_right=5
  icon.color="$OX_DIM"
  icon.highlight_color="$OX_ORG"
  label.drawing=off
  script="$PLUGIN_DIR/spotify_popup.sh"
  y_offset=$CONTROLS_Y_OFFSET
)

spotify_back=(
  icon="󰒮"
  icon.padding_left=5
  icon.padding_right=5
  icon.color="$OX_FG"
  script="$PLUGIN_DIR/spotify_popup.sh"
  label.drawing=off
  y_offset=$CONTROLS_Y_OFFSET
)

spotify_play=(
  icon="󰐊"
  background.height=40
  background.corner_radius=20
  width=40
  align=center
  background.color=0xff252836
  background.border_color="$OX_BORDER"
  background.border_width=1
  background.drawing=on
  icon.padding_left=8
  icon.padding_right=8
  icon.color="$OX_MG"
  icon.font="Hack Nerd Font Mono:Bold:20"
  updates=on
  label.drawing=off
  script="$PLUGIN_DIR/spotify_popup.sh"
  y_offset=$CONTROLS_Y_OFFSET
)

spotify_next=(
  icon="󰒭"
  icon.padding_left=5
  icon.padding_right=5
  icon.color="$OX_FG"
  label.drawing=off
  script="$PLUGIN_DIR/spotify_popup.sh"
  y_offset=$CONTROLS_Y_OFFSET
)

spotify_repeat=(
  icon="󰑖"
  icon.highlight_color="$OX_ORG"
  icon.padding_left=5
  icon.padding_right=10
  icon.color="$OX_DIM"
  label.drawing=off
  script="$PLUGIN_DIR/spotify_popup.sh"
  y_offset=$CONTROLS_Y_OFFSET
)

spotify_controls=(
  background.color=0xff252836
  background.corner_radius=11
  background.drawing=on
  y_offset=$CONTROLS_Y_OFFSET
)

# ── SketchyBar Setup ──
sb_spotify() {
  local position="$1"

  sketchybar --add event spotify_change $SPOTIFY_EVENT \
             --add item spotify.anchor "$position" \
             --set spotify.anchor "${spotify_anchor[@]}" \
             --subscribe spotify.anchor mouse.entered mouse.exited \
                                       mouse.exited.global \
                                       spotify_change \
             \
             --add item spotify.cover popup.spotify.anchor \
             --set spotify.cover "${spotify_cover[@]}" \
             \
             --add item spotify.title popup.spotify.anchor \
             --set spotify.title "${spotify_title[@]}" \
             \
             --add item spotify.artist popup.spotify.anchor \
             --set spotify.artist "${spotify_artist[@]}" \
             \
             --add item spotify.album popup.spotify.anchor \
             --set spotify.album "${spotify_album[@]}" \
             \
             --add slider spotify.state popup.spotify.anchor \
             --set spotify.state "${spotify_state[@]}" \
             --subscribe spotify.state mouse.clicked \
             \
             --add item spotify.shuffle popup.spotify.anchor \
             --set spotify.shuffle "${spotify_shuffle[@]}" \
             --subscribe spotify.shuffle mouse.clicked \
             \
             --add item spotify.back popup.spotify.anchor \
             --set spotify.back "${spotify_back[@]}" \
             --subscribe spotify.back mouse.clicked \
             \
             --add item spotify.play popup.spotify.anchor \
             --set spotify.play "${spotify_play[@]}" \
             --subscribe spotify.play mouse.clicked \
             \
             --add item spotify.next popup.spotify.anchor \
             --set spotify.next "${spotify_next[@]}" \
             --subscribe spotify.next mouse.clicked \
             \
             --add item spotify.repeat popup.spotify.anchor \
             --set spotify.repeat "${spotify_repeat[@]}" \
             --subscribe spotify.repeat mouse.clicked \
             \
             --add item spotify.spacer popup.spotify.anchor \
             --set spotify.spacer width=5 \
             \
             --add bracket spotify.controls spotify.shuffle \
                                            spotify.back \
                                            spotify.play \
                                            spotify.next \
                                            spotify.repeat \
             --set spotify.controls "${spotify_controls[@]}"
}

