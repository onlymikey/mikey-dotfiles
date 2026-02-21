#!/usr/bin/env bash
set -euo pipefail

# Rescan para lista actualizada
nmcli dev wifi rescan >/dev/null 2>&1 || true

# Usamos separadores seguros:
# - nmcli: separador = TAB
# - fzf: display bonito, pero el payload real via TAB al final
SEP=$'\t'

# Trae: SSID<TAB>SECURITY<TAB>SIGNAL
# Nota: some hidden networks pueden salir SSID vacío; los filtramos.
mapfile -t LINES < <(
  nmcli -t -f SSID,SECURITY,SIGNAL dev wifi \
  | awk -F'\t' 'NF>=3 && $1!="" {print}'
)

[[ ${#LINES[@]} -eq 0 ]] && { echo "No Wi-Fi networks found."; exit 1; }

# Construye menú:
#   [DISPLAY COLUMNA] ... <TAB>SSID<TAB>SECURITY
MENU=$(
  printf '%s\n' "${LINES[@]}" \
  | awk -F'\t' '{
      ssid=$1; sec=$2; sig=$3;
      # display fijo + payload al final
      printf "%-30s  %4s%%  %-20s\t%s\t%s\n", ssid, sig, sec, ssid, sec
    }'
)

CHOSEN=$(printf '%s\n' "$MENU" | fzf --ansi --prompt="Select Wi-Fi > " --layout=reverse --height=80%)
[[ -z "$CHOSEN" ]] && exit 0

# Extrae SSID y SECURITY del payload (después del TAB)
SSID=$(printf '%s' "$CHOSEN" | awk -F'\t' '{print $(NF-1)}')
SECURITY=$(printf '%s' "$CHOSEN" | awk -F'\t' '{print $NF}')

# Conexiones guardadas (mejor comparar por NAME exacto)
if nmcli -t -f NAME connection show | grep -Fxq "$SSID"; then
  echo "Reconnecting to '$SSID'..."
  nmcli connection up "$SSID" && { echo "✅ Connected"; exit 0; }
fi

# Pedir contraseña si necesario
if [[ "$SECURITY" != "--" && -n "$SECURITY" ]]; then
  read -rsp "Password for '$SSID': " PASSWORD
  echo
  nmcli -w 10 dev wifi connect "$SSID" password "$PASSWORD"
else
  nmcli -w 10 dev wifi connect "$SSID"
fi

echo "✅ Connected to '$SSID'"
