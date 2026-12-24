# AnymeX contribution — session handoff (read me first in a new session)

## Who / where
- GitHub user: **Cosmicmaaw**
- Fork: `Cosmicmaaw/AnymeX` (parent: `RyanYuuki/AnymeX`)
- Local clone: `/home/maaw/Projects/AnymeX`
- Remotes: `origin` = official `https://github.com/RyanYuuki/AnymeX.git`
- `fork` = `git@github.com:Cosmicmaaw/AnymeX.git` (SSH — works, no token needed)
  - Key: `~/.ssh/id_ed25519` · fingerprint `SHA256:o3ilwC3hyazdodYPxSkOOmTT6gqf3IJLTZxcJ0+mbkc` (registered on GitHub)
- Git identity: Cosmicmaaw <Cosmicmaaw@users.noreply.github.com>

## Read me first: check the official repo before trusting this file

Whenever this file is read in a new session, first fetch upstream and compare our copies with the official ones instead of assuming they are current:

```bash
git remote -v          # identify the official RyanYuuki/AnymeX remote (origin or upstream)
git fetch <official-remote>
git show <official-remote>/main:CONTRIBUTION.md   # official version (may not exist / may differ)
git show <official-remote>/main:install.md        # official version (may not exist / may differ)
git diff <official-remote>/main -- CONTRIBUTION.md install.md
```

If a task, feature or fix listed here already exists upstream, mark it as already upstream and do not redo it.

**Duplicate rule (do not guess):** before implementing, rebasing or opening a PR for anything from this file, investigate thoroughly whether the official `main` already has it:

- search the actual upstream code (`git grep -n <symbol> <official-remote>/main -- '*.dart'`), read the relevant files, and check the merge-base;
- a matching commit subject, a filename, or a line-level diff is NOT proof either way;
- only call something "not upstream" after checking the code itself;
- if upstream already has it, drop our duplicate (or keep only the minimal extension that is genuinely missing) and state what was already there.

## progress 
add the current working task here 
**Rule: only move a task from here (progress) to Finished when the user explicitly tells you to make it finished.** Implementation being done, tests passing, or a build succeeding is NOT enough by itself — leave the task in progress until the user says it is finished.
(none right now — all previous tasks were moved to Finished at the user's explicit request.)

## Finished
(here add the folder included for reach of the finished tasks)

- fix(library): format user scores on the 0-100 scale so a 1/10 no longer shows as 10.0 (Desk report #107)
  - `lib/utils/score_format.dart` (new), `lib/controllers/services/anilist/anilist_auth.dart`, `lib/widgets/common/cards/card_components.dart`, `lib/widgets/media_items/media_item.dart`, `lib/models/models_convertor/carousel/carousel_data.dart`, `lib/screens/profile/widgets/user_media_list_page.dart`, `test/score_format_test.dart` (new)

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
