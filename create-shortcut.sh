#!/bin/bash

# Скрипт для создания Shortcut для Control Center
# macOS 13+ поддерживает добавление shortcuts в Control Center

SHORTCUT_NAME="VPN Toggle"
SHORTCUT_FILE="$HOME/Library/Shortcuts/VPN Toggle.shortcut"

cat << 'EOF'
╔════════════════════════════════════════════════════════════════════╗
║        🎛️  ДОБАВЛЕНИЕ VPN В CONTROL CENTER (Пункт управления)     ║
╚════════════════════════════════════════════════════════════════════╝

Создаю интеграцию с Control Center macOS...

СПОСОБ 1: ЧЕРЕЗ SHORTCUTS APP (РЕКОМЕНДУЕТСЯ)
═══════════════════════════════════════════════════════════════════

Создам Shortcut который можно добавить в Control Center!

EOF

# Создаём директорию для shortcuts
mkdir -p "$HOME/Library/Shortcuts"

# Создаём AppleScript для управления VPN
SCRIPT_PATH="/tmp/vpn-toggle.scpt"
cat > "$SCRIPT_PATH" << 'APPLESCRIPT'
#!/usr/bin/osascript

-- Проверяем запущен ли VPN (xray на порту 10808)
set vpnRunning to false
try
    do shell script "lsof -i :10808 | grep LISTEN"
    set vpnRunning to true
end try

if vpnRunning then
    -- VPN запущен, отключаем
    display notification "Отключение VPN..." with title "VLESSClient"
    try
        do shell script "pkill -f xray"
        delay 1
        display notification "VPN отключён" with title "VLESSClient"
    on error
        display notification "Ошибка отключения" with title "VLESSClient"
    end try
else
    -- VPN не запущен, запускаем VLESSClient
    display notification "Запуск VPN..." with title "VLESSClient"
    try
        do shell script "open /tmp/VLESSClient/standalone/VLESSClient.app"
        delay 2
        display notification "VLESSClient запущен. Нажмите 'Подключить' в приложении" with title "VLESSClient"
    on error
        display notification "Ошибка запуска" with title "VLESSClient"
    end try
end if
APPLESCRIPT

chmod +x "$SCRIPT_PATH"

cat << EOF

✅ Создан скрипт: $SCRIPT_PATH


📋 ИНСТРУКЦИЯ ПО ДОБАВЛЕНИЮ В CONTROL CENTER:
═══════════════════════════════════════════════════════════════════

ШАГ 1: Создайте Shortcut
────────────────────────────────────────────────────────────────────

1. Откройте приложение "Shortcuts" (Быстрые команды)

2. Нажмите "+" чтобы создать новый Shortcut

3. Добавьте действие "Run Shell Script" (Выполнить скрипт Shell)

4. Вставьте эту команду:

   osascript /tmp/vpn-toggle.scpt

5. Назовите Shortcut: "VPN Toggle" или "VPN Переключатель"

6. Нажмите Done (Готово)


ШАГ 2: Добавьте в Control Center
────────────────────────────────────────────────────────────────────

1. Откройте System Settings (Системные настройки)

2. Перейдите в Control Center (Пункт управления)

3. Прокрутите вниз до раздела "Shortcuts"

4. Найдите ваш "VPN Toggle" shortcut

5. Измените на "Show in Control Center" (Показывать в пункте управления)

6. Готово! Теперь VPN будет в Control Center 🎉


═══════════════════════════════════════════════════════════════════


СПОСОБ 2: MENU BAR ИНТЕГРАЦИЯ (УЖЕ РАБОТАЕТ)
═══════════════════════════════════════════════════════════════════

VLESSClient уже имеет иконку в menu bar!

В macOS 13+ menu bar items автоматически доступны в Control Center:

1. Откройте Control Center
2. Нажмите на три точки (...)
3. Выберите "Customize Control Center"
4. Найдите VLESSClient в списке
5. Перетащите в Control Center

Иконка VPN будет доступна напрямую! 🎯


═══════════════════════════════════════════════════════════════════


🚀 БЫСТРЫЙ СТАРТ:
───────────────────────────────────────────────────────────────────

1. Откройте Shortcuts app

2. Создайте новый Shortcut:
   - Действие: "Run Shell Script"
   - Команда: osascript /tmp/vpn-toggle.scpt
   - Название: "VPN"

3. System Settings → Control Center → Shortcuts
   → Включите ваш VPN shortcut

4. Теперь в Control Center есть кнопка VPN! ✨


💡 ДОПОЛНИТЕЛЬНО:
───────────────────────────────────────────────────────────────────

Можно добавить иконку для shortcut:
1. В Shortcuts app
2. Нажмите на иконку shortcut
3. Выберите "Choose Icon"
4. Найдите иконку VPN или Shield


EOF
