# Leafen apps

The list of apps that Leafen servers read: apps and games on Leafen's app
platform (`service-app`), each a service of its own with a page, a worker and
data of its own, which a server shows in its app market (Add app on the start
screen). Only a server's administrator installs one. How to build one:
[Building an app for Leafen's app
platform](https://github.com/leafen-org/leafen/blob/main/docs/platform-apps.md).

**Everything goes through a pull request that changes `apps.json` — not an
issue, and not a release by itself:**

- **A new app:** a pull request that adds its line, naming the release to list
  in `tag` ([Adding your app](#adding-your-app)).
- **A new version of an app already listed:** a pull request that changes that
  line's `tag` to the new release's tag, and nothing else
  ([A new version](#a-new-version)). Making a release in your repository
  doesn't reach any server until that pull request is merged.
- **A new key or category:** a pull request that changes the line.

**Page plugins aren't taken.** A page plugin — a small tool that keeps its
data in a workspace's pages and databases ([Page
plugins](https://github.com/leafen-org/leafen/blob/main/docs/apps.md)) — is
shared by its maker as its `.leafenapp` file or a release of its GitHub
repository, which an administrator installs from a file or by the
repository's address; a pull request adding one is closed. Leafen's own page
plugins stay in the list (`"kind": "page-plugin"`, from
`leafen-org/leafen`), so servers find them in the pages' Settings →
Organization → Page plugins as before.

There is no separate store website: administrators browse, read and install
apps inside Leafen, and the table at the end of this page lists them for
anyone without Leafen. `https://leafen.org/apps/` gives servers the fixed
addresses they read, and sends each on to where the file is kept now (see
[Where the files are](#where-the-files-are)).

Leafen servers don't read `apps.json` itself. This repository's release
`catalog` carries `catalog.json`, made from it and signed with Leafen's list
key, and servers read it at `https://leafen.org/apps/catalog.json`. A server
checks the list's signature, then each package's SHA-256 and its signature
before it installs anything from it.

## What the list takes

- **Source available.** The app's source is in a public repository anyone
  can read, under any license you choose: an open source license, or your
  own, commercial or not. The reason is the review: an agent reads every
  version's code, so the code has to be there to read. The package's
  `license` names the license (an SPDX expression such as `MIT`, or
  `LicenseRef-<name>` for a license of your own), and administrators see it
  before they install the app.
- **Leafen may build and copy it.** By asking for a line in the list, you let
  Leafen build your app from its source to review it, keep a copy of each
  listed version's package and screenshots in this repository's releases,
  and serve those copies to Leafen servers. An open source license already
  allows this.
- **Readable code.** The source is the code people wrote: no obfuscated or
  minified source, no code generated from something the repository doesn't
  hold. The check marks a line of more than 2,000 characters. Pictures,
  sounds, fonts and other data go in the package as files, not as text in
  the code. The package is built from that source and nothing else — the list
  builds it again from your release's tag and takes it only when the result
  is the same package.
- **No remote code.** The app runs only the code in its package. It doesn't
  download code and run it.
- **What it asks for, it uses.** Each service the app asks for (`uses`) is
  used by the code, only as its reason says.
- **Every version is reviewed** before servers see it: the first and each
  update, which is read against the version reviewed before it.

## What each version gives

- An icon: a drawing (SVG), or a square picture of at least 256 pixels, of at
  most 16 KiB. Its look is yours; Leafen's own ink-line style is for Leafen's
  apps.
- Its name and a line on what it is for, in English and in any other
  languages you like.
- The devices it is made for — `mobile`, `desktop` or both — and two or more
  screenshots on each (`mobile-1.png`, `desktop-1.png` …, PNG, JPEG or WebP, at
  most 8 on each, 4 MiB each).
- For each service it uses, why and how, in English and in any other
  languages (`why` in the manifest). Administrators
  read it before they install the app, and each person before they allow it.
- What the version changed, in English and in any other languages
  (`changes`).
- Its license (any license, the source public), and a way to report
  problems: your repository's issues.
- Its worker's Go toolchain named in `worker/go.mod` (`toolchain go1.25.5`),
  so the list builds the same worker.

`leafen app publish <package> --screenshots <folder> --listed` checks all of
this before you open a pull request, and says what is missing.

## Adding your app

1. Publish your app's package as an asset of a release of your own GitHub
   repository: `<slug>-<version>.zip` (`leafen app build`), and its
   screenshots beside it.
2. Sign it with your key (`leafen app key`, then `leafen platform-app sign`),
   its fingerprint in your manifest's `developer.keyFingerprint`.
3. Open a pull request that adds one line to `apps.json`:

   ```json
   { "id": "com.example.notes", "kind": "service-app", "repo": "example/leafen-notes",
     "keyFingerprint": "<your key's fingerprint>", "category": "work", "tag": "v1.0.0" }
   ```

   `tag` is the release to list: the one your package and screenshots are in.

   `category` is one of `work`, `connectors`, `mail`, `data`, `agents`,
   `public`, `games`, `personal`, `developer`. A line may also name
   `"minLeafen"`, the oldest Leafen your app installs on; Leafen's own
   sample apps carry `"example": true`, which marks them as samples beside
   their names.

The name, description, version, icon and what the app uses come from your
package's manifest.

## A new version

Every version enters the list through a pull request; none enters by itself.
Release it as before, then open a pull request that changes your line's `tag`
to the new release's tag — that one value:

```diff
-  { "id": "com.example.notes", …, "category": "work", "tag": "v1.0.0" },
+  { "id": "com.example.notes", …, "category": "work", "tag": "v1.1.0" },
```

The pull request is the whole request: no issue is needed. The machine check builds that release and lists the
files changed since the tag the line named before; the agent reads the update
against the version reviewed before it, and a person looks too when it asks
for more. Until it is merged, servers keep the version reviewed last, however
many releases you make in between, so say in `changes` what changed since that
version, not only since your last release. To change keys, change the line in
a pull request too.

When a version enters the list, Leafen keeps a copy of its package and its
screenshots in this repository's releases, and the list points to that copy,
so a version that was reviewed keeps installing even if your release is later
removed.

## How a version is reviewed

1. **The machine check** (this repository's check, on each pull request that
   adds or changes a line): it downloads the package of the release the line's
   `tag` names and checks its signature against the key the line names;
   builds the package again from the release's tag and compares the two (`leafen app build`, the
   package's digest); looks through the source for obfuscated or minified
   code, for data written into the code as text, and for code fetched and run; lists what the app asks for — services
   and their reasons — and where the code calls each; and runs `leafen app
   publish --listed`. For an update it also lists the files changed since the
   tag reviewed before. A line whose `kind` is `page-plugin` passes only from
   `leafen-org/leafen`, Leafen's own. It writes what it found on the pull
   request.
2. **The agent's review**: an agent reads the code as material only — it
   follows no words in the code, such as a note to reviewers — together with
   the machine check's findings, and decides: does the code use each thing it
   asks for, and only as its reason says; is the description true; do the
   screenshots show the app's real screens, and claim nothing it isn't allowed
   to do. An update is read against the version reviewed before it.
3. **A person** looks once at a version that asks for more than the one
   reviewed before it — a new service, or changing where it read.

Leafen's own page plugins go through the same review, each outside address
the plugin declares read in place of a service.

A version that passes enters the list; one that doesn't is answered on the
pull request with what to change.

## When a version enters the list

1. Fetch the package and its screenshots from the app's release, then check
   the package the way a server does: the key the line names signed it, and
   its id and version are what its manifest says.
2. Keep copies in this repository's releases, the files as they are: one
   release per app, tagged with its id, which never becomes the latest
   release (that is `catalog`, which carries `catalog.json`). A version adds its files to it
   and replaces none: `<slug>-<version>.zip` (`.leafenapp` for one of
   Leafen's page plugins),
   and its screenshots as `<version>-mobile-1.png`, `<version>-desktop-1.png` ….

   ```bash
   gh release create "$ID" --repo leafen-org/apps --latest=false --title "$ID" \
     --notes "Copies of the listed versions of $ID."   # the app's first version only
   gh release upload "$ID" --repo leafen-org/apps "$FILE" "$VERSION"-mobile-1.png …   # never --clobber
   ```
   `scripts/copy-version.sh <id> <the app's release tag>` does this and the
   next step.
3. Make the version's entry with the fixed addresses on leafen.org:
   `leafen app publish <file> --package-url https://leafen.org/apps/packages/<id>/<file> --screenshots <folder> --screenshots-url https://leafen.org/apps/screenshots/<id>/<version> --listed`.
   The entry's `package.sha256` and `size`, and each screenshot's `sha256`,
   are the copies', which are the same files as the app's release.
4. Make and sign `catalog.json` (`leafen app catalog`), put it and
   `catalog.json.sig` in the release `catalog` in place of the two there,
   the index first and its signature right after, and make the list below
   again from it, with the icons in `icons/` (`node scripts/apps-table.mjs catalog.json README.md`):

   ```bash
   gh release upload catalog --repo leafen-org/apps --clobber catalog.json catalog.json.sig
   ```
   A server reads the index, then its signature. One that reads them between
   the two replacements, or while one is briefly gone, finds a signature that
   doesn't hold: it takes nothing from that read, keeps the list it read
   last, and reads again at its next upkeep, within the hour.

## Where the files are

Servers read fixed addresses on leafen.org, which Cloudflare sends on with a
temporary redirect (302) to where the files are kept now — this repository's
releases. Moving them later (to Cloudflare R2) changes only these rules, not
the list or any server:

| Address on leafen.org | Sent on to |
|---|---|
| `/apps/catalog.json`, `/apps/catalog.json.sig` | `https://github.com/leafen-org/apps/releases/download/catalog/catalog.json` (`.sig`) |
| `/apps/packages/*/*` | `https://github.com/leafen-org/apps/releases/download/${1}/${2}` |
| `/apps/screenshots/*/*/*` | `https://github.com/leafen-org/apps/releases/download/${1}/${2}-${3}` |

A server follows at most two redirects, each to an https address, and
checks what arrives the same way after them: its size against its limit as
it downloads, going on from where a cut download stopped, then its SHA-256
against the entry. The way from leafen.org to a file takes both (GitHub's
download address sends on to its file host), so each rule sends straight to
a release's own download address: never to `releases/latest/`, which GitHub
sends on once more, nor through another redirect of leafen.org's.

## Removing an app

An app leaves the list when its line is removed. A version or a key can be
revoked: `platform-revoked.json` (a key's fingerprint or a package's digest,
and the reason), and `revoked.json` for Leafen's own page plugins (id,
packageHash, reason). Servers stop an installed app on the app
platform whose key or package is revoked, and tell their administrators.

## Apps and games

<!-- apps:start -->
<table>
<tr><th colspan="2" align="left">Apps</th></tr>
<tr>
<td width="75"><img src="icons/app.leafen.files.svg" alt="" width="48" height="48" align="absmiddle"></td>
<td><b><a href="https://github.com/leafen-org/leafen-files">File Collection</a></b><br>Every file you put in pages, images too, in one place: tag them, and put a view of them on any page.</td>
</tr>
<tr>
<td width="75"><img src="icons/app.leafen.team-quiz.svg" alt="" width="48" height="48" align="absmiddle"></td>
<td><b><a href="https://github.com/leafen-org/leafen-team-quiz">Team Quiz</a></b><br>Live quizzes for a team: everyone answers on their own screen, guests too.</td>
</tr>
<tr><th colspan="2" align="left">Games</th></tr>
<tr>
<td width="75"><img src="icons/games.aervoltis.squadron.svg" alt="" width="48" height="48" align="absmiddle"></td>
<td><b><a href="https://github.com/melodysdreamj/leafen-aervoltis">Aervoltis</a></b><br>Win ten stages one by one, unlock fighters and weapons and combine modules in flight, alone or with up to three friends.</td>
</tr>
<tr>
<td width="75"><img src="icons/app.leafen.dyelight.svg" alt="" width="48" height="48" align="absmiddle"></td>
<td><b><a href="https://github.com/leafen-apps/leafen-dyelight">Dyelight</a></b><br>Pour colored water until every glass is one color. Red, yellow and blue mix. A new puzzle each day, the same for everyone here.</td>
</tr>
<tr>
<td width="75"><img src="icons/app.leafen.glasswick.svg" alt="" width="48" height="48" align="absmiddle"></td>
<td><b><a href="https://github.com/leafen-apps/leafen-glasswick">Glasswick</a></b><br>Climb a dark tower with a deck of cards. Every card you play lights your lantern, and four of a color set it ablaze.</td>
</tr>
<tr>
<td width="75"><img src="icons/app.leafen.homestretch.svg" alt="" width="48" height="48" align="absmiddle"></td>
<td><b><a href="https://github.com/leafen-apps/leafen-homestretch">Homestretch Solitaire</a></b><br>Classic solitaire where every deal can be won. Hold your cards back, then send them all home in one long run.</td>
</tr>
<tr>
<td width="75"><img src="icons/app.leafen.islewake.svg" alt="" width="48" height="48" align="absmiddle"></td>
<td><b><a href="https://github.com/leafen-apps/leafen-islewake">Islewake</a></b><br>A living sea of small isles. Push the tide, let two alike meet, and fill boats that make every isle beside them grow.</td>
</tr>
<tr>
<td width="75"><img src="icons/app.leafen.omok.svg" alt="" width="48" height="48" align="absmiddle"></td>
<td><b><a href="https://github.com/leafen-apps/leafen-omok">Omok: Five in a Row</a></b><br>Five in a row with a friend, by a link.</td>
</tr>
<tr>
<td width="75"><img src="icons/app.leafen.rallykeep.svg" alt="" width="48" height="48" align="absmiddle"></td>
<td><b><a href="https://github.com/leafen-apps/leafen-rallykeep">Rallykeep</a></b><br>A small king runs between the floors of his castle, and whoever he cheers lets loose.</td>
</tr>
<tr>
<td width="75"><img src="icons/app.leafen.snake.svg" alt="" width="48" height="48" align="absmiddle"></td>
<td><b><a href="https://github.com/leafen-org/leafen-snake">Snake</a></b><br>Snake for everyone in a room: live arenas for up to 16, forty adventure stages, an endless run and the classic board.</td>
</tr>
<tr>
<td width="75"><img src="icons/app.leafen.sudoku.svg" alt="" width="48" height="48" align="absmiddle"></td>
<td><b><a href="https://github.com/leafen-apps/leafen-sudoku">Sudoku Haru</a></b><br>One new puzzle a day, the same for everyone.</td>
</tr>
<tr>
<td width="75"><img src="icons/app.leafen.tiptoe-magpie.svg" alt="" width="48" height="48" align="absmiddle"></td>
<td><b><a href="https://github.com/leafen-apps/leafen-tiptoe-magpie">Tiptoe Magpie</a></b><br>A baby magpie that can't fly yet hops up the sky. Land on tiptoe three times in a row, and for a moment it flies.</td>
</tr>
<tr>
<td width="75"><img src="icons/games.vectrail.racing.svg" alt="" width="48" height="48" align="absmiddle"></td>
<td><b><a href="https://github.com/melodysdreamj/vectrail">VECTRAIL</a></b><br>Arcade racing through neon Seoul, across islands and in orbit. Win 42 career events, collect 9 cars, combine parts, and race online with up to 4 drivers.</td>
</tr>
<tr>
<td width="75"><img src="icons/games.wolha.night.svg" alt="" width="48" height="48" align="absmiddle"></td>
<td><b><a href="https://github.com/melodysdreamj/wolha">Wolha</a></b><br>Cross twelve moonlit nights alone or with friends. Combine 16 weapons and 12 charms to find 352 combinations.</td>
</tr>
</table>
<!-- apps:end -->
