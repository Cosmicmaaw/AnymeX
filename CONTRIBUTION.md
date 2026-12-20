# AnymeX contribution — session handoff (read me first in a new session)

## Who / where
- GitHub user: **Cosmicmaaw**
- Fork: `Cosmicmaaw/AnymeX` (parent: `RyanYuuki/AnymeX`)
- Local clone: `/home/maaw/Projects/AnymeX`
- Remotes: `origin` = `git@github.com:Cosmicmaaw/AnymeX.git` (SSH — works, no token needed)
  - Key: `~/.ssh/id_ed25519` · fingerprint `SHA256:o3ilwC3hyazdodYPxSkOOmTT6gqf3IJLTZxcJ0+mbkc` (registered on GitHub)
- `upstream` = `https://github.com/RyanYuuki/AnymeX.git`
- Git identity: Cosmicmaaw <Cosmicmaaw@users.noreply.github.com>

## progress 
add the current working task here 
**Rule: only move a task from here (progress) to Finished when the user explicitly tells you to make it finished.** Implementation being done, tests passing, or a build succeeding is NOT enough by itself — leave the task in progress until the user says it is finished.
(none right now — all previous tasks were moved to Finished at the user's explicit request.)

## Finished
(here add the folder included for reach of the finished tasks)

Upstreamable work, not yet sent:

- fix(profile): keep transparent avatars transparent (`1eaf9292`)
- fix(extensions): surface install and update failures (`f82a3ad2`)
- fix(comments): sync episode/chapter tag across the details page (`002e18f0`)
- feat(sources): auto-fallback across extensions, manga order, chapter fixes, Minimal card (`d9f9383c`)

Already sent for review in PR #712 (open): extension health badges, ambient player
mode, AniList about-me preprocessing, settings keys, details/widgets/readers/progress
UI fixes. https://github.com/RyanYuuki/AnymeX/pull/712

## Next steps
1. PR #712 (all 7 finished tasks) is open: https://github.com/RyanYuuki/AnymeX/pull/712 - awaiting review; address reviewer feedback if any.

## Daily contributor loop
```bash
git fetch origin
git checkout -b fix/<thing> origin/main
# ... edit ...
flutter test        # and: dart analyze <changed files>
git push -u fork fix/<thing>    # SSH, no token prompt
# Open PR: base RyanYuuki:main <- head Cosmicmaaw:fix/<thing>
```

## Environment
- Flutter 3.47.5 (`~/Projects/flutter`), Java 27, `.env` stub present (API ids = 0 — login features disabled until real keys added)
- GitHub CLI v2.107.0 installed at `~/.local/bin/gh`, authenticated as Cosmicmaaw (`repo`, `gist`, `read:org`)
- Full test suite: 79/79 pass (download lifecycle + novel chapters + manga order + title matching + source fallback incl. Cloudflare pause/resume + fallback toggle + chapter numbers). `flutter pub get` already run.

## Do NOT commit (untracked helpers in repo root)
- `setup-github-auth.sh` (old HTTPS-token helper — obsolete, SSH is set up)
- `fix-669-recommendation-cache-key.patch` (exported patch of PR #693 commit)
