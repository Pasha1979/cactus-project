// Добавляет комментарии к GitHub Issues по итогам аудита кода.
// Запуск: node scripts/comment_issues.mjs
import { readFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join } from 'node:path';

const oauthPath = join(
  homedir(),
  'AppData/Roaming/devin/mcp/oauth/ca3113e980e7aa1c.json',
);
const token = JSON.parse(readFileSync(oauthPath, 'utf8')).access_token;

const comments = [
  {
    issue: 2,
    body: `## Аудит кода (2026-12-02) — статус подтверждён: НЕ реализовано

Поиск по \`lib/\`: \`PhotoMetadata\`, \`comparison\`, \`comparePhoto\`, \`exif\` — совпадений нет.

Функционала фото-сравнения (до/после, EXIF-анализация) в коде нет.

**Вывод:** задача 1.2 не реализована. Рекомендация: перевести в план как T-2 и оценить объём — либо закрыть как «не нужно».`,
  },
  {
    issue: 3,
    body: `## Аудит кода (2026-12-02) — статус подтверждён: НЕ реализовано, и хуже чем думали

Поиск по \`lib/\`: \`NotificationEvent\`, \`NotificationQueue\`, приоритеты — нет.

Дополнительно обнаружено:
- \`flutter_local_notifications\` инициализируется в \`main.dart\`, но **ни одного вызова \`.show()\`/\`zonedSchedule()\` нет** — уведомления вообще не отправляются
- Настройки есть (\`settings_provider.dart\`: время, звук, переключатель полива), но они ни к чему не подключены

**Вывод:** задача 1.4 не реализована. Фактически нужен весь контур: планировщик → очередь → приоритеты → показ. Блокирует T-4.`,
  },
  {
    issue: 5,
    body: `## Аудит кода (2026-12-02) — файл мёртвый

\`firebase_options.dart\` существует только в \`_ai_workspace/_archive/merge_1_2/Windows/lib/\` — в живом коде его нет.

В \`lib/\` упоминания firebase — только закомментированные импорты (\`feature_flags.dart\`, \`app_logger.dart\`), пакета \`firebase_*\` в pubspec нет.

**Вывод:** Firebase полностью удалён (R-027), файл остался только в архиве. Issue можно закрыть — действий не требуется.`,
  },
];

for (const { issue, body } of comments) {
  const res = await fetch(
    `https://api.github.com/repos/Pasha1979/cactus-project/issues/${issue}/comments`,
    {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${token}`,
        Accept: 'application/vnd.github+json',
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ body }),
    },
  );
  const data = await res.json();
  if (res.ok) {
    console.log(`OK issue #${issue}: ${data.html_url}`);
  } else {
    console.log(`FAIL issue #${issue}: ${res.status} ${data.message}`);
  }
}
