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
1. - Fixed new release cards stopping for finished anime and not showing for the last episode.
  - Files: `lib/screens/home_page.dart`
2. - Added "Anymex Desk" link (https://anymex-desk.asheby.workers.dev/) in Settings > About > Development for help and bug reports.
  - Files: `lib/screens/settings/sub_settings/settings_about.dart`
3. - Fix profile bio not rendering AniList media links as embedded cards with images (bio contains inline HTML like `<center>` and bare `anilist.co/anime|manga/<id>` URLs). Also strips parentheses that exclusively wrap a media card link. Now matches editor preview / AniList. Also fixed duplicate Hero tags in profile favourites (same show title in anime & manga) that crashed navigation.
  - Files: `lib/utils/anilist_about_preprocess.dart`, `lib/utils/al_about_me.dart`, `lib/screens/profile/widgets/favorites_section.dart`, `test/profile_bio_render_test.dart`
4. - Fixed RenderFlex overflow in comments: collapsed `ExpandableCommentText` put the `DiscordMarkdown` Column inside `ConstrainedBox(maxHeight: ~100)`, overflowing by 66px on long comments. Now clipped with `OverflowBox` inside a fixed-height box, with the fade `ShaderMask` kept outside so it still ends at the collapse boundary.
  - Files: `lib/screens/anime/widgets/comments/widgets/expandable_comment_text.dart`, `test/expandable_comment_overflow_test.dart`
5. - Fixed tracking not marking the last chapter as read (AnymeX Desk report 179) — tracker stayed 1 behind local progress (214 vs AniList 213), sometimes by random amounts on the info page. Tracked/local/comment-section progress is now simply the current chapter/episode number everywhere (all `n - 1` progress adjustments removed). Progress guards now compare against this media's server progress (`resolveTrackedServerProgress`) instead of `currentMedia.episodeCount`, manga pushes completion during reading as well as on exit, exact-id matching wins over cross-service id collisions on the info page, and the social section shows current progress for the user's own entry. Chapter progress line (details continue bar) now reflects the fraction of the single current chapter read (page/totalPages), so it is half-length when halfway through a chapter.
  - Files: `lib/controllers/service_handler/service_handler.dart`, `lib/models/Anilist/anilist_media_user.dart`, `lib/screens/manga/controller/reader_controller.dart`, `lib/screens/anime/watch/controller/player_controller.dart`, `lib/screens/novel/reader/controller/reader_controller.dart`, `lib/screens/anime/details/controller/media_details_controller.dart`, `lib/screens/anime/widgets/episode_list_builder.dart`, `lib/screens/anime/widgets/episode_watch_screen.dart`, `lib/screens/novel/details/widgets/chapters_section.dart`, `lib/screens/anime/widgets/social_section.dart`, `lib/screens/anime/details/widgets/media_stats_section.dart`, `lib/screens/anime/details/widgets/media_stats_section_new.dart`, `test/tracked_progress_test.dart`, `test/chapter_progress_test.dart`
6. - Visual warning badges for failed extensions (AnymeX Desk suggestion 94): warning pill with the error reason next to the extension name on installed & available tabs, manual mark-as-broken from the badge long-press or extension settings, persistence with expiry / version-change / successful-retest / successful-playback clearing, and badge on/off + expiry settings.
  - Files: `lib/models/extension_health.dart`, `lib/controllers/extensions/extension_health_controller.dart`, `lib/screens/extensions/ExtensionItem.dart`, `lib/screens/extensions/ExtensionTesting/extension_test_item.dart`, `lib/screens/extensions/ExtensionSettings/ExtensionSettings.dart`, `lib/screens/settings/sub_settings/settings_extensions.dart`, `lib/controllers/settings/settings.dart`, `lib/database/data_keys/keys.dart`, `lib/main.dart`, `lib/screens/anime/watch/controller/player_controller.dart`, `lib/screens/manga/controller/reader_controller.dart`, `lib/screens/novel/reader/controller/reader_controller.dart`, `test/extension_health_test.dart`
7. - Added ambient mode to the video player (AnymeX Desk suggestion 285): blurred scene glow behind the player so letterbox areas blend with the video, ON/OFF toggle, adjustable blur + brightness, all locales translated. Implemented by rendering the live video surface a second time at 72px, blurring and scaling it (no frame capture, follows the scene every frame); the native platform-view engine falls back to a poster-colour glow. Also fixed the iOS26 control theme bottom row overflowing on narrow screens.
   - Files: `lib/screens/anime/watch/controls/widgets/ambient_background.dart`, `lib/screens/anime/watch/watch_view.dart`, `lib/screens/anime/watch/controller/player_controller.dart`, `lib/screens/anime/watch/player/base_player.dart`, `lib/screens/anime/watch/player/media_kit_player.dart`, `lib/screens/anime/watch/player/native_player.dart`, `lib/screens/anime/watch/controls/widgets/player_settings_pane.dart`, `lib/screens/settings/sub_settings/settings_player.dart`, `lib/screens/anime/watch/controls/themes/player_control_themes/ios26_player_control_theme.dart`, `lib/screens/local_source/player/offline_player.dart`, `lib/screens/downloads/widgets/downloaded_watch_page.dart`, `lib/controllers/settings/settings.dart`, `lib/models/player/player_adaptor.dart`, `lib/database/data_keys/keys.dart`, `lib/l10n/app_en.arb`, `test/ambient_mode_test.dart`

## Next steps
1. 7 tasks are done — push pr to the github with the permission of the user to the parent repo: `github.com/RyanYuuki/AnymeX` (awaiting the user's permission)

## Daily contributor loop
```bash
git fetch upstream
git checkout -b fix/<thing> upstream/main
# ... edit ...
flutter test        # and: dart analyze <changed files>
git push -u origin fix/<thing>    # SSH, no token prompt
# Open PR: base RyanYuuki:main <- head Cosmicmaaw:fix/<thing>
```

## Environment
- Flutter 3.47.5 (`~/Projects/flutter`), Java 27, `.env` stub present (API ids = 0 — login features disabled until real keys added)
- GitHub CLI v2.107.0 installed at `~/.local/bin/gh`, authenticated as Cosmicmaaw (`repo`, `gist`, `read:org`)
- Full test suite: 79/79 pass (download lifecycle + novel chapters + manga order + title matching + source fallback incl. Cloudflare pause/resume + fallback toggle + chapter numbers). `flutter pub get` already run.

## Do NOT commit (untracked helpers in repo root)
- `setup-github-auth.sh` (old HTTPS-token helper — obsolete, SSH is set up)
- `fix-669-recommendation-cache-key.patch` (exported patch of PR #693 commit)
