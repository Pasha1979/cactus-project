# DEVIN SYNC — runbook полной синхронизации (v2, 26.12.2026)

> **Триггер:** «Синхронизируй проект и Devin» / «подтяни cactus-project» и т.п.
> **Роль:** Devin на ЛЮБОМ компьютере выполняет шаги ниже без участия
> пользователя, кроме OAuth-логинов в браузере (шаг 5).
> **Эталон:** `_ai_workspace/v4/DEVIN_INVENTORY.md` ·
> **Конфиги:** `_ai_workspace/devin-config/` (источник, НЕ редактировать).

## Принципы

- Источник истины — этот git-репозиторий (`github.com/Pasha1979/cactus-project`).
- ВСЁ автоматизируется: Devin сам клонирует/пуллит, копирует конфиги,
  правит пути под локальное имя пользователя, ставит зависимости.
- Секреты/OAuth в репо не хранятся — только повторный логин.
- Ничего не удалять без подтверждения; отличия — репортить.
- В конце: `npm run brain:devin-inv` + commit/push обновлённого эталона.

## Шаг 0. НАЙТИ ИЛИ СКОПИРОВАТЬ РЕПОЗИТОРИЙ (полностью автоматом)

Выполняет Devin. Порядок:

1. Проверить, не открыт ли уже репозиторий: `git remote get-url origin`
   содержит `Pasha1979/cactus-project` → работаем в нём.
2. Иначе поиск по типичным местам:
   `%USERPROFILE%\CascadeProjects\cactus-project`, `%USERPROFILE%\Documents`,
   `%USERPROFILE%\Desktop`, `%USERPROFILE%` (имя `cactus-project`).
3. Не найден → клонировать:
   ```bat
   mkdir "%USERPROFILE%\CascadeProjects" 2>nul
   git clone https://github.com/Pasha1979/cactus-project.git "%USERPROFILE%\CascadeProjects\cactus-project"
   cd /d "%USERPROFILE%\CascadeProjects\cactus-project"
   ```
4. Если репо найден, но устарел: `git fetch origin && git checkout main && git pull --ff-only`.
   Грязное дерево → `git stash -u` + сообщить пользователю.
5. `npm install` (ставит зависимости и git-хуки через prepare).

> Бутстрап один раз: чтобы Devin ЗНАЛ про этот runbook на чужом ПК,
> либо репо уже открыт, либо сработало глобальное правило
> `%APPDATA%\devin\AGENTS.md` (шаг 2 ставит его при первой синхронизации;
> до этого — пользователь один раз просит «склонируй
> github.com/Pasha1979/cactus-project и синхронизируй»).

## Шаг 1. ОКРУЖЕНИЕ (автоматическая проверка, установка — с подтверждением)

```bat
git --version && node --version && flutter --version && dart --version && uv --version
```

Недостающее предложить через winget (спросить перед установкой):
`Git.Git`, `OpenJS.NodeJS.LTS`, `Flutter.Flutter`, `astral-sh.uv`.
Devin Desktop должен быть залогинен в ТОТ ЖЕ аккаунт — плагины
(account-upload) и personal manifest подтянутся из облака сами.

## Шаг 2. КОНФИГИ DEVIN (автоматом, включая чужое имя пользователя)

`%DEVIN%` = `%APPDATA%\devin`. Целевые файлы:

| Источник (в репо) | Цель |
|---|---|
| `devin-config/user-config.json` | `%DEVIN%\config.json` |
| `devin-config/user-mcp_config.json` | `%DEVIN%\mcp_config.json` |
| `devin-config/user-AGENTS.md` | `%DEVIN%\AGENTS.md` |
| `.devin/mcp_config.json` | уже в git, проверь наличие |

**Автозамена путей** — обязательна, если `%USERNAME%` ≠ `user`.
PowerShell, для каждого скопированного json:

```powershell
$p='%APPDATA%\devin\mcp_config.json'
(Get-Content $p -Raw) -replace [regex]::Escape('C:\Users\user'), $env:USERPROFILE |
  Set-Content $p -Encoding UTF8
```

(то же для `config.json`; в `AGENTS.md` путей нет).
Перед перезаписью существующих файлов — бэкап `*.bak-<дата>`.
`.devin/mcp_config.local.json` и `mcp\oauth\` НЕ трогать (секреты, локальные).

## Шаг 3. ПРОВЕРКА MCP

```bat
devin mcp list
```

Сверить с `_ai_workspace/v4/DEVIN_INVENTORY.md`:
- активные: `context7` (npx), `github` (HTTP), проектные `dart`,
  `flutter-mcp-toolkit`;
- выключенные (`disabled:true`): `unity`, `davinci-resolve`, `windows-mcp` —
  конфиги копируются, программы НЕ ставим;
- OAuth: `devin mcp login github` (и другие HTTP-серверы при запросе auth).

## Шаг 4. ЛОКАЛЬНАЯ ЗАВИСИМОСТЬ flutter-mcp-toolkit (автоматом)

`_local_untracked/mcp_flutter` вне git. Если отсутствует:

```bat
mkdir _local_untracked 2>nul
git clone https://github.com/Arenukvern/mcp_flutter _local_untracked/mcp_flutter
cd _local_untracked/mcp_flutter
git checkout d5b307317adaa2c2a755509316fbd7b1f58ab49e
cd mcp_server_dart && dart pub get && cd ..\..
```

Пин-коммит — из DEVIN_INVENTORY.md (актуальное значение там).

## Шаг 5. ПЛАГИНЫ / SKILLS / HOOKS / ПРАВИЛА

- Плагины: `devin plugins list` — эталон `devin_playbooks` (managed, из облака).
- Skills: плагины + `.devin/skills/` (в git).
- Git hooks: ставятся `npm install` (prepare → scripts/hooks/).
- Always-on правила: `.windsurfrules`, `v4/04_ПРАВИЛА.md` — в git.
- Глобальные: `user-AGENTS.md` → `%APPDATA%\devin\AGENTS.md` (шаг 2).
- История сессий НЕ синхронизируется — и не нужна.

## Шаг 6. ВЕРИФИКАЦИЯ + ОБНОВЛЕНИЕ ЭТАЛОНА

```bat
npm run brain:devin-inv
```

- Расхождения только в путях/датах/версии ПО → ОК.
- Расхождения в списках MCP/plugins/skills/tools → устранить, перегенерировать.
- На машине-ИСТОЧНИКЕ после любых изменений Devin-конфигов:
  `npm run brain:devin-inv` + commit + push — эталон всегда свежий.

Отчёт пользователю простым языком: что синхронизировано, где потребовался
логин, что осталось отличаться.

## Ограничения

- OAuth-токены локальны → `devin mcp login` на каждой машине (неизбежно).
- Имена путей правятся автоматически (шаг 2), но экзотику (`%APPDATA%`
  перенаправлен и т.п.) — репортить.
- Disabled MCP-серверы: конфиг есть, программа не нужна.
