import 'dart:async';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

class YouTubeVideoInfo {
  const YouTubeVideoInfo({
    required this.id,
    required this.title,
    required this.uploader,
    required this.durationSeconds,
    required this.thumbnail,
    required this.webpageUrl,
  });

  final String id;
  final String title;
  final String uploader;
  final int durationSeconds;
  final String thumbnail;
  final String webpageUrl;
}

class DownloadProgress {
  const DownloadProgress({
    required this.status,
    required this.stage,
    required this.progress,
    this.error,
    this.localPath,
    this.actualFormat,
  });

  final String status; // running | completed | error
  final String stage;
  final double progress; // 0..100
  final String? error;
  final String? localPath;
  final String? actualFormat;
}

/// Servicio 100% autónomo en el dispositivo (iOS, Android y Windows) usando
/// `youtube_explode_dart`, sin necesidad de servidor en PC.
class YouTubeService {
  String _sanitize(String name) {
    final cleaned = name.replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '').trim();
    if (cleaned.isEmpty) return 'kdev_media';
    return cleaned.length > 90 ? cleaned.substring(0, 90) : cleaned;
  }

  Future<YouTubeVideoInfo> fetchInfo(String url) async {
    final yt = YoutubeExplode();
    try {
      final video = await yt.videos
          .get(url.trim())
          .timeout(const Duration(seconds: 25));
      return YouTubeVideoInfo(
        id: video.id.value,
        title: video.title,
        uploader: video.author,
        durationSeconds: video.duration?.inSeconds ?? 0,
        thumbnail: video.thumbnails.highResUrl,
        webpageUrl: video.url,
      );
    } on TimeoutException {
      throw Exception('Tiempo de espera agotado al consultar YouTube. Revisa tu conexión.');
    } catch (e) {
      throw Exception('No se pudo analizar el enlace de YouTube: $e');
    } finally {
      yt.close();
    }
  }

  Stream<DownloadProgress> download({
    required YouTubeVideoInfo info,
    required String format, // 'mp3' (audio) | 'mp4' (video)
    required String quality, // '128','192','320' | '720','480','360'
  }) async* {
    final yt = YoutubeExplode();
    IOSink? sink;
    try {
      yield const DownloadProgress(
        status: 'running',
        stage: 'Obteniendo flujos de YouTube...',
        progress: 4,
      );

      final manifest = await yt.videos.streamsClient
          .getManifest(
            info.id,
            ytClients: [
              YoutubeApiClient.ios,
              YoutubeApiClient.androidVr,
              YoutubeApiClient.mweb,
              YoutubeApiClient.tv,
            ],
          )
          .timeout(const Duration(seconds: 30));

      StreamInfo selectedStream;
      String ext;

      if (format == 'mp4') {
        final muxed = manifest.muxed.toList();
        if (muxed.isEmpty) {
          throw Exception('No se encontró un flujo de video MP4 compatible.');
        }
        final targetHeight = int.tryParse(quality) ?? 720;
        muxed.sort((a, b) =>
            (a.videoResolution.height - targetHeight).abs().compareTo(
                  (b.videoResolution.height - targetHeight).abs(),
                ));
        selectedStream = muxed.first;
        ext = 'mp4';
      } else {
        final audios = manifest.audioOnly.toList();
        if (audios.isEmpty) {
          throw Exception('No se encontró un flujo de audio disponible.');
        }
        // Preferir M4A/MP4 (compatible nativamente en iOS, Android y Windows)
        final m4aList = audios
            .where((a) => a.container.name.toLowerCase() == 'mp4')
            .toList();
        final pool = m4aList.isNotEmpty ? m4aList : audios;
        final targetKbps = int.tryParse(quality) ?? 192;
        pool.sort((a, b) =>
            (a.bitrate.kiloBitsPerSecond - targetKbps).abs().compareTo(
                  (b.bitrate.kiloBitsPerSecond - targetKbps).abs(),
                ));
        selectedStream = pool.first;
        ext = selectedStream.container.name.toLowerCase() == 'mp4'
            ? 'm4a'
            : selectedStream.container.name.toLowerCase();
      }

      final docsDir = await getApplicationDocumentsDirectory();
      final targetDir = Directory(p.join(docsDir.path, 'KDEV_Music'));
      if (!await targetDir.exists()) {
        await targetDir.create(recursive: true);
      }

      final safeTitle = _sanitize(info.title);
      final targetPath = p.join(
        targetDir.path,
        '${DateTime.now().millisecondsSinceEpoch}_$safeTitle.$ext',
      );

      final file = File(targetPath);
      sink = file.openWrite();

      final totalBytes = selectedStream.size.totalBytes;
      var receivedBytes = 0;
      var lastEmitPct = -1;

      yield DownloadProgress(
        status: 'running',
        stage: format == 'mp4'
            ? 'Descargando video MP4 (${quality}p)...'
            : 'Descargando audio (${quality} kbps)...',
        progress: 8,
      );

      final byteStream = yt.videos.streamsClient.get(selectedStream);
      await for (final chunk in byteStream) {
        sink.add(chunk);
        receivedBytes += chunk.length;
        if (totalBytes > 0) {
          final pct = ((receivedBytes / totalBytes) * 90 + 8).clamp(8.0, 98.0);
          final rounded = pct.round();
          if (rounded != lastEmitPct) {
            lastEmitPct = rounded;
            yield DownloadProgress(
              status: 'running',
              stage: format == 'mp4'
                  ? 'Descargando video MP4...'
                  : 'Descargando audio...',
              progress: pct,
            );
          }
        }
      }

      await sink.flush();
      await sink.close();
      sink = null;

      yield DownloadProgress(
        status: 'completed',
        stage: '¡Descarga completada!',
        progress: 100,
        localPath: targetPath,
        actualFormat: ext.toUpperCase(),
      );
    } catch (e) {
      yield DownloadProgress(
        status: 'error',
        stage: 'Error',
        progress: 0,
        error: e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      await sink?.close();
      yt.close();
    }
  }
}
