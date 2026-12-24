# AnymeX Dev Build - Install & Update Guide (for AI agents)

This file explains how to update the user's personal AnymeX build on their
Android device from the official upstream repository, while keeping the user's
own features and bug fixes.

## Read me first: compare with the official repo

Whenever this file is read, first fetch upstream and check the official copy of
these instructions before applying them - the facts below go stale:

```bash
git remote -v          # identify the official RyanYuuki/AnymeX remote (origin or upstream)
git fetch <official-remote>
git show <official-remote>/main:install.md        # official version (may not exist / may differ)
git show <official-remote>/main:CONTRIBUTION.md   # official version (may not exist / may differ)
git diff <official-remote>/main -- install.md CONTRIBUTION.md
```

Merge anything new from the official version into these instructions before
proceeding, then follow the process below.

**Duplicate rule (do not guess):** before rebasing, building or keeping any of
the user's local changes, investigate thoroughly whether the official `main`
already contains them:

- search the actual upstream code
  (`git grep -n <symbol> <official-remote>/main -- '*.dart'`), read the relevant
  files, and check the merge-base;
- a matching commit subject, a filename, or a line-level diff is NOT proof either way;
- only call a local change "not upstream" after checking the code itself;
- if upstream already has it, drop the duplicate (or keep only the minimal
  extension that is genuinely missing) and tell the user what was already there.

## Current state (update the facts below when they change)

- Repo: `/home/maaw/Projects/AnymeX` (fork of `RyanYuuki/AnymeX`)
- Remotes: `origin` = official `https://github.com/RyanYuuki/AnymeX`,
  `fork` = user's own `git@github.com:Cosmicmaaw/AnymeX`
- Last known stable official release: **v3.2.2** (pubspec `3.2.2+44`), as of 2026-12-18.
  Re-check before trusting this number (see step 1).
- User's working branch: `main` (contains user's own commits on top of upstream;
  may also have uncommitted edits in `android/` files).
- Apps on device (all separate packages, installed side-by-side):
  - `com.ryan.anymex` - official AnymeX (stable from upstream releases) - do NOT touch.
  - `com.ryan.anymex.devrel` ("AnymeX Dev") - the user's **release** build,
    for daily use. Built with `flutter build apk --release`.
  - `com.ryan.anymex.dev` ("AnymeX Dev Debug") - the user's **debug** build,
    for live testing / hot reload (`flutter run`).
  The `.dev`/`.devrel` suffixes are a local change in `android/app/build.gradle.kts`.
- Preferred build for daily use: **release** (`flutter build apk --release`) -
  the debug variant is much slower (JIT). Release is signed with the debug
  keystore when `android/key.properties` does not exist.
- Device: adb serial `10BE7J1FF5000UB` (vivo V2334). Check with `adb devices`.
- Signing key: `~/.android/debug.keystore` (alias `androiddebugkey`, all
  passwords `android`). Every build must keep using this same key or the
  update will not install over the existing app.

## Goal

Keep the user's two dev apps (`.devrel` release and `.dev` debug) on the
device, both:

- up to date with official upstream changes, and
- carrying the user's own features/fixes on top.

Updates are manual: sync git, rebuild, reinstall with `adb install -r`.

## Step 1 - Check whether an update exists

```bash
git fetch origin
# official version in the upstream source:
git show origin/main:pubspec.yaml | grep "^version:"
# official latest release tag (stable):
git tag --sort=-v:refname | head -1
# or via GitHub API:
curl -s https://api.github.com/repos/RyanYuuki/AnymeX/releases/latest | grep '"tag_name"'
# what is installed on the device:
adb shell dumpsys package com.ryan.anymex.devrel | grep -E "versionName|versionCode"
adb shell dumpsys package com.ryan.anymex.dev | grep -E "versionName|versionCode"
# what the user's branch has that upstream doesn't (and vice versa):
git rev-list --left-right --count origin/main...main   # left=behind, right=ahead
```

Update is needed if `origin/main` has commits not in `main` (behind > 0) -
even when the version number did not change (unreleased fixes).

## Step 2 - Sync while preserving the user's work

The user's changes are their own commits on `main`. Never drop them.

```bash
git status                 # must be clean; commit or stash any local edits first
git branch backup/main-$(date +%Y%m%d)   # safety net before rewriting history
git rebase origin/main
```

Conflict policy when rebasing:

- Replay the user's commits ON TOP of upstream. Do not `--skip` or `--drop`
  the user's commits.
- In a conflict, keep BOTH sides where possible: the upstream fix AND the
  user's change. Read both versions and combine them; never blindly pick one.
- Files that commonly conflict because the user edits them:
  `android/app/build.gradle.kts`, `android/build.gradle.kts`,
  `android/app/src/main/AndroidManifest.xml`, `android/app/google-services.json`,
  `pubspec.yaml`, `lib/main.dart`.
- If it gets messy: `git rebase --abort` restores the previous state; the
  backup branch also restores it. Prefer a clean `git merge origin/main`
  over a broken rebase.
- After resolving: `git add <files> && git rebase --continue`
- Sanity check afterwards: `git log --oneline origin/main..main` should show
  the user's commits; `flutter analyze` should not report new errors.

## Step 3 - Build and install

```bash
# release (daily app, package com.ryan.anymex.devrel)
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk

# debug (live testing, package com.ryan.anymex.dev)
flutter build apk --debug    # or: flutter run -d 10BE7J1FF5000UB
adb install -r build/app/outputs/flutter-apk/app-debug.apk

# verify:
adb shell dumpsys package com.ryan.anymex.devrel | grep -E "versionName|versionCode"
adb shell dumpsys package com.ryan.anymex.dev | grep -E "versionName|versionCode"
```

## Update session - step by step

1. **Sync**
   - `git status` - must be clean; commit or stash first.
   - `git branch backup/main-$(date +%Y%m%d)`
   - `git fetch origin`
   - `git rebase origin/main`
   - On conflict: combine both sides, `git add <files>`, `git rebase --continue`.
   - `flutter analyze` - no new errors.
2. **Debug app** (`com.ryan.anymex.dev`, live testing)
   - `flutter run -d 10BE7J1FF5000UB` (builds + installs).
   - Test with hot reload; press `q` when done.
3. **Release app** (`com.ryan.anymex.devrel`, daily use)
   - `flutter build apk --release`
   - `adb install -r build/app/outputs/flutter-apk/app-release.apk`
   - Verify: `adb shell dumpsys package com.ryan.anymex.devrel | grep versionName`

## Hard rules - do NOT

- Do NOT `adb uninstall com.ryan.anymex.devrel` or `com.ryan.anymex.dev` - it
  wipes app data and can only be reinstalled if the same debug keystore is
  still used. Always use `adb install -r` (replace, keep data).
- Do NOT change the `applicationIdSuffix` values (`.dev` debug, `.devrel`
  release), the signing config, or the application IDs.
- Do NOT delete or regenerate `~/.android/debug.keystore` (back it up if asked).
- Do NOT push rewritten history to `fork` without `--force-with-lease`, and only
  if the user asks.
- Do NOT reset `main` to `origin/main` (that would discard the user's commits).

## TL;DR

```bash
git fetch origin && git rebase origin/main   # resolve conflicts keeping both sides
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
```
