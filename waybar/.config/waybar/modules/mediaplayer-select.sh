#!/bin/bash

CONFIG_DIR="$HOME/.config/waybar"
SELECTED_FILE="$CONFIG_DIR/modules/mediaplayer_selected.txt"

players=$(playerctl -l 2>/dev/null)

if [ -z "$players" ]; then
    notify-send "Media Player" "Нет активных плееров"
    exit 0
fi

menu="Авто (любой)\n"

while IFS= read -r player; do
    # Пропускаем пустые строки и строки только с пробелами
    if [[ -z "${player// /}" ]]; then
        continue
    fi
    
    title=$(playerctl -p "$player" metadata title 2>/dev/null)
    artist=$(playerctl -p "$player" metadata artist 2>/dev/null)

    if [ -n "$title" ] || [ -n "$artist" ]; then
        menu+="$player  —  $artist - $title\n"
    else
        menu+="$player  —  ничего не играет\n"
    fi
done < <(echo "$players" | grep -v '^[[:space:]]*$')

selected=$(echo -e "$menu" | rofi -dmenu -i -p "Выберите плеер")

[ -z "$selected" ] && exit 0

mkdir -p "$CONFIG_DIR"

if [[ "$selected" == "Авто (любой)" ]]; then
    echo "auto" > "$SELECTED_FILE"
    notify-send "Media Player" "Режим: Автовыбор"
else
    # берём только id (до первого пробела)
    player_id=$(echo "$selected" | awk '{print $1}')
    echo "$player_id" > "$SELECTED_FILE"
    notify-send "Media Player" "Закреплён: $player_id"
fi

pkill -RTMIN+5 waybar