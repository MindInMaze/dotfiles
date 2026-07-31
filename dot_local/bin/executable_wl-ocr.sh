#!/bin/bash

# Создаем временный файл для скриншота
TMP_IMG=$(mktemp /tmp/ocr_XXXXXX.png)

# 1. Захватываем область экрана. Если пользователь нажал Esc, скрипт тихо завершится.
if ! grim -g "$(slurp)" "$TMP_IMG"; then
    rm -f "$TMP_IMG"
    exit 0
fi

# Отправляем уведомление, что процесс пошел (чтобы не думать, зависла ли система)
notify-send "OCR" "Распознавание текста..." -i edit-select-all -h string:x-canonical-private-synchronous:ocr

# 2. Запускаем Tesseract. Используем русский и английский языки одновременно.
# Опция '-' заставляет Tesseract выводить текст в stdout вместо файла.
OCR_TEXT=$(tesseract "$TMP_IMG" - -l rus+eng 2>/dev/null)

# Удаляем временную картинку
rm -f "$TMP_IMG"

# 3. Проверяем, нашлось ли что-нибудь
if [ -n "$OCR_TEXT" ]; then
    # Очистка текста через sed:
    # 1. Срезаем пробелы и табы в начале и конце каждой строки
    # 2. Удаляем пустые строки
    CLEANED_TEXT=$(echo "$OCR_TEXT" | sed -e 's/^[ \t]*//;s/[ \t]*$//' -e '/^$/d')

    # Записываем чистый текст в буфер обмена
    echo -n "$CLEANED_TEXT" | wl-copy
    
    # Показываем превью в уведомлении
    notify-send "OCR Успешно" "${CLEANED_TEXT:0:60}..." -i edit-paste
else
    notify-send "OCR Ошибка" "Текст не обнаружен" -i dialog-error
fi
