#!/usr/bin/env bash

actions="Lock
Logout
Reboot
Shutdown
Suspend"

case $(echo "$actions" | wofi --prompt Action --show dmenu) in
	Lock)
		pidof hyprlock || hyprlock
		;;
	Logout)
		hyprctl dispatch exit
		;;
	Shutdown)
		systemctl poweroff
		;;
	Reboot)
		systemctl reboot
		;;
	Suspend)
		pidof hyprlock || hyprlock & disown
    	sleep 0.3
    	systemctl suspend
		;;
esac
