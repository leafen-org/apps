// Makes the table at the end of README.md from the signed list — the apps
// and games a server's market shows — for anyone without Leafen. Leafen's own
// page plugins, which the list keeps carrying, aren't in it: the list takes
// no others (README.md).
// node scripts/apps-table.mjs catalog.json README.md
import { readFileSync, writeFileSync } from 'node:fs'

const [catalogPath, readmePath] = process.argv.slice(2)
if (!catalogPath || !readmePath) {
  console.error('usage: node scripts/apps-table.mjs <catalog.json> <README.md>')
  process.exit(2)
}
const catalog = JSON.parse(readFileSync(catalogPath, 'utf8'))
const lines = JSON.parse(readFileSync(new URL('../apps.json', import.meta.url), 'utf8'))
const repoOf = Object.fromEntries(lines.map((line) => [line.id, line.repo]))
const cell = (text) => String(text ?? '').replace(/\|/g, '\\|').replace(/\s+/g, ' ').trim()
const devices = { mobile: 'Mobile', desktop: 'Desktop' }
const listed = (catalog.apps ?? []).filter((app) => !(catalog.retired ?? []).includes(app.id))

// An entry without a kind is a page plugin, as servers read it.
function table(kind, heading) {
  const rows = listed
    .filter((app) => (app.kind ?? 'page-plugin') === kind)
    .sort((a, b) => cell(a.name?.en).localeCompare(cell(b.name?.en)))
    .map((app) => {
      const repo = app.repo ?? repoOf[app.id]
      const name = repo ? `[${cell(app.name?.en ?? app.id)}](https://github.com/${repo})` : cell(app.name?.en ?? app.id)
      const made = (app.devices ?? []).map((each) => devices[each] ?? each).join(', ')
      return `| ${name} | ${cell(app.summary?.en)} | ${made} | ${cell(app.category)} | ${cell(app.version)} |`
    })
  const text = rows.length
    ? [`| ${heading} | What it is for | Made for | Category | Version |`, '|---|---|---|---|---|', ...rows].join('\n')
    : 'None yet.'
  return { text, count: rows.length }
}

let readme = readFileSync(readmePath, 'utf8')
function place(marker, text) {
  const start = `<!-- ${marker}:start -->`
  const end = `<!-- ${marker}:end -->`
  const from = readme.indexOf(start)
  const to = readme.indexOf(end)
  if (from < 0 || to < from) {
    console.error(`${readmePath} has no ${start} … ${end}`)
    process.exit(1)
  }
  readme = `${readme.slice(0, from + start.length)}\n${text}\n${readme.slice(to)}`
}
const apps = table('service-app', 'App')
place('apps', apps.text)
writeFileSync(readmePath, readme)
console.log(`${apps.count} apps and games in the table`)
