#!/bin/bash

set -e
export LC_ALL=C

TEST_DIR=$(mktemp -d)
trap 'rm -rf "$TEST_DIR"' EXIT

# Створення тестових файлів
touch "$TEST_DIR/file1.conf"
touch "$TEST_DIR/file2.conf"
touch "$TEST_DIR/file3.txt"

mkdir "$TEST_DIR/subdir"
touch "$TEST_DIR/subdir/file4.txt"

ln -s "$TEST_DIR/file1.conf" "$TEST_DIR/link"

# Запуск скрипта
RESULT=$(bash count_files.sh "$TEST_DIR" conf)

echo "$RESULT"

# Перевірка результатів
echo "$RESULT" | grep -Fx "Звичайні файли: 3"
echo "$RESULT" | grep -Fx "Директорії: 1"
echo "$RESULT" | grep -Fx "Символічні посилання: 1"
echo "$RESULT" | grep -Fx "Файли з розширенням .conf: 2"
echo "$RESULT" | grep -Fx "Рекурсивно знайдено файлів: 4"
echo "$RESULT" | grep -Fx "Загальний розмір файлів: 0.00 МБ"

# Перевірка неіснуючої директорії
if bash count_files.sh "$TEST_DIR/missing" conf; then
    echo "Test failed"
    exit 1
fi

echo "All tests passed successfully"
