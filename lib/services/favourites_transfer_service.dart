import 'dart:convert';
import 'dart:io';

import 'package:anymex/controllers/services/anilist/anilist_auth.dart';
import 'package:anymex/models/Anilist/anilist_profile.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';

/// One entry of a favourites export file (anime, manga, character, staff,
/// or studio). Entries without an [id] are resolved by name on import.
class FavTransferEntry {
  int? id;
  String name;
  String? image;

  FavTransferEntry({this.id, this.name = '', this.image});

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (name.trim().isNotEmpty) 'name': name.trim(),
        if (image != null && image!.isNotEmpty) 'image': image,
      };

  static int? _parseId(dynamic raw) {
    if (raw == null) return null;
    if (raw is int) return raw > 0 ? raw : null;
    return int.tryParse(raw.toString().trim());
  }

  static String? _readImage(dynamic raw) {
    if (raw == null) return null;
    if (raw is String) return raw.isEmpty ? null : raw;
    if (raw is Map) {
      return _readImage(raw['large'] ?? raw['medium'] ?? raw['url']);
    }
    return null;
  }

  static String _readName(dynamic raw) {
    if (raw == null) return '';
    if (raw is String) return raw.trim();
    if (raw is Map) {
      final title = raw['title'];
      if (title is Map) {
        final t = title['userPreferred'] ??
            title['english'] ??
            title['romaji'] ??
            title['native'];
        if (t != null) return t.toString().trim();
      } else if (title is String && title.trim().isNotEmpty) {
        return title.trim();
      }
      final name = raw['name'];
      if (name is Map) {
        final n = name['userPreferred'] ?? name['full'] ?? name['native'];
        if (n != null) return n.toString().trim();
      } else if (name is String && name.trim().isNotEmpty) {
        return name.trim();
      }
      for (final key in const [
        'userPreferred',
        'canonicalTitle',
        'label',
        'title',
        'name',
        'text',
      ]) {
        final v = raw[key];
        if (v is String && v.trim().isNotEmpty) return v.trim();
      }
    }
    return '';
  }

  factory FavTransferEntry.fromDynamic(dynamic raw) {
    if (raw is String) {
      return FavTransferEntry(name: raw.trim());
    }
    if (raw is num) {
      return FavTransferEntry(id: raw.toInt());
    }
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      final id = _parseId(
        map['id'] ??
            map['anilistId'] ??
            map['anilist_id'] ??
            map['malId'] ??
            map['mal_id'] ??
            map['node']?['id'],
      );
      final name = _readName(map['node'] is Map ? map['node'] : map);
      final image = _readImage(
        map['image'] ??
            map['cover'] ??
            map['poster'] ??
            map['coverImage'] ??
            map['image_url'] ??
            (map['node'] is Map ? map['node']['image'] : null) ??
            (map['node'] is Map ? map['node']['coverImage'] : null),
      );
      return FavTransferEntry(id: id, name: name, image: image);
    }
    return FavTransferEntry();
  }
}

/// A complete favourites collection, stored as a small JSON file.
class FavouritesBundle {
  final String? source;
  final List<FavTransferEntry> anime;
  final List<FavTransferEntry> manga;
  final List<FavTransferEntry> characters;
  final List<FavTransferEntry> staff;
  final List<FavTransferEntry> studios;

  FavouritesBundle({
    this.source,
    List<FavTransferEntry>? anime,
    List<FavTransferEntry>? manga,
    List<FavTransferEntry>? characters,
    List<FavTransferEntry>? staff,
    List<FavTransferEntry>? studios,
  })  : anime = anime ?? [],
        manga = manga ?? [],
        characters = characters ?? [],
        staff = staff ?? [],
        studios = studios ?? [];

  int get total =>
      anime.length +
      manga.length +
      characters.length +
      staff.length +
      studios.length;

  bool get isEmpty => total == 0;

  factory FavouritesBundle.fromProfile(Profile profile, {String? source}) {
    final fav = profile.favourites;
    List<FavTransferEntry> media(List<FavouriteMedia> items) => items
        .map((e) => FavTransferEntry(
              id: int.tryParse(e.id ?? ''),
              name: e.title ?? '',
              image: e.cover,
            ))
        .toList();

    List<FavTransferEntry> people(dynamic items) => (items as List)
        .map((e) => FavTransferEntry(
              id: int.tryParse((e.id ?? '').toString()),
              name: (e.name ?? '').toString(),
              image: e.image as String?,
            ))
        .toList();

    return FavouritesBundle(
      source: source ?? profile.name,
      anime: media(fav?.anime ?? []),
      manga: media(fav?.manga ?? []),
      characters: people(fav?.characters ?? []),
      staff: people(fav?.staff ?? []),
      studios: [for (final s in fav?.studios ?? <FavouriteStudio>[]) FavTransferEntry(id: int.tryParse(s.id ?? ''), name: s.name ?? '')],
    );
  }

  factory FavouritesBundle.fromJson(dynamic decoded, {String? source}) {
    if (decoded is List) {
      return FavouritesBundle(
        source: source,
        anime: decoded.map(FavTransferEntry.fromDynamic).toList(),
      );
    }
    if (decoded is! Map) {
      throw const FormatException('Not a favourites file');
    }
    final root = Map<String, dynamic>.from(decoded);
    final container = root['favourites'] is Map
        ? Map<String, dynamic>.from(root['favourites'] as Map)
        : (root['data'] is Map && (root['data'] as Map)['favourites'] is Map
            ? Map<String, dynamic>.from(
                (root['data'] as Map)['favourites'] as Map)
            : root);

    List<FavTransferEntry> readList(List<String> keys) {
      for (final key in keys) {
        final value = container[key];
        if (value is List) {
          return value.map(FavTransferEntry.fromDynamic).toList();
        }
        if (value is Map && value['nodes'] is List) {
          return (value['nodes'] as List)
              .map(FavTransferEntry.fromDynamic)
              .toList();
        }
      }
      return [];
    }

    return FavouritesBundle(
      source: source ??
          root['source']?.toString() ??
          root['username']?.toString() ??
          root['user']?.toString(),
      anime: readList(const ['anime']),
      manga: readList(const ['manga']),
      characters: readList(const ['characters', 'character']),
      staff: readList(const ['staff']),
      studios: readList(const ['studios', 'studio']),
    );
  }

  Map<String, dynamic> toJson() => {
        'format': 'anymex-favourites',
        'version': 1,
        'service': 'anilist',
        if (source != null && source!.trim().isNotEmpty) 'source': source,
        'exportedAt': DateTime.now().toUtc().toIso8601String(),
        'favourites': {
          'anime': anime.map((e) => e.toJson()).toList(),
          'manga': manga.map((e) => e.toJson()).toList(),
          'characters': characters.map((e) => e.toJson()).toList(),
          'staff': staff.map((e) => e.toJson()).toList(),
          'studios': studios.map((e) => e.toJson()).toList(),
        },
      };
}

class FavouritesApplyResult {
  int applied = 0;
  int alreadyFavourited = 0;
  int notFound = 0;
  int failed = 0;

  int get total => applied + alreadyFavourited + notFound + failed;
}

class FavouritesTransferService {
  AnilistAuth get _auth => Get.find<AnilistAuth>();

  String _sanitize(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return 'profile';
    final cleaned =
        value.replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_').replaceAll(
              RegExp(r'\s+'),
              '_',
            );
    return cleaned.isEmpty ? 'profile' : cleaned;
  }

  Future<String?> exportToFile(FavouritesBundle bundle, {String? username}) async {
    final data = const JsonEncoder.withIndent('  ').convert(bundle.toJson());
    final fileName =
        '${_sanitize(username ?? bundle.source)}_favourites.json';

    if (Platform.isAndroid || Platform.isIOS) {
      return FilePicker.platform.saveFile(
        dialogTitle: 'Save favourites',
        fileName: fileName,
        bytes: utf8.encode(data),
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
    }

    final outputPath = await FilePicker.platform.saveFile(
      dialogTitle: 'Save favourites',
      fileName: fileName,
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (outputPath == null || outputPath.isEmpty) return null;
    final finalPath = outputPath.toLowerCase().endsWith('.json')
        ? outputPath
        : '$outputPath.json';
    final output = File(finalPath);
    await output.writeAsString(data, flush: true);
    return output.path;
  }

  Future<FavouritesBundle?> pickAndReadFile() async {
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: 'Choose a favourites file',
      type: FileType.custom,
      allowedExtensions: ['json'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.first;
    String content;
    if (file.bytes != null) {
      content = utf8.decode(file.bytes!);
    } else if (file.path != null) {
      content = await File(file.path!).readAsString();
    } else {
      throw const FormatException('Could not read the selected file');
    }
    final decoded = json.decode(content);
    return FavouritesBundle.fromJson(decoded);
  }

  Future<FavouritesBundle?> fetchFromUsername(String username) async {
    final name = username.trim();
    if (name.isEmpty) return null;
    final profile = await _auth.fetchUserByName(name);
    if (profile == null) return null;
    return FavouritesBundle.fromProfile(profile, source: name);
  }

  /// Fills in missing ids, names, and images from AniList so imported files
  /// from other services (with only names or partial ids) can be used.
  Future<FavouritesBundle> enrichBundle(
    FavouritesBundle bundle, {
    void Function(String label, int done, int total)? onProgress,
  }) async {
    final groups = <String, List<FavTransferEntry>>{
      'anime': bundle.anime,
      'manga': bundle.manga,
      'character': bundle.characters,
      'staff': bundle.staff,
      'studio': bundle.studios,
    };
    final all = groups.values.expand((e) => e).toList();
    var done = 0;
    for (final entry in groups.entries) {
      final kind = entry.key;
      for (final item in entry.value) {
        onProgress?.call(item.name, done, all.length);
        final needsFetch = item.id == null ||
            item.name.trim().isEmpty ||
            item.image == null ||
            item.image!.isEmpty;
        if (needsFetch) {
          final details = await _auth.fetchFavouriteEntity(
            kind: kind,
            id: item.id,
            search: item.id == null ? item.name : null,
          );
          if (details != null) {
            item.id ??= details['id'] as int?;
            if (item.name.trim().isEmpty) {
              item.name = (details['name'] as String?) ?? '';
            }
            item.image ??= details['image'] as String?;
          }
        }
        done++;
      }
    }
    onProgress?.call('done', done, all.length);
    return bundle;
  }

  /// Adds every entry of [bundle] to the signed-in AniList account as a
  /// favourite. Existing favourites are kept and never removed.
  Future<FavouritesApplyResult> applyToCurrentProfile(
    FavouritesBundle bundle, {
    void Function(String label, int done, int total)? onProgress,
  }) async {
    final result = FavouritesApplyResult();
    if (!_auth.isLoggedIn.value) return result;
    final existing = _auth.profileData.value.favourites;
    final existingIds = <String, Set<int>>{
      'anime': {
        for (final e in existing?.anime ?? <FavouriteMedia>[])
          if (int.tryParse(e.id ?? '') != null) int.parse(e.id!),
      },
      'manga': {
        for (final e in existing?.manga ?? <FavouriteMedia>[])
          if (int.tryParse(e.id ?? '') != null) int.parse(e.id!),
      },
      'character': {
        for (final e in existing?.characters ?? <FavouriteCharacter>[])
          if (int.tryParse(e.id ?? '') != null) int.parse(e.id!),
      },
      'staff': {
        for (final e in existing?.staff ?? <FavouriteStaff>[])
          if (int.tryParse(e.id ?? '') != null) int.parse(e.id!),
      },
      'studio': {
        for (final e in existing?.studios ?? <FavouriteStudio>[])
          if (int.tryParse(e.id ?? '') != null) int.parse(e.id!),
      },
    };

    final groups = <String, List<FavTransferEntry>>{
      'anime': bundle.anime,
      'manga': bundle.manga,
      'character': bundle.characters,
      'staff': bundle.staff,
      'studio': bundle.studios,
    };
    final all = groups.values.expand((e) => e).toList();
    var done = 0;
    for (final group in groups.entries) {
      final kind = group.key;
      for (final item in group.value) {
        onProgress?.call(item.name, done, all.length);
        var id = item.id;
        if (id == null || id <= 0) {
          final details = await _auth.fetchFavouriteEntity(
            kind: kind,
            search: item.name,
          );
          id = details?['id'] as int?;
        }
        if (id == null || id <= 0) {
          result.notFound++;
          done++;
          continue;
        }
        final ids = existingIds[kind]!;
        if (ids.contains(id)) {
          result.alreadyFavourited++;
          done++;
          continue;
        }
        final ok = await _auth.toggleFavourite(
          animeId: kind == 'anime' ? id : null,
          mangaId: kind == 'manga' ? id : null,
          characterId: kind == 'character' ? id : null,
          staffId: kind == 'staff' ? id : null,
          studioId: kind == 'studio' ? id : null,
        );
        if (ok) {
          ids.add(id);
          result.applied++;
        } else {
          result.failed++;
        }
        done++;
      }
    }
    onProgress?.call('done', done, all.length);
    return result;
  }
}
