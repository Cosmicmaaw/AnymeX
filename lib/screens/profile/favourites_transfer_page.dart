import 'package:anymex/controllers/services/anilist/anilist_auth.dart';
import 'package:anymex/controllers/services/anilist/anilist_data.dart';
import 'package:anymex/controllers/service_handler/service_handler.dart';
import 'package:anymex/services/favourites_transfer_service.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_section_builder.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_text.dart';
import 'package:anymex/widgets/anymex_widgets/anymex_tile.dart';
import 'package:anymex/widgets/common/anymex_scaffold.dart';
import 'package:anymex/widgets/non_widgets/snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Import and export AniList profile favourites (anime, manga, characters,
/// staff, studios) as a JSON file. Imported files can be applied to the
/// signed-in AniList profile.
class FavouritesTransferPage extends StatefulWidget {
  final String? initialUsername;
  const FavouritesTransferPage({super.key, this.initialUsername});

  @override
  State<FavouritesTransferPage> createState() => _FavouritesTransferPageState();
}

class _FavouritesTransferPageState extends State<FavouritesTransferPage> {
  final _auth = Get.find<AnilistAuth>();
  final _service = FavouritesTransferService();
  late final TextEditingController _usernameController;

  bool _busy = false;
  String? _progress;
  FavouritesBundle? _exportBundle;
  FavouritesBundle? _importBundle;
  String? _exportSource;

  @override
  void initState() {
    super.initState();
    _usernameController =
        TextEditingController(text: widget.initialUsername ?? '');
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  String _summary(FavouritesBundle bundle) {
    return 'Anime: ${bundle.anime.length} • Manga: ${bundle.manga.length} • '
        'Characters: ${bundle.characters.length} • Staff: ${bundle.staff.length} • '
        'Studios: ${bundle.studios.length}';
  }

  Future<void> _fetchFavourites() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _progress = 'Fetching favourites…';
    });
    try {
      final username = _usernameController.text.trim();
      if (username.isEmpty) {
        if (!_auth.isLoggedIn.value) {
          errorSnackBar('Connect AniList first or enter a username');
          return;
        }
        final current = _auth.profileData.value;
        if (current.name == null || current.name!.isEmpty) {
          errorSnackBar('Could not read your AniList profile');
          return;
        }
        final fresh = await _auth.fetchUserByName(current.name!, forceRefresh: true);
        if (fresh == null) {
          errorSnackBar('Could not fetch your favourites');
          return;
        }
        _exportBundle = FavouritesBundle.fromProfile(fresh, source: fresh.name);
        _exportSource = fresh.name;
      } else {
        final bundle = await _service.fetchFromUsername(username);
        if (bundle == null) {
          errorSnackBar('Could not find AniList user "$username"');
          return;
        }
        _exportBundle = bundle;
        _exportSource = username;
      }
      if (_exportBundle!.isEmpty) {
        infoSnackBar('This profile has no favourites to export');
      }
    } catch (e) {
      errorSnackBar('Failed to fetch favourites: $e');
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _progress = null;
        });
      }
    }
  }

  Future<void> _exportToFile() async {
    final bundle = _exportBundle;
    if (_busy || bundle == null) return;
    setState(() {
      _busy = true;
      _progress = 'Saving favourites file…';
    });
    try {
      final path = await _service.exportToFile(
        bundle,
        username: _exportSource ?? bundle.source,
      );
      if (path == null || path.isEmpty) {
        infoSnackBar('Export cancelled');
        return;
      }
      successSnackBar('Favourites exported to $path', duration: 5000);
    } catch (e) {
      errorSnackBar('Export failed: $e');
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _progress = null;
        });
      }
    }
  }

  Future<void> _pickImportFile() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _progress = 'Reading favourites file…';
    });
    try {
      final parsed = await _service.pickAndReadFile();
      if (parsed == null || parsed.isEmpty) {
        if (mounted) setState(() => _busy = false);
        infoSnackBar('No favourites found in that file');
        return;
      }
      final enriched = await _service.enrichBundle(
        parsed,
        onProgress: (label, done, total) {
          if (!mounted) return;
          setState(() {
            _progress = 'Fetching details $done/$total'
                '${label.isEmpty || label == 'done' ? '' : ' • $label'}';
          });
        },
      );
      if (!mounted) return;
      setState(() {
        _importBundle = enriched;
        _busy = false;
        _progress = null;
      });
      successSnackBar('Loaded ${enriched.total} favourites from file');
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _progress = null;
        });
      }
      errorSnackBar('Import failed: $e');
    }
  }

  Future<void> _applyImport() async {
    final bundle = _importBundle;
    if (_busy || bundle == null) return;
    if (!_auth.isLoggedIn.value) {
      errorSnackBar('Connect AniList to add favourites to your profile');
      return;
    }
    setState(() {
      _busy = true;
      _progress = 'Applying favourites…';
    });
    try {
      final result = await _service.applyToCurrentProfile(
        bundle,
        onProgress: (label, done, total) {
          if (!mounted) return;
          setState(() {
            _progress = 'Adding favourites $done/$total'
                '${label.isEmpty || label == 'done' ? '' : ' • $label'}';
          });
        },
      );
      if (!mounted) return;
      successSnackBar(
        'Added ${result.applied} favourites • '
        '${result.alreadyFavourited} already added • '
        '${result.notFound} not found • ${result.failed} failed',
        duration: 6000,
      );
      try {
        await Get.find<AnilistData>().refresh();
      } catch (_) {}
    } catch (e) {
      errorSnackBar('Could not apply favourites: $e');
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _progress = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colorScheme;
    return AnymeXScaffold(
      showHeader: true,
      headerTitle: 'Favourites transfer',
      body: Obx(() {
        final loggedIn = _auth.isLoggedIn.value;
        final name = _auth.profileData.value.name ?? 'User';
        final avatar = _auth.profileData.value.avatar;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
          children: [
            AnymeXSectionBuilder(
              title: 'AniList account',
              children: [
                AnymeXTile(
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundImage:
                        avatar != null && avatar.isNotEmpty ? NetworkImage(avatar) : null,
                    child: avatar == null || avatar.isEmpty
                        ? const Icon(Icons.person)
                        : null,
                  ),
                  title: loggedIn ? name : 'Not connected',
                  subtitle: loggedIn
                      ? 'Favourites you add go to this profile'
                      : 'Tap to connect AniList',
                  trailing: loggedIn
                      ? Icon(Icons.check_circle_rounded, color: colors.primary)
                      : Icon(Icons.login_rounded, color: colors.primary),
                  onTap: loggedIn
                      ? null
                      : () async {
                          await Get.find<ServiceHandler>().anilistService.login(context);
                        },
                ),
              ],
            ),
            AnymeXSectionBuilder(
              title: 'Export favourites to file',
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                  child: TextField(
                    controller: _usernameController,
                    enabled: !_busy,
                    decoration: InputDecoration(
                      labelText: 'AniList username (optional)',
                      hintText: 'Leave empty to use your profile',
                      filled: true,
                      fillColor: colors.surfaceContainer.withValues(alpha: 0.4),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                AnymeXTile(
                  icon: Icons.cloud_download_rounded,
                  title: 'Fetch favourites',
                  subtitle: _exportBundle != null
                      ? _summary(_exportBundle!)
                      : 'Load favourites from your profile or another username',
                  onTap: _busy ? null : _fetchFavourites,
                ),
                AnymeXTile(
                  icon: Icons.save_alt_rounded,
                  title: 'Save to file',
                  subtitle: _exportBundle == null
                      ? 'Fetch favourites first'
                      : 'Save as a JSON file to share or import later',
                  onTap:
                      _busy || _exportBundle == null ? null : _exportToFile,
                ),
              ],
            ),
            AnymeXSectionBuilder(
              title: 'Import favourites from file',
              children: [
                AnymeXTile(
                  icon: Icons.file_open_rounded,
                  title: 'Choose favourites file',
                  subtitle: _importBundle != null
                      ? _summary(_importBundle!)
                      : 'Pick a favourites JSON file to fetch its details',
                  onTap: _busy ? null : _pickImportFile,
                ),
                AnymeXTile(
                  icon: Icons.favorite_rounded,
                  title: 'Add to my AniList profile',
                  subtitle: _importBundle == null
                      ? 'Import a file first'
                      : 'Adds missing favourites. Existing ones are kept.',
                  onTap: _busy || _importBundle == null ? null : _applyImport,
                ),
              ],
            ),
            if (_progress != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  children: [
                    const CircularProgressIndicator(strokeWidth: 2),
                    const SizedBox(height: 10),
                    AnymeXText(
                      _progress!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: AnymeXText(
                'AniList only lets you change favourites on your own account. '
                'To share favourites with someone else, send them the exported '
                'file and let them import it here.',
                style: TextStyle(
                  fontSize: 12,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
