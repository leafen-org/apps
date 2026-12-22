// Whether an app's source is the code people wrote: the lines too long for it, and data written into the code as
// text. Prints { "minified": ["<file>:<line>"], "embeddedData": ["<file>: <how much>"] }.
// usage: node scripts/readable-code.mjs <source folder>
import { readFileSync, readdirSync } from 'node:fs'
import { join, relative } from 'node:path'

// In characters, not bytes: a line of Korean or Japanese is as long as it reads.
const LONGEST_LINE = 2000
// Base64 in lines short enough to pass: a line counts when, its quotes and commas aside, it is 60 or more characters of it.
const EMBEDDED_LEAST = 50_000
const source = process.argv[2]
const minified = [], embeddedData = []

function* files(folder) {
  for (const entry of readdirSync(folder, { withFileTypes: true })) {
    if (entry.name === 'node_modules' || entry.name === '.git') continue
    const path = join(folder, entry.name)
    if (entry.isDirectory()) yield* files(path)
    else if (entry.isFile() && /\.(js|ts|go|html)$/.test(entry.name)) yield path
  }
}

for (const path of files(source)) {
  const name = relative(source, path), lines = readFileSync(path, 'utf8').split('\n')
  const long = lines.findIndex((line) => line.length > LONGEST_LINE && [...line].length > LONGEST_LINE)
  if (long >= 0) minified.push(`${name}:${long + 1}`)
  let characters = 0, count = 0
  for (const line of lines) {
    const text = line.replace(/^[^A-Za-z0-9+/]+|[^A-Za-z0-9+/=]+$/g, '')
    if (text.length >= 60 && /^[A-Za-z0-9+/]+=*$/.test(text)) { characters += text.length; count++ }
  }
  if (characters > EMBEDDED_LEAST) embeddedData.push(`${name}: ${(characters / 1e6).toFixed(1)} MB of base64 in ${count} ${count === 1 ? 'line' : 'lines'}`)
}
console.log(JSON.stringify({ minified: minified.slice(0, 20), embeddedData: embeddedData.slice(0, 20) }))
