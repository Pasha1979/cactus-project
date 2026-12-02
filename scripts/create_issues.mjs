// Одноразовый скрипт: создаёт GitHub Issues из brain-вопросов через REST API.
// Токен берётся из Devin MCP OAuth cache. Запуск: node scripts/create_issues.mjs
import { readFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join } from 'node:path';

const oauthPath = join(
  homedir(),
  'AppData/Roaming/devin/mcp/oauth/ca3113e980e7aa1c.json',
);
const token = JSON.parse(readFileSync(oauthPath, 'utf8')).access_token;

const issues = [
  {
    title: 'Q-1: Печать QR на Windows — printing/pdfium не собирается',
    body: `## Вопрос
Печать QR на Windows: пакет \`printing\` закомментирован — pdfium требует VS2022 build tools v143. Ставить VS2022, искать альтернативу или оставить печать только на Android?

## Контекст
- \`Windows/pubspec.yaml\`: printing отключён; Android печать работает
- Решения D-17, D-26: pdfium не собирается даже с VS2022 → printing закомментирован, заменён сохранением PDF-файла
- Блокирует задачу T-31 (печать Windows)

## Варианты
1. Установить build tools / починить pdfium
2. Другой пакет печати
3. Дропнуть печать для Windows (оставить только сохранение PDF)

Источник: \`_ai_workspace/_extracted/questions.md\` Q-1`,
  },
  {
    title: 'Q-2: Фото-сравнение (задача 1.2) — статус неясен',
    body: `## Вопрос
Фото-сравнение (задача 1.2 из ROADMAP): реализовано ли? \`PhotoMetadata\`/comparison не найдены в коде — уточнить реальный статус.

## Контекст
- План помечал 1.2 отдельной задачей
- В коде реализация не обнаружена
- Блокирует T-2 (фото-сравнение с EXIF)

Нужно: проверить код, подтвердить «не реализовано» и перевести в план, либо найти реализацию.

Источник: \`_ai_workspace/_extracted/questions.md\` Q-2`,
  },
  {
    title: 'Q-3: Приоритетные уведомления (задача 1.4) — не реализовано?',
    body: `## Вопрос
Приоритетные уведомления (задача 1.4 из ROADMAP): \`NotificationEvent\`/\`NotificationQueue\` не найдены в коде — не реализовано?

## Контекст
- Есть \`notifications_settings_screen\`, но нет модели приоритетов/очереди
- Блокирует T-4 (приоритетные уведомления)

Нужно: подтвердить статус и спланировать реализацию очереди/приоритетов.

Источник: \`_ai_workspace/_extracted/questions.md\` Q-3`,
  },
  {
    title: 'Q-4: Hive финально или переход на 5 сущностей (T-19)',
    body: `## Вопрос
Hive как финальная БД или переходный этап?

## Контекст
- План 3.1 предполагал исследование SQLite/Realm; реализован Hive и работает
- VISION требует реляционную модель 5 сущностей (SpeciesTemplate/PlantInstance/CareLog/EnvironmentSnapshot/CalibrationHistory) — см. D-20…D-22
- Решение D-2: Hive выбран как NoSQL

## Варианты
1. Остаться на Hive (документы, box.get O(1))
2. Мигрировать на реляционную БД под 5 сущностей

**Критично**: блокирует T-19 (модель данных). Решить до начала T-19.

Источник: \`_ai_workspace/_extracted/questions.md\` Q-4`,
  },
  {
    title: 'Q-5: firebase_options.dart в Windows — что с ним делать',
    body: `## Вопрос
Firebase: в Windows-проекте есть \`firebase_options.dart\` — что используется/планировалось? Оставить, убрать, задействовать?

## Контекст
- Файл только в Windows-проекте
- По D-27 Firebase удалён по R-027 (фаза 3.4/4.1) — локальные флаги и логирование
- Неясно, зачем файл остался

Нужно: проверить, жив ли файл, удалить или задействовать.

Источник: \`_ai_workspace/_extracted/questions.md\` Q-5`,
  },
  {
    title: 'T-33: Убрать MaterialUiCompatibilityBridge после миграции зависимостей',
    body: `## Задача
Убрать \`MaterialUiCompatibilityBridge\` из \`lib/main.dart\`, когда зависимости мигрируют на \`package:material_ui\`.

## Контекст
- Коммит 6d64bcf: проект мигрирован на официальный пакет material_ui (\`flutter/material.dart\` deprecated)
- Мост нужен для legacy-виджетов сторонних пакетов: table_calendar, syncfusion_flutter_charts/treemap, flutter_map, mobile_scanner и др.
- Сам мост deprecated — может быть удалён из material_ui раньше миграции зависимостей

## Как проверить готовность
- \`grep -rl "flutter/material.dart"\` в pub-кэше по зависимостям
- Changelog'и пакетов на pub.dev

## Действие
Удалить \`builder:\` с мостом и два \`// ignore: deprecated_member_use\` в \`lib/main.dart\` (~строка 225).

Brain: T-33`,
  },
];

for (const issue of issues) {
  const res = await fetch(
    'https://api.github.com/repos/Pasha1979/cactus-project/issues',
    {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${token}`,
        Accept: 'application/vnd.github+json',
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(issue),
    },
  );
  const data = await res.json();
  if (res.ok) {
    console.log(`OK #${data.number}: ${data.html_url}`);
  } else {
    console.log(`FAIL ${issue.title}: ${res.status} ${data.message}`);
  }
}
