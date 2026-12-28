<p align="center"><picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/whole-dark.webp">
  <img src="assets/whole-light.webp" alt="Leafen's apps in rows: Pages, Messenger, Drive, Office, File Collection, Team Quiz, Approvals and Daily Briefing. Under them five being made, fading out toward Leafen's own icon at the bottom: Calendar, Booking, Monitoring, Web Alerts and Signage." width="830">
</picture></p>

<h1 align="center">Leafen</h1>

<p align="center"><b>Every kind of app, in one place you run yourself.</b><br>
Open-source alternatives to Notion, Slack, Google Drive and Google Docs, and one account that opens them all.</p>

<p align="center">
  <a href="https://leafen.org"><b>Download</b></a> ·
  <a href="#get-started">Get started</a> ·
  <a href="#apps">Apps</a> ·
  <a href="GAMES.md">Games</a> ·
  <a href="#make-an-app">Make an app</a>
</p>

<p align="center"><img src="assets/clips/install.webp" alt="On the start screen Add app is pressed and File Collection is picked, a window says Leafen reviewed it, that it reads pages and that nothing goes out, Install is pressed, its icon is on the start screen, and the app opens with every file from the pages in one place" width="830"></p>

## Why Leafen?

🌱 **Start with one.**<br>
A new server has Pages alone. Turn on Messenger, Drive or Office when you want them, and leave the rest off.

🔓 **No paid plan.**<br>
Every feature is free and open source, for any number of people.

🚚 **What you have comes with you.**<br>
Pages from Notion, messages from Slack and files from Google Drive move in. What doesn't come is written down for each.

🔑 **One account.**<br>
Sign in once and every app knows you. Add people, and each gets an account of their own.

🔎 **You see what you install.**<br>
The code of every app is public. Each version is reviewed before it is listed, and before you install it you see what it asks for. [How it is reviewed](REVIEW.md)

🏠 **It stays in your hands.**<br>
It runs on your own computer, NAS or server, and what you put in it stays there.

## Get started

**Already using Leafen?** Press **Add app** on your start screen.

**On your computer:** get the app for Windows, macOS or Linux at [leafen.org](https://leafen.org).

**On a server or a NAS,** with Docker:

```sh
curl -fsSLO https://raw.githubusercontent.com/leafen-org/leafen/main/compose.yaml
docker compose up -d
docker compose exec leafen leafen setup link
```

The last line prints a link to make your account. On a phone, open it in the browser, where any app can go on the home screen. [Install guide](https://github.com/leafen-org/leafen/blob/main/docs/install.md) · [Self-hosting guide](https://github.com/leafen-org/leafen/blob/main/docs/self-hosting.md)

## <a name="apps-and-games"></a>Apps

Pages, Messenger, Drive and Office are made with one goal: bring what you already have, and go on using it. Sign in once, and every app here opens with the same account.

### <img src="assets/icons/pages.png" alt="" width="36" height="36" align="absmiddle"> Pages

**The open-source Notion alternative.** Made to let you bring what you have in Notion and keep using it the way you do now. Pages, databases, views and comments come over. [More](https://github.com/leafen-org/leafen)

<p align="center"><a href="https://github.com/leafen-org/leafen"><img src="assets/clips/pages.webp" alt="The import from Notion runs to its end, and the page it brought opens with its comments, a board and the same plan as a table" width="800"></a></p>

### <img src="assets/icons/messenger.png" alt="" width="36" height="36" align="absmiddle"> Messenger

**The open-source Slack alternative.** Made to let you bring your Slack and keep working the way you do now. Messages come over with their times, threads and reactions, and the bots you wrote for Slack answer here once you change their address and token. [More](https://github.com/leafen-org/leafen-messenger)

<p align="center"><a href="https://github.com/leafen-org/leafen-messenger"><img src="assets/clips/messenger.webp" alt="A Slack export is given to the import page, people are matched, the messages come in, and an old thread opens with its reactions" width="800"></a></p>

### <img src="assets/icons/drive.png" alt="" width="36" height="36" align="absmiddle"> Drive

**The open-source Google Drive alternative.** Made to let you bring your Google Drive and keep using it the way you do now. Give it the ZIP that Google Takeout makes, or drop in a folder. [More](https://github.com/leafen-org/leafen-drive)

<p align="center"><a href="https://github.com/leafen-org/leafen-drive"><img src="assets/clips/drive.webp" alt="A folder is dragged from the computer onto My Drive, and opens once it is up" width="800"></a></p>

### <img src="assets/icons/office.png" alt="" width="36" height="36" align="absmiddle"> Office

**The open-source Google Docs alternative.** Made to take the Word, Excel and PowerPoint files you have, just as they are. They open, edit and save in their own format. [More](https://github.com/leafen-org/leafen-office)

<p align="center"><a href="https://github.com/leafen-org/leafen-office"><img src="assets/clips/office.webp" alt="A number changes in an Excel file, and its totals and chart follow" width="800"></a></p>

### <img src="assets/icons/leafen-files.png" alt="" width="36" height="36" align="absmiddle"> File Collection

**Every file in your pages, in one place.** Images too. Tag them, and put a view of them on any page. [More](https://github.com/leafen-org/leafen-files)

<p align="center"><a href="https://github.com/leafen-org/leafen-files"><img src="assets/clips/file-collection.webp" alt="The files in the pages as a list, then only the images, then all of them as a grid" width="800"></a></p>

### <img src="assets/icons/leafen-team-quiz.png" alt="" width="36" height="36" align="absmiddle"> Team Quiz

**Live quizzes.** Everyone answers on their own screen, guests too. [More](https://github.com/leafen-org/leafen-team-quiz)

<p align="center"><a href="https://github.com/leafen-org/leafen-team-quiz"><img src="assets/clips/team-quiz.webp" alt="A quiz on world capitals: the game code, a question with four answers, and the scores" width="800"></a></p>

### Being made

- **Calendar**: keeps your other calendars and Leafen in step
- **Booking**: a link where people pick a time
- **Monitoring**: watches your sites and servers, with a status page
- **Web Alerts**: tells you when a page changes or a new post is up
- **Signage**: menus and notices on a screen on the wall

### <a name="games"></a>Games

For a break, there are games too. Press one and it opens in your browser, with nothing to install and no sign-in. [See the games](GAMES.md)

## <a name="adding-your-app"></a>Make an app

Anyone can add an open-source app. Once it passes the review, everyone can install it. An app has its own page and its own data, and signs people in with the account they already have. Your AI agent can make one with you.

[Make an app](https://github.com/leafen-org/leafen/blob/main/docs/platform-apps.md) · [Add it to the list](CONTRIBUTING.md#adding-your-app) · [What the review looks at](REVIEW.md)

## Questions

<details>
<summary>How is it tested?</summary>

Before every release, data folders made by earlier versions are opened with the new one, and the desktop apps rehearse the update from the release before. AI agents each play one person in a made-up town or company and work in Leafen for a simulated week, and we read everything they ran into: [thirty agents ran a town on Leafen](https://leafen.org/docs/blog/30-ai-agents-ran-a-town-on-leafen). My own company works in it every day, with its real data.

</details>

<details>
<summary>When do the phone apps come?</summary>

No date yet. Until then a phone uses Leafen in its browser, where any app can go on the home screen.

</details>

<details>
<summary>Does the built-in Tailscale clash with a Tailscale I already run?</summary>

No. Leafen runs a Tailscale device of its own inside the program, beside any Tailscale app on the same computer, and it shows up as one more device in your tailnet, with its own address ([Tailscale](https://github.com/leafen-org/leafen/blob/main/docs/self-hosting.md#tailscale)).

</details>

<details>
<summary>What is the difference between an app and a page plugin?</summary>

An app has an icon on the start screen, a page and data of its own. A page plugin lives inside the pages and keeps its data in them. New ones are made as apps ([Make an app](https://github.com/leafen-org/leafen/blob/main/docs/platform-apps.md), [Page plugins](https://github.com/leafen-org/leafen/blob/main/docs/apps.md)).

</details>

<details>
<summary>What does the commercial license lock?</summary>

Nothing. Every feature is in every Leafen, free. It is only for a company that wants terms other than the AGPL's.

</details>

<details>
<summary>Could Leafen's license close later?</summary>

Every version already released stays AGPL-3.0 for good, and anyone can fork it. Contributions come in under the [CLA](https://github.com/leafen-org/leafen/blob/main/CLA.md), which lets Leafen relicense them only under OSI-approved open source licenses, besides a commercial license given in a contract and app store terms for its store editions.

</details>

<details>
<summary>I run a hosting company. Can I offer Leafen?</summary>

Yes, you're welcome to. Leafen runs no hosting of its own and asks hosts for nothing, now or later. If you want to keep your changes private or use the name, write to hello@leafen.org.

</details>

## License

Every app you can install is open source, each under its own license: the list takes no others. Pages, Messenger, Drive and Office are [AGPL-3.0-only](https://github.com/leafen-org/leafen/blob/main/LICENSE).

<sub>Notion is a trademark of Notion Labs, Inc., Slack a trademark of Salesforce, Inc., Google Docs and Google Drive trademarks of Google LLC, and Word, Excel and PowerPoint trademarks of Microsoft Corporation. Leafen is an independent open source project with no affiliation with, sponsorship by or endorsement from any of them.</sub>
