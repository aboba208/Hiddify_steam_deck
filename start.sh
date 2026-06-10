#!/bin/bash

# Настройки
PASS="0573"
RESOURCES_PATH="$(dirname "$(readlink -f "$0")")"
BINARY_PATH="$RESOURCES_PATH/hiddify"
LOG_FILE="/home/deck/hiddify_launch.log"

echo "--- Launching Hiddify at $(date) ---" > "$LOG_FILE"

# Переходим в рабочую директорию
cd "$RESOURCES_PATH"

# Очищаем библиотеки Steam, чтобы они не ломали Hiddify
export LD_PRELOAD=""
export LD_LIBRARY_PATH="$RESOURCES_PATH/usr/lib:$RESOURCES_PATH/lib"

# Базовые переменные окружения
export XDG_RUNTIME_DIR=/run/user/1000

# Разрешаем root-пользователю доступ к текущему экрану (критично для обоих режимов!)
xhost +local: >> "$LOG_FILE" 2>&1 || true

# Проверяем режим работы (Игровой или Рабочий стол)
if [ "$XDG_SESSION_TYPE" = "wayland" ] || [ -n "$GAMESCOPE_WAYLAND_DISPLAY" ]; then
    echo "Detected Gaming Mode (Gamescope/Wayland)" >> "$LOG_FILE"
    export DISPLAY=${DISPLAY:-:1}
    WINDOW_FLAGS="--window-size=1280,800"
else
    echo "Detected Desktop Mode (X11)" >> "$LOG_FILE"
    export DISPLAY=${DISPLAY:-:0}
    WINDOW_FLAGS=""
fi

echo "Starting binary with DISPLAY=$DISPLAY and LD_LIBRARY_PATH: $LD_LIBRARY_PATH" >> "$LOG_FILE"

# ЗАПУСК с авто-вводом пароля и пробросом правильного DISPLAY
echo "$PASS" | sudo -S -E env LD_LIBRARY_PATH="$LD_LIBRARY_PATH" DISPLAY="$DISPLAY" "$BINARY_PATH" --no-sandbox $WINDOW_FLAGS >> "$LOG_FILE" 2>&1

if [ $? -ne 0 ]; then
    echo "Launch failed with exit code $?" >> "$LOG_FILE"
fi


echo "Starting binary with LD_LIBRARY_PATH: $LD_LIBRARY_PATH" >> "$LOG_FILE"

# ЗАПУСК с принудительным сохранением переменной XAUTHORITY и вводом пароля
echo "$PASS" | sudo -S -E env LD_LIBRARY_PATH="$LD_LIBRARY_PATH" XAUTHORITY="$XAUTHORITY" "$BINARY_PATH" --no-sandbox >> "$LOG_FILE" 2>&1

if [ $? -ne 0 ]; then
    echo "Launch failed with exit code $?" >> "$LOG_FILE"
fi
