#!/bin/bash
# Автор: Балюра Вячеслав, ПІ-241
# Лабораторна робота №3
# Розширений скрипт для аналізу файлів

# Директорія за замовчуванням
TARGET_DIR="${1:-/etc}"

# Розширення файлів
EXTENSION="${2:-conf}"

# Перевірка директорії
if [ ! -d "$TARGET_DIR" ]; then
    echo "Помилка: директорія $TARGET_DIR не існує"
    exit 1
fi

# Функція підрахунку об'єктів
count_items() {
    local dir=$1
    local type=$2

    find "$dir" -maxdepth 1 -type "$type" 2>/dev/null | wc -l
}

# Підрахунок об'єктів
files=$(count_items "$TARGET_DIR" "f")
dirs=$(count_items "$TARGET_DIR" "d")
links=$(count_items "$TARGET_DIR" "l")

# Завдання 1: файли з певним розширенням
extension_files=$(find "$TARGET_DIR" -maxdepth 1 \
    -type f -name "*.$EXTENSION" 2>/dev/null | wc -l)

# Завдання 3: рекурсивний підрахунок
recursive_files=$(find "$TARGET_DIR" -type f 2>/dev/null | wc -l)

# Завдання 4: загальний розмір файлів
total_size=$(find "$TARGET_DIR" -type f -printf '%s\n' 2>/dev/null |
    awk '{sum += $1} END {printf "%.2f", sum / 1024 / 1024}')

# Виведення результатів
echo "======================================"
echo "Статистика директорії $TARGET_DIR"
echo "======================================"

echo "Звичайні файли: $files"
echo "Директорії: $((dirs - 1))"
echo "Символічні посилання: $links"

echo "--------------------------------------"

echo "Файли з розширенням .$EXTENSION: $extension_files"
echo "Рекурсивно знайдено файлів: $recursive_files"
echo "Загальний розмір файлів: $total_size МБ"

echo "======================================"
