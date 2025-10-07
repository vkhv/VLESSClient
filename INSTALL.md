# Установка VLESSClient

## 🎯 Простая установка (Рекомендуется)

### Скачайте Standalone версию

**Это полностью автономное приложение - не требует дополнительных установок!**

1. Скачайте **VLESSClient-v1.0.0-Standalone.zip** из [Releases](https://github.com/vkhv/VLESSClient/releases)

2. Распакуйте архив (двойной клик)

3. Перетащите `VLESSClient.app` в папку `/Applications/`

4. При первом запуске:
   - Правой кнопкой мыши на приложении
   - Выберите **"Открыть"**
   - Подтвердите запуск

5. **Готово!** Всё работает из коробки! 🎉

### Что включено:
- ✅ VLESSClient.app - Главное приложение
- ✅ Xray-core - VPN движок (уже внутри!)
- ✅ GeoIP/GeoSite базы - Для маршрутизации
- ✅ Все зависимости

**Никаких дополнительных установок не требуется!**

---

## ⚙️ Установка для разработчиков

Если хотите собрать из исходников:

### 1. Установите Xray-core

```bash
brew install xray
```

### 2. Клонируйте репозиторий

```bash
git clone https://github.com/vkhv/VLESSClient.git
cd VLESSClient
```

### 3. Соберите приложение

```bash
# Обычная сборка
swift build -c release

# Или через Makefile
make build

# Или создайте .app bundle
./build-app.sh
```

### 4. Создайте standalone версию

```bash
./build-standalone.sh
```

---

## 📦 Разница между версиями

### VLESSClient-v1.0.0-Standalone.zip (~20 MB)
- ✅ Полностью автономное приложение
- ✅ Xray включён внутри
- ✅ Работает сразу после установки
- ✅ **Рекомендуется для большинства пользователей**

### VLESSClient-v1.0.0-macOS.zip (~1.7 MB)
- Только приложение без Xray
- Требует `brew install xray`
- Для опытных пользователей

---

## 🚀 Быстрый старт

После установки:

1. Запустите VLESSClient
2. Импортируйте VLESS URL:
   ```
   vless://UUID@SERVER:PORT?parameters#name
   ```
3. Нажмите "Подключить"
4. Готово! VPN работает 🎉

Подробнее в [README.md](README.md) и [QUICKSTART.md](QUICKSTART.md)
