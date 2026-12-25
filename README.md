# Помощник авто курьера

Flutter-приложение (Android) для водителей и курьеров: учёт топлива, приёмка автомобиля, QR-коды и контакты.

## Возможности

- **Калькулятор топлива** — расчёт расхода на маршрут по пробегу и расходу л/100 км, учёт топлива в баке, нескольких заправок и добавочных литров. История расчётов с редактированием и удалением; расход по умолчанию сохраняется в настройках.
- **Приёмка машины** — чек-лист осмотра автомобиля, пробег, уровень топлива и заметки. Итог сохраняется в историю, записи можно просматривать и удалять.
- **QR-коды** — распознавание QR из галереи или по фото, сохранение, показ и копирование кодов.
- **Аккаунты** — список ФИО/телефон/тип/заметка, копирование телефона в буфер обмена.

## Конфиденциальность

Все данные хранятся только локально на устройстве (SQLite и SharedPreferences). Приложение не использует сеть, рекламу и аналитику, системное резервное копирование отключено. Политика конфиденциальности доступна в приложении и в [`docs/privacy_policy.md`](docs/privacy_policy.md).

## Стек

- Flutter, Material 3 (`material_ui`)
- `sqflite` — локальная база SQLite (`courier_helper.db`, версия схемы 4)
- `shared_preferences` — настройки
- `image_picker`, `mobile_scanner`, `qr_flutter` — работа с QR
- Android (Gradle Kotlin DSL, `applicationId com.gagarinsk.courierhelper`)

## Структура проекта

```
lib/
  main.dart
  models/          # модели данных
  screens/         # экраны приложения
  services/        # база данных и настройки
test/              # unit-тесты моделей и настроек
docs/              # политика конфиденциальности и чек-лист публикации
android/           # Android-конфигурация
assets/            # иконки
```

## Запуск

```bash
flutter pub get
flutter run
```

## Тесты и анализ

```bash
flutter analyze
flutter test
```

## Сборка release (Android)

Для подписи создайте `android/key.properties` (файл добавлен в `.gitignore`):

```properties
storePassword=...
keyPassword=...
keyAlias=...
storeFile=...
```

`storeFile` — путь к keystore (относительно `android/app` или абсолютный). Если `android/key.properties` отсутствует, release-сборка подписывается debug-ключом.

```bash
flutter build apk --release
flutter build appbundle --release
```

Перед публикацией см. [`docs/publication_checklist.md`](docs/publication_checklist.md).
