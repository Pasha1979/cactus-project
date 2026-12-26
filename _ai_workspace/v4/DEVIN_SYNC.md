# DEVIN SYNC — runbook полной синхронизации (v1, 26.12.2026)

> **Триггер:** пользователь пишет «Синхронизируй проект и Devin» (или похожее).
> **Роль документа:** Devin на ЛЮБОМ компьютере читает этот файл и приводит
> проект + локальные настройки Devin к эталону с GitHub.
> **Эталон-инвентарь:** `_ai_workspace/v4/DEVIN_INVENTORY.md` (автоген,
> обновляется `npm run brain:devin-inv`).
> **Канонические конфиги:** `_ai_workspace/devin-config/` (автоген, НЕ редактировать).

## Принципы

- Источник истины по КОДУ и конфигам Devin — этот git-репозиторий.
- Секреты и OAuth-токены в репо НЕ хранятся — их получают заново локально.
- Ничего не удалять на целевой машине без подтверждения; отличия репортить.
- В конце — `npm run brain:devin-inv` + при расхождениях обновить инвентарь
  и закоммитить (это и есть «обновление руководства»).

## Шаг 0. Проверка окружения (Windows)

Нужны: `git`, `node`+`npm`, `flutter`, `dart`, `uv`/`uvx`.
Отсутствующие ставить через winget (спросить пользователя перед установкой):

```bat
git --version && node --version && flutter --version && dart --version && uv --version
winget install Git.Git OpenJS.NodeJS.LTS Flutter.Flutter astral-sh.uv
```

Devin Desktop должен быть установлен и выполнен вход в ТОТ ЖЕ аккаунт Devin
(плагины account-upload и personal manifest подтягиваются из облака сами).

## Шаг 1. Проект

```bat
git clone https://github.com/Pasha1979/cactus-project.git   :: если папки нет
cd cactus-project
git fetch origin && git checkout main && git pull --ff-only :: если есть
npm install                                                :: prepare → git hooks
```

Если есть локальные незакоммиченные правки — `git stash` и сообщить пользователю.

## Шаг 2. Пользовательские конфиги Devin

Файлы-источники (в репо): `_ai_workspace/devin-config/`
Файлы-цели: `%APPDATA%\devin\` (обычно `C:\Users\<имя>\AppData\Roaming\devin\`)

| Откуда | Куда |
|---|---|
| `user-config.json` | `%APPDATA%\devin\config.json` |
| `user-mcp_config.json` | `%APPDATA%\devin\mcp_config.json` |
| `project-mcp_config.json` | уже в git: `.devin/mcp_config.json` |

Перед копированием: если имя пользователя на этой машине НЕ `user` — заменить
в путях `C:\Users\user` на актуальное (встречается в `davinci-resolve`).

Существующие на целевой машине конфиги сохранить как `*.bak-<дата>` перед
перезаписью. `.devin/mcp_config.local.json` (секреты) НЕ трогать — его нет в репо.

## Шаг 3. MCP: проверка и авторизация

```bat
devin mcp list
```

- HTTP/OAuth-серверы (github и др.) → `devin mcp login <имя>` (откроет браузер).
- Серверы со `disabled: true` (unity, davinci-resolve, windows-mcp) — оставить
  выключенными; их программы ставить НЕ нужно, пока не попросят.
- stdio-серверы проверить: `context7` (npx), `dart` (flutter SDK).

## Шаг 4. Локальные зависимости проекта (вне git)

`_local_untracked/mcp_flutter` — MCP-сервер flutter-mcp-toolkit (нужен для
flutter-mcp-toolkit коннектора проекта). В git НЕ входит.

```bat
mkdir _local_untracked
git clone https://github.com/Arenukvern/mcp_flutter _local_untracked/mcp_flutter
cd _local_untracked/mcp_flutter
git checkout d5b307317adaa2c2a755509316fbd7b1f58ab49e   :: пин из DEVIN_INVENTORY
cd mcp_server_dart && dart pub get && cd ..\..
```

Проверка: `dart _local_untracked/mcp_flutter/mcp_server_dart/bin/flutter_mcp_toolkit_server.dart --help`
(или просто запустить Devin — сервер стартует сам).

## Шаг 5. Плагины, skills, hooks, правила

- Плагины: после входа в аккаунт — `devin plugins list` (эталон: `devin_playbooks`).
- Skills: из плагинов + `.devin/skills/` (в git).
- Git hooks: `npm install` уже поставил `scripts/hooks/post-commit`.
- Always-on правила: `.windsurfrules`, `_ai_workspace/v4/04_ПРАВИЛА.md` — в git,
  подхватываются сами. Глобальные `~/.codeium/windsurf/memories/global_rules.md`
  сейчас пусты — переносить нечего.
- Сессии/история чатов НЕ синхронизируются (и не нужно).

## Шаг 6. Верификация и обновление руководства

```bat
npm run brain:devin-inv
```

Сравнить свежий `_ai_workspace/v4/DEVIN_INVENTORY.md` с эталоном в git:
- Отличия только в путях/датах → ОК.
- Отличия в СПИСКАХ (MCP, plugins, skills, tools) → устранить и перегенерировать.
- Если на ЭТОМ компьютере что-то меняли в Devin (новый MCP, плагин, permission)
  → обязательно `npm run brain:devin-inv` + commit + push, чтобы эталон обновился.

Финальный статус пользователю простым языком: что синхронизировано, что
потребовало логина/установки, что осталось отличаться.

## Известные ограничения

- Пути в конфигах содержат `C:\Users\user` — на машине с другим именем
  пользователя править после копирования (шаг 2).
- `davinci-resolve`, `unity`, `windows-mcp` выключены — конфиги копируются,
  но программы-источники не ставим.
- OAuth-токены (`%APPDATA%\devin\mcp\oauth`) локальны — только `devin mcp login`.
