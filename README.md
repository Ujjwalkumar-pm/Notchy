<div align="center">

# Notchy

**Your MacBook's notch, finally useful.**

Screenshots, parked files, meetings, work alerts, music and AI coding agent approvals,
one hover away at the top of your screen.

[![Latest release](https://img.shields.io/github/v/release/Ujjwalkumar-pm/Notchy?label=release&color=7AA7FF)](https://github.com/Ujjwalkumar-pm/Notchy/releases/latest)
[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-black?logo=apple)](#requirements)
[![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)](#build-from-source)
[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-blue)](LICENSE)
[![Downloads](https://img.shields.io/github/downloads/Ujjwalkumar-pm/Notchy/total?color=30D158)](https://github.com/Ujjwalkumar-pm/Notchy/releases)

### [⬇︎ Download Notchy](https://github.com/Ujjwalkumar-pm/Notchy/releases/latest/download/Notchy.zip)

Free and open source · 1.4 MB · No account, no tracking

<br>

<img src="docs/images/hero.png" alt="Notchy open under the MacBook notch: the Shelf with recent screenshots and parked files, and the Calendar tab counting down to the next meeting" width="100%">

</div>

<br>

## Why Notchy

The notch is dead space. Notchy turns it into a small panel that opens when you hover over it and closes when you move away. It never takes a Dock slot, never steals focus, and stays out of the way until something needs you.

|  | What you get |
|---|---|
| 🗂️ **Shelf** | Your latest screenshots ready to drag anywhere, plus a tray for files you're moving between apps |
| 🤖 **Agent approvals** | Allow or deny your AI coding agent's requests without finding the terminal |
| 📅 **Meetings** | A countdown to your next meeting and a **Join** banner one minute before it starts |
| 🔔 **Work alerts** | Teams and Outlook messages and unread counts, quiet during calls and Focus |
| 🎵 **Music** | Artwork, play/pause, skip, seek, shuffle and sound output |
| 🎧 **Little things** | AirPods battery, charger, drive Eject, and slim volume and brightness pop-ups |
| ✨ **Live activity** | Optional: icons beside the closed notch for an agent working, a meeting in the next 10 minutes, music playing |

<br>

## Features

### 🗂️ Shelf: screenshots and a drop tray

<img src="docs/images/shelf.png" alt="The Shelf tab: a row of recent screenshots and a tray of parked files" width="100%">

- **Recent screenshots.** Your last 8 screenshots and screen recordings, newest first. Drag one straight into Slack, Mail or a document. Click to open, right-click for **Show in Finder**.
- **Drop tray.** Drag files, images or folders onto the notch to park them. The notch glows while you drag, and a banner confirms the drop. Drag them out later into any app.
- **Safe by design.** Notchy keeps a link, not a copy, so it can't fill your disk. Dragging out always copies, so your original never moves. Parked items leave after 24 hours unless you pin them.

### 🤖 AI coding agent approvals

<img src="docs/images/approval.png" alt="An approval card asking to run npm test, with Deny and Allow once buttons" width="100%">

When your agent wants to run a command, just the card drops out of the notch with the exact command, without opening the whole panel (press **⌥⌘N** for the rest). Rest your pointer on it for a moment (so a stray click can't approve anything), then click **Allow once** or **Deny**. Prefer the terminal? Ignore the card and answer there as usual. Questions from the agent go straight to the terminal.

<img src="docs/images/agents.png" alt="The agent tab listing two sessions: one working, one idle" width="100%">

The agent tab shows every session at a glance: working, waiting for you, or idle.

### 📅 Never miss a meeting

<img src="docs/images/calendar.png" alt="The Calendar tab: a ring counting down to Design review in 5 minutes, with a Join button and the rest of today's meetings" width="100%">

A ring counts down to your next meeting, with who's attending and a one-click **Join** for Teams, Zoom and Google Meet links. One minute before a meeting starts, a banner slides out of the notch, even when the panel is closed.

### 🔔 Work alerts without switching apps

<img src="docs/images/alerts.png" alt="The Alerts tab with Outlook and Teams unread counts and a list of recent messages" width="100%">

Teams and Outlook messages wait in one list, with each app's unread count on top. Banners stay quiet during calls, Focus and full-screen video, so they don't interrupt you mid-meeting.

### 🎵 Music

<img src="docs/images/music.png" alt="The Music tab: album artwork, track title, a seek bar and playback controls" width="100%">

Artwork, play/pause, skip, drag to seek, shuffle and sound output, for Apple Music, Spotify and most other players.

### ✨ Banners and pop-ups

<img src="docs/images/banners.png" alt="Banners for a meeting starting in 1 minute and AirPods connecting" width="100%">
<img src="docs/images/banners2.png" alt="A banner for a finished agent task and a slim volume pop-up" width="100%">

By default the closed notch stays exactly the size of your Mac's notch. Turn on **Live activity** in Settings → Notch and small icons beside it show an agent at work, a meeting about to start (with the minutes left) and music playing.

Short banners for meetings, AirPods and other devices, chargers, drive Eject and finished agent tasks. The big macOS volume and brightness boxes are replaced by a slim pop-up under the notch.

### 🎨 Make it yours

<img src="docs/images/glass.png" alt="The Calendar tab in the frosted Glass theme" width="100%">

Black or frosted **Glass** theme, five accent colours, drag to reorder tabs or turn them off, swipe between tabs, open from the centre, left or right, pick the animation, and set your own size. On an external monitor? Set **Show on → Screen with pointer** and Notchy follows you, drawing its own notch on screens that have none.

<br>

## Install

> [!NOTE]
> Requires **macOS 14 or later**. Best on a MacBook with a notch; on other Macs Notchy sits at the top centre of the screen.

1. **[Download Notchy.zip](https://github.com/Ujjwalkumar-pm/Notchy/releases/latest/download/Notchy.zip)**, unzip it, and drag **Notchy** into **Applications**.
2. **Open it.** Notchy isn't notarized by Apple, so the first time macOS says it can't verify it. Click **Done**, then go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway**. You only do this once.
3. **Follow the 3-step welcome:** hover the notch, allow only the permissions you want, and pick your tabs.

There's a [90-second install video](https://github.com/Ujjwalkumar-pm/Notchy/releases/download/v1.0.0/Notchy-Install-Video.mp4) if you'd like to watch it first.

**Updating?** Download the new zip and replace the old app. Your settings are kept.

<details>
<summary><b>Which permissions does Notchy ask for, and why?</b></summary>

<br>

Every permission is optional. Skip one and only that feature stays off.

| Permission | Used for | Asked |
|---|---|---|
| Calendar | Your next meeting and the 1-minute reminder | In the welcome |
| Accessibility | Teams and Outlook alerts, volume and brightness keys | In the welcome |
| Focus | Pausing banners while a Focus is on | In the welcome |
| Bluetooth | Banners when AirPods and other devices connect | In the welcome |
| Desktop folder | Showing your screenshots on the Shelf | The first time you open the Shelf |

</details>

<br>

## Privacy and your Mac

| | |
|---|---|
| 🔒 **Stays on your Mac** | Alerts, calendar events and screenshots are read on your Mac and never sent anywhere. No account, no analytics. |
| 🌐 **No internet listener** | The only network port is on `127.0.0.1` (your own Mac), for your coding agent. |
| 🪶 **Light** | Measured on an idle MacBook: 0% CPU, about 23 MB of memory, no background wake-ups, and it never keeps your Mac awake. The app is 5.5 MB. |
| 🧩 **Agent integration** | Notchy adds its own entries to `~/.claude/settings.json` so your coding agent can send it status and approval requests. It backs the file up first and never edits anyone else's entries. If Notchy isn't running, the agent simply asks in the terminal. Turn it off in **Settings → General**. |
| 🗂️ **Shelf data** | Only a list of links, in `~/Library/Application Support/Notchy/tray.json`. |
| 🚀 **Start at login** | On by default. Change it in **Settings → General**. |

Open **Settings** by right-clicking the notch, or turn on the menu-bar icon.

<br>

## FAQ

<details>
<summary><b>Will Notchy slow down my Mac or drain the battery?</b></summary>

<br>

No. When idle it uses no measurable CPU, wakes up nothing in the background and never stops your Mac from sleeping. The Shelf only checks your screenshot folder when a file there changes.

</details>

<details>
<summary><b>Does it work on Macs without a notch, or on an external display?</b></summary>

<br>

Yes on Macs without a notch: Notchy sits at the top centre of the screen. External displays aren't supported yet; it's on the roadmap.

</details>

<details>
<summary><b>The Shelf shows no screenshots.</b></summary>

<br>

Click **Open Settings…** on the Shelf and turn on Notchy under **Files and Folders → Desktop folder**. Notchy finds screenshots by the marker macOS adds to them, so it works whatever your screenshots are named and wherever you save them.

</details>

<details>
<summary><b>Can someone approve a command by clicking the notch by accident?</b></summary>

<br>

No. The **Allow** button only unlocks after your pointer has rested on the card for a moment, and it never auto-approves. Without Notchy running, your agent falls back to its normal terminal prompt.

</details>

<br>

## Uninstall

1. In **Settings → General**, turn off the coding-agent integration (this removes Notchy's entries from `~/.claude/settings.json`).
2. Right-click the notch → **Quit Notchy**.
3. Drag Notchy from **Applications** to the Trash.
4. Optional: delete `~/Library/Application Support/Notchy` (the Shelf's list of links).

<br>

## Build from source

Needs the Xcode Command Line Tools (Swift 6) on macOS 14 or later.

```sh
swift build                 # debug build
swift run NotchyChecks      # tests
bash scripts/bundle.sh      # release build → /Applications/Notchy.app
```

`scripts/bundle.sh` creates a local self-signed code-signing certificate the first time, so permissions survive rebuilds.

<br>

## Credits

Built by Ujjwal Kumar.

- Now Playing uses [mediaremote-adapter](https://github.com/ungive/mediaremote-adapter) (BSD-3-Clause).
- Some window and notch-shape code is derived from Atoll (GPL-3.0), itself derived from boring.notch (GPL-3.0); see `reference/atoll/NOTICE`.

## License

GPL-3.0. See [LICENSE](LICENSE).
