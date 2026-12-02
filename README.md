# My Cactus — коллекционер кактусов

Flutter-приложение: **один проект** с платформенными папками `android/` и `windows/` (общий код в `lib/`). Целевая версия: **1.2.0**.

## Документы проекта

- [docs/decisions/DECISIONS.md](docs/decisions/DECISIONS.md) — 32 решения владельца (дословно, baseline)
- [docs/PROJECT_RULES.md](docs/PROJECT_RULES.md) — правила работы для любого ИИ-ассистента
- [docs/features/FEATURE_REGISTRY.md](docs/features/FEATURE_REGISTRY.md) — реестр файлов функций (Android × Windows)
- [docs/platform/PLATFORM_DIFF_REGISTRY.md](docs/platform/PLATFORM_DIFF_REGISTRY.md) — реестр различий платформ
- [docs/cleanup/JUNK_INVENTORY.md](docs/cleanup/JUNK_INVENTORY.md) — инвентарь мусора (~102.85 MB)
- `_ai_workspace/` — мозг проекта (brain v4): планы, реестры знаний, архив документации

## Страховка

- Ветка `archive/legacy-2026-11-17` и тег `pre-rebuild-baseline` — точка возврата перед пересборкой.

## Главное правило

**Ничего не удаляем без архива.** Ноль потерь: полнота доказывается счётчиками в реестрах (R-007).

## Секреты и ключи (env.json)

Ключи API вынесены из кода в локальный файл `env.json` в корне репозитория (в `.gitignore`, в репозиторий не попадает). Шаблон — `env.example.json`. Команды выполняются из корня проекта.

### env.json (корень репо, НЕ коммитить)

```json
{
  "YANDEX_CLIENT_ID": "...",
  "YANDEX_CLIENT_SECRET": "...",
  "OPENWEATHER_API_KEY": "...",
  "TRANSLATION_API_TOKEN": "...",
  "TRANSLATION_API_REFERER": "https://lingvanex.com/translate/",
  "SUPABASE_URL": "https://....supabase.co",
  "SUPABASE_ANON_KEY": "sb_publishable_...",
  "MSIX_CERT_PASSWORD": "..."
}
```

### Запуск и сборка

Из корня проекта:

```bash
flutter run -d windows --dart-define-from-file=env.json
flutter run -d android --dart-define-from-file=env.json
flutter build apk --dart-define-from-file=env.json
flutter build windows --dart-define-from-file=env.json
```

**Важно:** без `--dart-define-from-file=env.json` ключи не попадают в приложение — все сервисы с ключами (Supabase-синхронизация, Яндекс.Диск, погода, переводчик) молча работают в локальном режиме, краша нет. То же при полном отсутствии `env.json`: сервисы пишут в лог «Ключ ИМЯ_КЛЮЧА не настроен (env.json)» и пропускают запрос.

### Подпись MSIX (Windows-пакет)

`certificate_password` убран из `pubspec.yaml`. Пароль — только в `env.json` (`MSIX_CERT_PASSWORD`). При создании пакета передавать флагом:

```bash
dart run msix:create --certificate-password=<MSIX_CERT_PASSWORD>
```

(подставить значение из `env.json`; в командной строке не сохранять историю с паролем).
