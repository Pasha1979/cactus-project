#!/usr/bin/env node
// gen-devin-inventory: DEVIN_INVENTORY.md — автоген-снапшот всего, что настроено в Devin
// на этом компьютере (MCP, плагины, skills, permissions, хуки, внешние программы).
// Используется парой с DEVIN_SYNC.md: на другом ПК Devin сравнивает фактическое
// состояние с этим файлом и приводит его к эталону.
// Побочно обновляет канонические копии НЕсекретных конфигов в _ai_workspace/devin-config/.
import {execSync} from 'child_process';
import {readFileSync,writeFileSync,existsSync,copyFileSync,mkdirSync,readdirSync,statSync} from 'fs';
import {join} from 'path';
import {homedir} from 'os';

const sh=c=>{try{return execSync(c,{encoding:'utf8',shell:'cmd.exe'}).trim()}catch{return''}};
const shx=c=>{try{return execSync(c,{encoding:'utf8'}).trim()}catch{return''}};
const readJSON=p=>{try{const t=readFileSync(p,'utf8');try{return JSON.parse(t)}catch{return JSON.parse(t.replace(/\/\*[\s\S]*?\*\//g,'').replace(/(^|[^:"'`])\/\/.*$/gm,'$1'))}}catch{return null}};
const DEVIN_DIR=process.env.APPDATA?join(process.env.APPDATA,'devin'):join(homedir(),'.config','devin');
const CACHE=join(DEVIN_DIR,'cli','plugins_cache');
const OUT='_ai_workspace/v4/DEVIN_INVENTORY.md';
const CANON='_ai_workspace/devin-config';
mkdirSync(CANON,{recursive:true});

// ---------- сбор ----------
const userCfg=readJSON(join(DEVIN_DIR,'config.json'))||{};
const userMcp=readJSON(join(DEVIN_DIR,'mcp_config.json'))||{};
const projMcp=readJSON('.devin/mcp_config.json')||{};
const projMcpLocal=readJSON('.devin/mcp_config.local.json')||{};
const installed=readJSON(join(CACHE,'installed.json'))||{};
const resolved=readJSON(join(CACHE,'resolved.json'))||{};
const discovered=readJSON(join(CACHE,'discovered.json'))||{};

const mcpTable=(servers,label)=>{
  const entries=Object.entries(servers?.mcpServers||{});
  if(!entries.length)return`_${label}: нет_`;
  const rows=entries.map(([n,s])=>{
    const kind=s.url?`HTTP ${s.url}`:`stdio: ${s.command||'?'} ${(s.args||[]).join(' ')}`.trim();
    const flags=[s.disabled?'⛔ disabled':'',...(s.disabledTools||[]).map(t=>'no:'+t)].filter(Boolean).join(' ');
    return`| \`${n}\` | ${kind} | ${flags||'—'} |`;
  });
  return`### ${label}\n\n| Сервер | Транспорт/команда | Статус |\n|---|---|---|\n${rows.join('\n')}`;
};

// skills: все SKILL.md в кэше плагинов + проектные
const skills=[];
const walk=(d,depth)=>{if(depth>6||!existsSync(d))return;
  for(const f of readdirSync(d)){const p=join(d,f);
    try{const st=statSync(p);
      if(st.isDirectory())walk(p,depth+1);
      else if(f==='SKILL.md')skills.push(p.replace(/\\/g,'/').split('plugins_cache/')[1]||p);
    }catch{}}};
walk(CACHE,0);
if(existsSync('.devin/skills'))walk('.devin/skills',0);

// плагины
const pluginRows=[...new Map((installed.requirements||[]).map(r=>{
  const spec=r.spec||{};const src=spec.source==='account-upload'?`account-upload:${spec.bundleId}`:(spec.repo||spec.url||JSON.stringify(spec));
  return[src,`| ${src} | ${r.origin?.scope||'?'} | ${r.required?'required':'optional'} |`];
})).values()];
const resMap={};(resolved.resolutions||[]).forEach(r=>{resMap[JSON.stringify(r.spec)]=r.resolved?.kind||''});

// внешние программы
const tools=['git','node','npm','npx','flutter','dart','uv','uvx','python','devin-desktop'];
const toolRows=tools.map(t=>{
  const p=shx(`where ${t}.exe 2>nul || where ${t} 2>nul`);
  const v=shx(`${t} --version 2>nul`)||shx(`${t}.exe --version 2>nul`);
  return`| \`${t}\` | ${p?'✅':'❌'} | ${v.split('\n')[0]||'—'} |`;
});
const mf=existsSync('_local_untracked/mcp_flutter/.git')?shx('git -C _local_untracked/mcp_flutter remote get-url origin'):'';
const mfHead=existsSync('_local_untracked/mcp_flutter')?shx('git -C _local_untracked/mcp_flutter log --oneline -1'):'';

// хуки и правила
const hooks=existsSync('scripts/hooks')?readdirSync('scripts/hooks').join(', '):'—';
const rules=['.windsurfrules','AGENTS.md','_ai_workspace/v4/04_ПРАВИЛА.md'].filter(existsSync);
const gitRemote=shx('git remote get-url origin'),gitBranch=shx('git rev-parse --abbrev-ref HEAD'),gitLast=shx('git log --oneline -1'),gitDirty=shx('git status --porcelain').split('\n').filter(Boolean).length;
const date=new Date().toISOString().slice(0,10);

// ---------- канонические копии (без local/секретов) ----------
for(const [src,name] of [
  [join(DEVIN_DIR,'config.json'),'user-config.json'],
  [join(DEVIN_DIR,'mcp_config.json'),'user-mcp_config.json'],
  ['.devin/mcp_config.json','project-mcp_config.json'],
]) if(existsSync(src)) copyFileSync(src,join(CANON,name));
writeFileSync(join(CANON,'README.md'),`# Канонические копии конфигов Devin (автоген ${date})

Обновляются командой \`npm run brain:devin-inv\`. НЕ редактировать вручную —
источник истины: %APPDATA%\\devin\\ и .devin/ проекта.
Секреты сюда НЕ копируются (.devin/mcp_config.local.json, OAuth-токены).
Исключение: user-AGENTS.md — рукописный канонический файл (не автоген).
`);

// ---------- markdown ----------
const md=`# DEVIN INVENTORY (автоген) · ${date} · \`${gitBranch}\` · ${gitLast.slice(0,50)}

> Эталон для синхронизации. Обновление: \`npm run brain:devin-inv\`.
> Runbook: \`_ai_workspace/v4/DEVIN_SYNC.md\`.

## Машина-источник
- Пользователь: \`${process.env.USERNAME||homedir().split(/[\\\\/]/).pop()}\` · ОС: Windows
- Devin config dir: \`${DEVIN_DIR}\`

## Проект (git)
- remote: ${gitRemote||'—'} · ветка: \`${gitBranch}\` · последнего коммита: ${gitLast||'—'}
- Незакоммиченных изменений на момент генерации: ${gitDirty}

## Плагины (${pluginRows.length||'0'})
${pluginRows.length?`| Плагин | Origin | Тип |\n|---|---|---|\n${pluginRows.join('\n')}`:'_нет_'}

## MCP-серверы
${mcpTable(userMcp,'Пользовательские (%APPDATA%\\devin\\mcp_config.json)')}

${mcpTable(projMcp,'.devin/mcp_config.json (проект, в git)')}
${Object.keys(projMcpLocal.mcpServers||{}).length?mcpTable(projMcpLocal,'.devin/mcp_config.local.json (локальные, НЕ в git)'):'_Проектные local MCP: нет_'}

## Skills (${skills.length})
${skills.length?skills.map(s=>'\n- `'+s+'`').join(''):'_только встроенные (devin-cli, builtin)_'}

## Permissions (user config.json)
${(userCfg.permissions?.allow||[]).length} правил allow · deny: ${(userCfg.permissions?.deny||[]).length} · ask: ${(userCfg.permissions?.ask||[]).length}
Каноническая копия: \`_ai_workspace/devin-config/user-config.json\`

## Hooks / правила
- Git hooks: \`scripts/hooks/\` (${hooks}) — ставятся \`npm install\` (prepare)
- Always-on правила: ${rules.map(r=>'`'+r+'`').join(', ')}
- Глобальные правила Windsurf: \`~/.codeium/windsurf/memories/global_rules.md\` (сейчас пуст)
- Глобальные правила Devin: \`_ai_workspace/devin-config/user-AGENTS.md\` → \`%APPDATA%\\devin\\AGENTS.md\` (триггер команды синхронизации на уровне пользователя)

## Внешние программы (нужны для MCP/проекта)
| Программа | Установлена | Версия |
|---|---|---|
${toolRows.join('\n')}

## Локальные git-зависимости (НЕ в git, воспроизводятся)
- \`_local_untracked/mcp_flutter\` → ${mf||'—'} · HEAD: ${mfHead||'—'}
  - Восстановление: \`git clone https://github.com/Arenukvern/mcp_flutter _local_untracked/mcp_flutter\` + \`dart pub get\` в \`mcp_server_dart/\`

## Что требует ручной авторизации на новом ПК
- OAuth MCP: \`devin mcp login github\` (и др. HTTP-серверы)
- Плагины account-upload: подтягиваются после входа в аккаунт Devin
`;
writeFileSync(OUT,md);
console.log(`✅ DEVIN_INVENTORY: ${skills.length} skills, ${(userMcp.mcpServers?Object.keys(userMcp.mcpServers).length:0)} user MCP, ${(projMcp.mcpServers?Object.keys(projMcp.mcpServers).length:0)} project MCP, ${pluginRows.length} plugins`);
console.log(`📁 Канонические конфиги → ${CANON}/ · Отчёт → ${OUT}`);
