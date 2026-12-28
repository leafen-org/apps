// Whether a license is open source: one the Open Source Initiative approves, by
// SPDX's own list of licenses. The list takes no others (CONTRIBUTING.md).
// node scripts/open-source.mjs "<SPDX expression>"   → {"license", "openSource"}
// "A OR B" needs one of the two, "A AND B" both; a license of its maker's own
// (LicenseRef-…) and a name SPDX doesn't have are not open source.
const license = (process.argv[2] ?? '').trim()
const answer = await fetch('https://spdx.org/licenses/licenses.json')
if (!answer.ok) throw new Error(`spdx.org answered ${answer.status}`)
const approved = new Set((await answer.json()).licenses.filter((each) => each.isOsiApproved).map((each) => each.licenseId.toLowerCase()))

const words = license.match(/\(|\)|[^\s()]+/g) ?? []
let at = 0
const next = (word) => words[at]?.toUpperCase() === word && Boolean(++at)
function either() {
  let open = both()
  while (next('OR')) open = both() || open
  return open
}
function both() {
  let open = one()
  while (next('AND')) open = one() && open
  return open
}
function one() {
  if (next('(')) {
    const open = either()
    return next(')') && open
  }
  const name = words[at++] ?? ''
  if (next('WITH')) at++ // an exception allows more, not less
  return approved.has(name.toLowerCase()) || approved.has(name.replace(/\+$/, '').toLowerCase())
}
const open = either()
console.log(JSON.stringify({ license, openSource: open && at === words.length }))
