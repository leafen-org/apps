// Makes the list at the end of README.md from the signed list — the apps
// and games a server's market shows — for anyone without Leafen, and each
// one's icon in icons/, from the entry's own. Leafen's own page plugins,
// which the list keeps carrying, aren't in it: the list takes no others
// (README.md).
// node scripts/apps-table.mjs catalog.json README.md
import { mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs'
import { dirname, join } from 'node:path'

const [catalogPath, readmePath] = process.argv.slice(2)
if (!catalogPath || !readmePath) {
  console.error('usage: node scripts/apps-table.mjs <catalog.json> <README.md>')
  process.exit(2)
}
const catalog = JSON.parse(readFileSync(catalogPath, 'utf8'))
const lines = JSON.parse(readFileSync(new URL('../apps.json', import.meta.url), 'utf8'))
const repoOf = Object.fromEntries(lines.map((line) => [line.id, line.repo]))
const text = (value) =>
  String(value ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/\s+/g, ' ')
    .trim()
const nameOf = (app) => app.name?.en ?? app.id

// An entry without a kind is a page plugin, as servers read it.
const listed = (catalog.apps ?? [])
  .filter((app) => app.kind === 'service-app' && !(catalog.retired ?? []).includes(app.id))
  .sort((a, b) => nameOf(a).localeCompare(nameOf(b)))

// An icon as the README shows it: the app's own picture, its corners rounded
// as a server's start screen rounds them. The picture is inside the file, as
// GitHub lets an SVG load nothing from elsewhere.
function icon(app) {
  if (!/^[a-z0-9][a-z0-9.-]*$/.test(app.id)) throw new Error(`${app.id} can't name a file`)
  if (!/^data:image\/(png|webp|svg\+xml);base64,[A-Za-z0-9+/=]+$/.test(app.icon ?? '')) throw new Error(`${app.id} has no icon`)
  return `<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 96 96"><clipPath id="corners"><rect width="96" height="96" rx="22"/></clipPath><image clip-path="url(#corners)" width="96" height="96" href="${app.icon}"/></svg>\n`
}

// GitHub counts a cell's padding inside its width: a 48 px icon needs 75.
function row(app) {
  const repo = app.repo ?? repoOf[app.id]
  const name = repo ? `<a href="https://github.com/${text(repo)}">${text(nameOf(app))}</a>` : text(nameOf(app))
  return `<tr>
<td width="75"><img src="icons/${app.id}.svg" alt="" width="48" height="48" align="absmiddle"></td>
<td><b>${name}</b><br>${text(app.summary?.en)}</td>
</tr>`
}
function group(heading, apps) {
  return apps.length ? [`<tr><th colspan="2" align="left">${heading}</th></tr>`, ...apps.map(row)] : []
}
const isGame = (app) => app.category === 'games'
const table = listed.length
  ? ['<table>', ...group('Apps', listed.filter((app) => !isGame(app))), ...group('Games', listed.filter(isGame)), '</table>'].join('\n')
  : 'None yet.'

const readme = readFileSync(readmePath, 'utf8')
const start = '<!-- apps:start -->'
const end = '<!-- apps:end -->'
const from = readme.indexOf(start)
const to = readme.indexOf(end)
if (from < 0 || to < from) {
  console.error(`${readmePath} has no ${start} … ${end}`)
  process.exit(1)
}
const pictures = new Map(listed.map((app) => [`${app.id}.svg`, icon(app)]))
const folder = join(dirname(readmePath), 'icons')
mkdirSync(folder, { recursive: true })
for (const file of readdirSync(folder)) if (file.endsWith('.svg') && !pictures.has(file)) rmSync(join(folder, file))
for (const [file, picture] of pictures) writeFileSync(join(folder, file), picture)
writeFileSync(readmePath, `${readme.slice(0, from + start.length)}\n${table}\n${readme.slice(to)}`)
console.log(`${listed.length} apps and games in the list, each with its icon`)
