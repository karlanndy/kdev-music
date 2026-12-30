import 'package:path/path.dart' as p;

const supportedAudioExtensions = {
  'mp3', 'm4a', 'aac', 'wav', 'flac', 'ogg', 'opus', 'wma',
};

const supportedVideoExtensions = {
  'mp4', 'mkv', 'webm', 'mov', 'avi',
};

const allSupportedExtensions = [
  'mp3', 'm4a', 'aac', 'wav', 'flac', 'ogg', 'opus', 'wma',
  'mp4', 'mkv', 'webm', 'mov', 'avi',
];

class MediaItem {
  const MediaItem({
    required this.id,
    required this.title,
    required this.path,
    required this.format,
    required this.isVideo,
    required this.sourceLabel,
    this.durationMs = 0,
    this.isFavorite = false,
    required this.addedAtMs,
    this.thumbnailUrl,
  });

  final String id;
  final String title;
  final String path;
  final String format; // ej: MP3, FLAC, MP4, MKV
  final bool isVideo;
  final String sourceLabel; // ej: "En este dispositivo", "720p", "YouTube"
  final int durationMs;
  final bool isFavorite;
  final int addedAtMs;
  final String? thumbnailUrl;

  String get subtitle => '$format · $sourceLabel';

  static bool isVideoPath(String filePath) {
    final ext = p.extension(filePath).replaceFirst('.', '').toLowerCase();
    return supportedVideoExtensions.contains(ext);
  }

  MediaItem copyWith({
    String? title,
    int? durationMs,
    bool? isFavorite,
    String? sourceLabel,
    String? thumbnailUrl,
  }) {
    return MediaItem(
      id: id,
      title: title ?? this.title,
      path: path,
      format: format,
      isVideo: isVideo,
      sourceLabel: sourceLabel ?? this.sourceLabel,
      durationMs: durationMs ?? this.durationMs,
      isFavorite: isFavorite ?? this.isFavorite,
      addedAtMs: addedAtMs,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'path': path,
        'format': format,
        'is_video': isVideo ? 1 : 0,
        'source_label': sourceLabel,
        'duration_ms': durationMs,
        'is_favorite': isFavorite ? 1 : 0,
        'added_at_ms': addedAtMs,
        'thumbnail_url': thumbnailUrl,
      };

  factory MediaItem.fromMap(Map<String, Object?> map) => MediaItem(
        id: map['id'] as String,
        title: map['title'] as String,
        path: map['path'] as String,
        format: map['format'] as String,
        isVideo: (map['is_video'] as int? ?? 0) == 1,
        sourceLabel: map['source_label'] as String? ?? 'En este dispositivo',
        durationMs: map['duration_ms'] as int? ?? 0,
        isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
        addedAtMs: map['added_at_ms'] as int? ?? 0,
        thumbnailUrl: map['thumbnail_url'] as String?,
      );
}
