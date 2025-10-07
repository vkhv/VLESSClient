
# 🎛️ Как добавить VLESSClient в Control Center macOS

## Способ 1: Через Shortcuts (Быстрые команды) ⭐ РЕКОМЕНДУЕТСЯ

### Шаг 1: Создайте Shortcut

1. Откройте приложение **Shortcuts** (Быстрые команды)
2. Нажмите **"+"** для создания нового
3. Добавьте действие **"Run Shell Script"**
4. Вставьте команду:
   ```bash
   osascript /tmp/vpn-toggle.scpt
   ```
5. Назовите: **"VPN"**
6. Нажмите **Done**

### Шаг 2: Добавьте в Control Center

1. **System Settings** → **Control Center**
2. Найдите раздел **"Shortcuts"**
3. Найдите ваш **"VPN"** shortcut
4. Измените на **"Show in Control Center"**

✅ Готово! Теперь VPN в Control Center!

---

## Способ 2: Menu Bar (Уже работает!)

VLESSClient уже в menu bar! В macOS 13+:

1. Запустите VLESSClient
2. Иконка появится в menu bar (строка меню)
3. В Control Center нажмите **"..."** (три точки)
4. **"Customize Control Center"**
5. Найдите VLESSClient
6. Перетащите в активную область

---

## Способ 3: Через Automator (Альтернатива)

1. Откройте **Automator**
2. Создайте **Quick Action**
3. Добавьте **"Run Shell Script"**
4. Команда: `osascript /tmp/vpn-toggle.scpt`
5. Сохраните как **"VPN Toggle"**
6. System Settings → Keyboard → Shortcuts → Services
7. Назначьте горячую клавишу (например ⌘⇧V)

---

## 🎯 Быстрый способ (прямо сейчас):

1. Откройте **Shortcuts app**
2. Нажмите **+**
3. Найдите **"Run Shell Script"**
4. Вставьте: `osascript /tmp/vpn-toggle.scpt`
5. Назовите **"VPN"**
6. **System Settings** → **Control Center** → **Shortcuts** → включите **"VPN"**

Теперь в Control Center есть переключатель VPN! 🎉

