import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/media_item.dart';
import '../models/playlist_model.dart';
import 'database_service.dart';

class LibraryController extends ChangeNotifier {
  LibraryController._();
  static final LibraryController instance = LibraryController._();

  final _db = DatabaseService.instance;

  List<MediaItem> _items = [];
  List<PlaylistModel> _playlists = [];
  bool _loading = false;

  List<MediaItem> get items => List.unmodifiable(_items);
  List<PlaylistModel> get playlists => List.unmodifiable(_playlists);
  bool get loading => _loading;

  List<MediaItem> get favorites =>
      _items.where((e) => e.isFavorite).toList(growable: false);
  List<MediaItem> get videos =>
      _items.where((e) => e.isVideo).toList(growable: false);

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _items = await _db.getAllMedia();
    _playlists = await _db.getPlaylists();
    _loading = false;
    notifyListeners();
  }

  Future<int> importFromDevice() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: allSupportedExtensions,
    );
    if (result == null || result.files.isEmpty) return 0;

    final docsDir = await getApplicationDocumentsDirectory();
    final targetDir = Directory(p.join(docsDir.path, 'KDEV_Music'));
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    var added = 0;
    for (final file in result.files) {
      final sourcePath = file.path;
      if (sourcePath == null) continue;
      final sourceFile = File(sourcePath);
      if (!await sourceFile.exists()) continue;

      final ext = p.extension(sourcePath).replaceFirst('.', '').toUpperCase();
      final now = DateTime.now().millisecondsSinceEpoch + added;

      // Copiar al almacenamiento permanente de la app (esencial en iOS donde FilePicker usa /tmp)
      String finalPath = sourcePath;
      try {
        final safeName = '${now}_${p.basename(sourcePath)}';
        final copied = await sourceFile.copy(p.join(targetDir.path, safeName));
        finalPath = copied.path;
      } catch (_) {
        finalPath = sourcePath;
      }

      final item = MediaItem(
        id: 'media_$now',
        title: p.basenameWithoutExtension(sourcePath),
        path: finalPath,
        format: ext.isEmpty ? 'AUDIO' : ext,
        isVideo: MediaItem.isVideoPath(finalPath),
        sourceLabel: 'En este dispositivo',
        addedAtMs: now,
      );
      await _db.upsertMedia(item);
      added++;
    }
    await load();
    return added;
  }

  Future<MediaItem> addDownloadedMedia({
    required String title,
    required String path,
    required String format,
    required bool isVideo,
    required String sourceLabel,
    int durationMs = 0,
    String? thumbnailUrl,
    String? playlistId,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final item = MediaItem(
      id: 'yt_$now',
      title: title,
      path: path,
      format: format.toUpperCase(),
      isVideo: isVideo,
      sourceLabel: sourceLabel,
      durationMs: durationMs,
      addedAtMs: now,
      thumbnailUrl: thumbnailUrl,
    );
    await _db.upsertMedia(item);
    if (playlistId != null && playlistId.isNotEmpty) {
      await _db.addMediaToPlaylist(playlistId, item.id);
    }
    await load();
    return item;
  }

  Future<void> toggleFavorite(MediaItem item) async {
    await _db.setFavorite(item.id, !item.isFavorite);
    await load();
  }

  Future<void> deleteMedia(String id) async {
    final target = _items.where((e) => e.id == id).firstOrNull;
    if (target != null) {
      try {
        final sidecar = File('${target.path}.audio.m4a');
        if (await sidecar.exists()) await sidecar.delete();
      } catch (_) {}
    }
    await _db.deleteMedia(id);
    await load();
  }

  Future<PlaylistModel> createPlaylist(String name) async {
    final pl = await _db.createPlaylist(name);
    await load();
    return pl;
  }

  Future<void> renamePlaylist(String id, String name) async {
    await _db.renamePlaylist(id, name);
    await load();
  }

  Future<void> deletePlaylist(String id) async {
    await _db.deletePlaylist(id);
    await load();
  }

  Future<void> addToPlaylist(String playlistId, String mediaId) async {
    await _db.addMediaToPlaylist(playlistId, mediaId);
    await load();
  }

  Future<void> removeFromPlaylist(String playlistId, String mediaId) async {
    await _db.removeMediaFromPlaylist(playlistId, mediaId);
    await load();
  }

  List<MediaItem> itemsForPlaylist(PlaylistModel playlist) {
    final byId = {for (final item in _items) item.id: item};
    return [
      for (final id in playlist.itemIds)
        if (byId.containsKey(id)) byId[id]!,
    ];
  }
}
