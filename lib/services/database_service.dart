import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';
import '../models/media_item.dart';
import '../models/playlist_model.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    final dir = await getApplicationSupportDirectory();
    final dbPath = p.join(dir.path, 'kdev_music.db');
    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE media_items (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            path TEXT NOT NULL UNIQUE,
            format TEXT NOT NULL,
            is_video INTEGER NOT NULL DEFAULT 0,
            source_label TEXT NOT NULL,
            duration_ms INTEGER NOT NULL DEFAULT 0,
            is_favorite INTEGER NOT NULL DEFAULT 0,
            added_at_ms INTEGER NOT NULL,
            thumbnail_url TEXT
          )
        ''');
        await database.execute('''
          CREATE TABLE playlists (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            created_at_ms INTEGER NOT NULL
          )
        ''');
        await database.execute('''
          CREATE TABLE playlist_items (
            playlist_id TEXT NOT NULL,
            media_id TEXT NOT NULL,
            position INTEGER NOT NULL DEFAULT 0,
            PRIMARY KEY (playlist_id, media_id)
          )
        ''');
      },
    );
    return _db!;
  }

  Future<List<MediaItem>> getAllMedia() async {
    final database = await db;
    final rows = await database.query('media_items', orderBy: 'added_at_ms DESC');
    return rows.map(MediaItem.fromMap).toList();
  }

  Future<void> upsertMedia(MediaItem item) async {
    final database = await db;
    await database.insert(
      'media_items',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteMedia(String id) async {
    final database = await db;
    await database.delete('playlist_items', where: 'media_id = ?', whereArgs: [id]);
    await database.delete('media_items', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> setFavorite(String id, bool isFavorite) async {
    final database = await db;
    await database.update(
      'media_items',
      {'is_favorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateDuration(String id, int durationMs) async {
    final database = await db;
    await database.update(
      'media_items',
      {'duration_ms': durationMs},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<PlaylistModel>> getPlaylists() async {
    final database = await db;
    final rows = await database.query('playlists', orderBy: 'created_at_ms DESC');
    final result = <PlaylistModel>[];
    for (final row in rows) {
      final id = row['id'] as String;
      final itemRows = await database.query(
        'playlist_items',
        where: 'playlist_id = ?',
        whereArgs: [id],
        orderBy: 'position ASC',
      );
      result.add(
        PlaylistModel(
          id: id,
          name: row['name'] as String,
          createdAtMs: row['created_at_ms'] as int,
          itemIds: itemRows.map((e) => e['media_id'] as String).toList(),
        ),
      );
    }
    return result;
  }

  Future<PlaylistModel> createPlaylist(String name) async {
    final database = await db;
    final now = DateTime.now().millisecondsSinceEpoch;
    final playlist = PlaylistModel(
      id: 'pl_$now',
      name: name.trim(),
      createdAtMs: now,
    );
    await database.insert('playlists', {
      'id': playlist.id,
      'name': playlist.name,
      'created_at_ms': playlist.createdAtMs,
    });
    return playlist;
  }

  Future<void> renamePlaylist(String id, String newName) async {
    final database = await db;
    await database.update(
      'playlists',
      {'name': newName.trim()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deletePlaylist(String id) async {
    final database = await db;
    await database.delete('playlist_items', where: 'playlist_id = ?', whereArgs: [id]);
    await database.delete('playlists', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> addMediaToPlaylist(String playlistId, String mediaId) async {
    final database = await db;
    final count = Sqflite.firstIntValue(
          await database.rawQuery(
            'SELECT COUNT(*) FROM playlist_items WHERE playlist_id = ?',
            [playlistId],
          ),
        ) ??
        0;
    await database.insert(
      'playlist_items',
      {'playlist_id': playlistId, 'media_id': mediaId, 'position': count},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removeMediaFromPlaylist(String playlistId, String mediaId) async {
    final database = await db;
    await database.delete(
      'playlist_items',
      where: 'playlist_id = ? AND media_id = ?',
      whereArgs: [playlistId, mediaId],
    );
  }
}
