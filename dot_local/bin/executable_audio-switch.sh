#!/bin/bash

# 1. Вытаскиваем ID и человеческие названия (Description) устройств
# Этот блок собирает информацию и склеивает ID с красивым именем
DEVICES=$(pactl list sinks | awk '
    /^Sink #/ { id = substr($2, 2) }
    /Description:/ { 
        sub(/^[ \t]*Description:[ \t]*/, ""); 
        print id " | " $0 
    }
')

if [ -z "$DEVICES" ]; then
    notify-send "Аудио" "Устройства воспроизведения не найдены" -i audio-speakers
    exit 1
fi

# 2. Определяем режим запуска (Терминал или Графика)
if [ -t 1 ]; then
    SELECTED=$(echo "$DEVICES" | fzf --header="Выберите аудиовыход:" --height=40% --layout=reverse)
else
    SELECTED=$(echo "$DEVICES" | rofi -dmenu -p "Звуковой выход" -theme-str 'window {width: 40%;}')
fi

if [ -z "$SELECTED" ]; then
    exit 0
fi

# 3. Извлекаем ID устройства (всё, что идет до разделителя " | ")
DEVICE_ID=$(echo "$SELECTED" | awk -F ' | ' '{print $1}')

# 4. Переключаем аудиовыход по умолчанию
if wpctl set-default "$DEVICE_ID" 2>/dev/null || pactl set-default-sink "$DEVICE_ID" 2>/dev/null; then
    # Берем красивое имя после разделителя для уведомления
    DEVICE_NAME=$(echo "$SELECTED" | awk -F ' | ' '{print $2}')
    notify-send "Аудиовыход изменен" "$DEVICE_NAME" -i audio-speakers -h string:x-canonical-private-synchronous:audio-switch
else
    notify-send "Ошибка Аудио" "Не удалось переключить устройство" -i dialog-error
fi
