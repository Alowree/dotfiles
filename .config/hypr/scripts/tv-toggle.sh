#!/bin/sh
# Toggle the meeting-room Sony TV as a mirrored display of eDP-1.
#
# Enable:  switches eDP-1 to 16:9 (2560x1440@120) first so the mirror fills
#          the TV edge-to-edge instead of pillarboxing.
# Disable: turns the TV off and restores eDP-1 to its preferred mode.
#
# Bound to SUPER+CTRL+SHIFT+M in modules/binds.lua. The TV profile ships
# disabled in modules/monitors.lua so hotplug never auto-mirrors.

DESC="desc:Sony SONY TV  *02 0x01010101"

state=$(hyprctl -j monitors | jq -r '
  [.[] | select(.description | test("Sony"))] |
  if length == 0 then "absent"
  elif .[0].disabled then "off"
  else "on"
  end')

case "$state" in
absent)
	notify-send "TV mirror" "No Sony display connected." 2>/dev/null || true
	;;
off)
	hyprctl keyword monitor eDP-1,2560x1440@120,0x0,1
	hyprctl keyword monitor "$DESC,1920x1080@60,auto,1,mirror,eDP-1"
	notify-send "TV mirror" "Mirroring eDP-1 (16:9) to Sony TV" 2>/dev/null || true
	;;
on)
	hyprctl keyword monitor "$DESC,disable"
	hyprctl keyword monitor eDP-1,preferred,0x0,1
	notify-send "TV mirror" "TV disabled, eDP-1 restored" 2>/dev/null || true
	;;
esac
