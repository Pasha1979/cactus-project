# DEVIN INVENTORY (автоген) · 2026-12-26 · `main` · 4b77218 chore(brain): checkpoint + handoff после с

> Эталон для синхронизации. Обновление: `npm run brain:devin-inv`.
> Runbook: `_ai_workspace/v4/DEVIN_SYNC.md`.

## Машина-источник
- Пользователь: `user` · ОС: Windows
- Devin config dir: `C:\Users\user\AppData\Roaming\devin`

## Проект (git)
- remote: https://github.com/Pasha1979/cactus-project.git · ветка: `main` · последнего коммита: 4b77218 chore(brain): checkpoint + handoff после синхронизации Devin
- Незакоммиченных изменений на момент генерации: 5

## Плагины (1)
| Плагин | Origin | Тип |
|---|---|---|
| account-upload:devin_playbooks | managed | required |

## MCP-серверы
### Пользовательские (%APPDATA%\devin\mcp_config.json)

| Сервер | Транспорт/команда | Статус |
|---|---|---|
| `context7` | stdio: npx -y @upstash/context7-mcp | — |
| `github` | HTTP https://api.githubcopilot.com/mcp/ | — |
| `unity` | HTTP http://127.0.0.1:8080/mcp | ⛔ disabled |
| `davinci-resolve` | stdio: C:\Users\user\AppData\Local\davinci-resolve-mcp\venv\Scripts\python.exe C:\Users\user\AppData\Local\davinci-resolve-mcp\src\server.py | ⛔ disabled |
| `windows-mcp` | stdio: uvx --with opencv-python windows-mcp serve --tools Screenshot,Snapshot,Click,Type,Scroll,App | ⛔ disabled no:ControlStatus |

### .devin/mcp_config.json (проект, в git)

| Сервер | Транспорт/команда | Статус |
|---|---|---|
| `dart` | stdio: dart mcp-server | — |
| `flutter-mcp-toolkit` | stdio: dart _local_untracked/mcp_flutter/mcp_server_dart/bin/flutter_mcp_toolkit_server.dart --dart-vm-host=localhost --dart-vm-port=8181 --resources --images --dynamics | — |
_Проектные local MCP: нет_

## Skills (1)

- `cache/account-upload_devin_playbooks-455304b6/95cf78374a35a7f550e300f86ea25b3c8b4f1e646cf1f4daaf810f5a85ada27a/skills/hi-i-m-devin/SKILL.md`

## Permissions (user config.json)
35 правил allow · deny: 0 · ask: 0
Каноническая копия: `_ai_workspace/devin-config/user-config.json`

## Hooks / правила
- Git hooks: `scripts/hooks/` (install.mjs, post-commit) — ставятся `npm install` (prepare)
- Always-on правила: `.windsurfrules`, `_ai_workspace/v4/04_ПРАВИЛА.md`
- Глобальные правила Windsurf: `~/.codeium/windsurf/memories/global_rules.md` (сейчас пуст)
- Глобальные правила Devin: `_ai_workspace/devin-config/user-AGENTS.md` → `%APPDATA%\devin\AGENTS.md` (триггер команды синхронизации на уровне пользователя)

## Внешние программы (нужны для MCP/проекта)
| Программа | Установлена | Версия |
|---|---|---|
| `git` | ✅ | git version 2.48.1.windows.1 |
| `node` | ✅ | v24.16.0 |
| `npm` | ✅ | 11.13.0 |
| `npx` | ✅ | 11.13.0 |
| `flutter` | ✅ | Flutter 3.50.0 • channel stable • https://github.com/flutter/flutter.git |
| `dart` | ✅ | Dart SDK version: 3.14.0 (stable) (Wed Nov 4 16:28:39 2026 -0800) on "windows_x64" |
| `uv` | ✅ | uv 0.13.10 (e3e7c1eac 2026-11-24 x86_64-pc-windows-msvc) |
| `uvx` | ✅ | uvx 0.13.10 (e3e7c1eac 2026-11-24 x86_64-pc-windows-msvc) |
| `python` | ❌ | — |
| `devin-desktop` | ✅ | 1.149.1 |

## Локальные git-зависимости (НЕ в git, воспроизводятся)
- `_local_untracked/mcp_flutter` → https://github.com/Arenukvern/mcp_flutter.git · HEAD: d5b3073 Merge pull request #223 from Arenukvern/changesets/version-packages
  - Восстановление: `git clone https://github.com/Arenukvern/mcp_flutter _local_untracked/mcp_flutter` + `dart pub get` в `mcp_server_dart/`

## Что требует ручной авторизации на новом ПК
- OAuth MCP: `devin mcp login github` (и др. HTTP-серверы)
- Плагины account-upload: подтягиваются после входа в аккаунт Devin
