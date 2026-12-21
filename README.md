<p align="center">
  <img src="AppIcon.svg" width="112" height="112" alt="">
</p>
<h1 align="center">Keep Awake</h1>
<p align="center">Keep your Mac working while the display sleeps.</p>
<p align="center">
  <a href="https://github.com/abhishek8290-github/keep-awake/releases/latest/download/Keep-Awake-macOS-arm64.zip"><strong>Download for Apple silicon</strong></a>
  · <a href="https://github.com/abhishek8290-github/keep-awake/releases">Release notes</a>
  · <a href="#build-from-source">Build from source</a>
</p>

Keep Awake puts the effect of `caffeinate -i` in your macOS menu bar. Start a
long build, download, or backup, then let the screen turn off. A coffee cup
shows whether Keep Awake is active. The app needs no Terminal window and
adds no icon to the Dock.

## Install

The [Mac download](https://github.com/abhishek8290-github/keep-awake/releases/latest/download/Keep-Awake-macOS-arm64.zip)
requires an Apple silicon Mac running macOS 13 Ventura or later.

1. Unzip the download and drag **Keep Awake.app** into **Applications**.
2. Open **Keep Awake**. The filled cup appears in the menu bar immediately.
3. Click the cup and choose **Keep Mac Awake** when you're done.

The download is signed locally with an ad hoc signature and has no Apple
notarization. If macOS blocks it, you can [build the app locally](#build-from-source).
Each release includes a SHA-256 checksum for the ZIP.

## Using the cup

| Menu item | What it does |
| --- | --- |
| **Keep Mac Awake** | Toggles idle sleep prevention. A filled cup means on and an outline means off. |
| **Open at Login** | Starts the app when you sign in. This is off by default. Every launch starts with Keep Mac Awake on. |
| **Quit Keep Awake** | Releases the sleep request and removes the cup from the menu bar. |

The display can dim, lock, and turn off as usual. Closing the lid, choosing
Sleep from the Apple menu, or running low on battery can still put the Mac to
sleep. Keeping the Mac awake on battery uses more power.

If your Mac stays awake after you turn the cup off, another app or an old
`caffeinate` command may still be active. Run `pmset -g assertions` to see
which processes hold a `PreventUserIdleSystemSleep` request.

## Build from source

Use a Mac with Xcode or the Apple Command Line Tools installed. Run the tests
while signed in to a macOS desktop session so AppKit can create the menu item.

```sh
git clone https://github.com/abhishek8290-github/keep-awake.git
cd keep-awake
make test
make build
open ".build/Keep Awake.app"
```

`make package` builds for the current Mac's architecture, signs the app
locally, and writes a ZIP and its `.sha256` file to `.build/`.

## How it works

[AppDelegate.swift](AppDelegate.swift) uses AppKit for the menu and IOKit for
a single `PreventUserIdleSystemSleep` assertion. Switching off or quitting
releases it. The optional login item uses Apple's ServiceManagement framework.
The app works offline, collects no analytics, and has no third-party dependencies.

[Tests.swift](Tests.swift) exercises the menu and checks the test process's
own power assertions on launch, off, on, and quit. The tests leave your
login items unchanged. The [macOS workflow](.github/workflows/macos.yml)
also unpacks the release archive and verifies its signature.
