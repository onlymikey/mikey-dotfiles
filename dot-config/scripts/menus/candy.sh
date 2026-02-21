
actions="neofetch
cava
cbonsai
scrcpy
wifi
bluetooth"

action=$(echo "$actions" | wofi --show dmenu)

case $action in
	neofetch)
		kitty --class candy_neofetch -o window_padding_width=20 neofetch --gap 2 --special
		;;
	cava)
		kitty --class candy_cava -o window_padding_width=20 cava
		;;
	cbonsai)
		kitty --class candy_cbonsai -o window_padding_width=20 cbonsai -l -b 2 -L 40 -t 0.06
		;;
	scrcpy)
		# Verifica si el dispositivo ADB está conectado y ejecuta scrcpy
		if adb devices | grep -q "device$"; then
			scrcpy --video-bit-rate 20M --max-fps 90 --window-title "Phone" --window-borderless --stay-awake
		else
			notify-send "No device detected" "Please connect an Android device."
		fi
		;;
	wifi)
		kitty --class candy_wifi -o window_padding_width=20 /home/mikey/.config/scripts/menus/fzf-wifi.sh
		;;
	bluetooth)
		/home/mikey/.config/scripts/menus/wofi-blu.sh
		;;
esac
