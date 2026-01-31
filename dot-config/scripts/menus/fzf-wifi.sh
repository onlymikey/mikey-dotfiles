#!/usr/bin/env bash
set -euo pipefail

# Rescan para lista actualizada
nmcli dev wifi rescan >/dev/null 2>&1

# Listado limpio
NETWORKS=$(nmcli -t -f SSID,SECURITY,SIGNAL dev wifi | awk -F: 'NF>=3 {printf "%-30s  %4s%%  %s\n", $1, $3, $2}')

[[ -z "$NETWORKS" ]] && { echo "No Wi-Fi networks found."; exit 1; }

# Menú con fzf (usa tus colores de terminal)
CHOSEN=$(echo "$NETWORKS" | fzf --ansi --prompt="Select Wi-Fi > " --layout=reverse --height=80%)
[[ -z "$CHOSEN" ]] && exit 0

SSID=$(echo "$CHOSEN" | awk '{print $1}')
SECURITY=$(echo "$CHOSEN" | awk '{print $NF}')

# Conexiones guardadas
if nmcli -t -f NAME connection show | grep -qx "$SSID"; then
    echo "Reconnecting to $SSID..."
    nmcli connection up "$SSID" && { echo "✅ Connected"; exit 0; }
fi

# Pedir contraseña si necesario
if [[ "$SECURITY" != "--" && "$SECURITY" != "" ]]; then
    read -rsp "Password for '$SSID': " PASSWORD
    echo
    nmcli -w 10 dev wifi connect "$SSID" password "$PASSWORD"
else
    nmcli -w 10 dev wifi connect "$SSID"
fi

# Resultado
if [[ $? -eq 0 ]]; then
    echo "✅ Connected to $SSID"
else
    echo "❌ Connection failed"
fi
