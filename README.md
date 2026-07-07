# Police Radar — iOS (SwiftUI)

MVP-каркас приложения из ТЗ. Работает **без бэкенда** (in-memory mock-сервисы), поэтому его
можно сразу собрать и покликать в Xcode Simulator. Архитектура рассчитана на замену mock-сервисов
на Firebase/Supabase без переписывания UI.

## Как открыть проект

В Xcode нет способа сгенерировать `.xcodeproj` без самого Xcode, поэтому:

1. Xcode → File → New → Project → iOS → **App**.
   - Product Name: `PoliceRadar`
   - Interface: **SwiftUI**, Language: **Swift**
   - Убрать галочки Core Data / Tests (не нужны для MVP).
2. Удали автосгенерированные `ContentView.swift` и `PoliceRadarApp.swift` из нового проекта.
3. Перетащи в Xcode всю папку `PoliceRadar/` из этого репозитория (с сохранением групп/папок,
   "Copy items if needed" включено).
4. Добавь ключи из [`Resources/Info-plist-keys.md`](PoliceRadar/Resources/Info-plist-keys.md) в Info.plist таргета.
5. Minimum Deployment: **iOS 17.0** (используется `onChange(of:)` с двумя параметрами, `PhotosPicker`).
6. Cmd+R — приложение запустится с онбордингом → регистрацией → картой/чатом/профилем/настройками
   на моках, без сети и без Firebase-ключей.

## Структура

```
PoliceRadar/
  App/                  — точка входа, AppState (DI-контейнер), корневая навигация
  DesignSystem/         — цвета, police-checker паттерн, pulse-эффект
  Models/                — User, PoliceMarker, ChatMessage, MarkerType, UserLevel
  Services/
    Protocols/            — AuthServiceProtocol, MarkerServiceProtocol, ChatServiceProtocol
    Mock/                 — in-memory реализации протоколов (рабочие, для разработки/демо)
    KeychainHelper, ProfanityFilter, ExifReader, LocationManager
  Features/
    Onboarding, Auth, Main, Map, Profile, Chat, Settings
```

Все экраны обращаются к данным только через протоколы (`AuthServiceProtocol` и т.д.), а не напрямую
к мокам — это единственная точка, которую нужно поменять на реальный backend.

## Что реализовано из ТЗ

- **§1 Онбординг/авторизация** — запрос геолокации с объяснением, username+password, сессионный
  токен в Keychain, автологин. Пароль в моке хэшируется SHA256 **только для демо** — на реальном
  сервере обязателен bcrypt/argon2, хэш никогда не должен формироваться на клиенте боевым способом.
- **§2 Карта и метки** — MapKit, live-обновления через Combine publisher (заменяется на Firestore/
  Supabase listener), лимит комментария 50 символов со счётчиком, EXIF-парсинг фото
  (`ExifReader.swift`), автопротухание меток по таймеру, голосование "ещё здесь"/"уже уехали",
  5 типов меток с иконками.
- **§3 Профиль и уровни** — 5 уровней по порогам меток, история собственных меток, статус
  "проверенный репортер".
- **§4 Чат** — только текст (в UI физически нет кнопки прикрепления фото/голоса), клиентский
  стоп-словный фильтр + rate-limit, кнопка "Пожаловаться", еженедельная очистка по воскресеньям
  (в моке — таймером в приложении; **на проде обязательно перенести на серверный cron**, иначе не
  сработает при закрытом приложении).
- **§5 Безопасность** — токен в Keychain (не UserDefaults), удаление аккаунта прямо в приложении,
  анонимность меток для чужих пользователей (author ID не показывается в UI).
- **§10 Дизайн** — цветовая палитра, police-checker разделитель, pulse-индикатор live-статуса,
  щиты как база иконографии уровней.
- **§11 App Store** — заготовки Terms/Privacy-ссылок в Settings, обязательный чекбокс согласия при
  регистрации, кнопка удаления аккаунта, шаблон App Review Notes и Info.plist-ключей.

## Что осознанно НЕ реализовано (следующие шаги)

Эти пункты требуют реального backend/железа/дополнительных таргетов и не могут быть честно
"написаны и проверены" без Mac + Xcode + аккаунта разработчика, поэтому оставлены как чёткие TODO:

1. **Реальный backend** — заменить `MockAuthService`/`MockMarkerService`/`MockChatService` на
   Firebase (Firestore + Auth + Storage + Cloud Functions для cron/rate-limit) или Supabase
   (Postgres + Realtime + Edge Functions). Протоколы уже готовы под подмену.
2. **Push-уведомления (APNs)** — geofencing по radius из Settings, отправка через Cloud Function
   при появлении новой метки в радиусе пользователя.
3. **CarPlay-таргет** — отдельный CarPlay Scene с укрупнёнными кнопками без набора текста.
4. **watchOS companion app** — отдельный таргет с WatchConnectivity, сводка ближайших меток + haptics.
5. **Siri Shortcuts / App Intents** — "Эй Siri, добавь метку" без взгляда на экран.
6. **Vision-размытие лиц/номеров** — перед загрузкой фото в Storage прогонять через
   `VNDetectFaceRectanglesRequest` (лица) и кастомную/CoreML-модель для номерных знаков —
   помечено `TODO(prod)` в `MockMarkerService.createMarker`.
7. **Тепловая карта (heatmap)** — агрегация исторических меток по дням недели/времени суток,
   отдельный слой на MKMapView или `MKHeatmapOverlay`.
8. **Оффлайн-кэш** — CoreData/SQLite слой для последних меток и тайлов карты.
9. **Админ-панель модерации** — отдельный веб-проект (вне iOS-репозитория).
10. **TTS-оповещения "метка через 500 метров"** — AVSpeechSynthesizer + геофенсинг по маршруту.

## Важно про тестирование

Сборка и запуск проверялись логически (по синтаксису и API SwiftUI/MapKit/PhotosUI на iOS 17), но
**не компилировались физически** — эта машина без Mac/Xcode. Перед мержем обязательно:
1. Собрать проект в Xcode (Cmd+B) и поправить возможные мелкие несостыковки типов.
2. Прогнать golden path руками в Simulator: онбординг → регистрация → добавление метки с фото →
   голосование → чат → выход → повторный вход (автологин через Keychain) → удаление аккаунта.
