import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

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

  factory YouTubeVideoInfo.fromJson(Map<String, dynamic> json) =>
      YouTubeVideoInfo(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? 'Sin título',
        uploader: json['uploader'] as String? ?? 'YouTube',
        durationSeconds: (json['duration'] as num?)?.toInt() ?? 0,
        thumbnail: json['thumbnail'] as String? ?? '',
        webpageUrl: json['webpageUrl'] as String? ?? '',
      );
}

class DownloadProgress {
  const DownloadProgress({
    required this.status,
    required this.stage,
    required this.progress,
    this.error,
    this.localPath,
  });

  final String status; // running | completed | error
  final String stage;
  final double progress; // 0..100
  final String? error;
  final String? localPath;
}

class YouTubeService {
  YouTubeService({this.baseUrl = 'http://127.0.0.1:4789'});

  String baseUrl;

  Future<YouTubeVideoInfo> fetchInfo(String url) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/api/info'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'url': url.trim()}),
        )
        .timeout(const Duration(seconds: 30));

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode != 200) {
      throw Exception(data['error'] ?? 'Error al analizar el enlace.');
    }
    return YouTubeVideoInfo.fromJson(data);
  }

  Stream<DownloadProgress> download({
    required YouTubeVideoInfo info,
    required String format, // 'mp3' | 'mp4'
    required String quality, // '128','192','320' | '720','480','360'
  }) async* {
    yield const DownloadProgress(
      status: 'running',
      stage: 'Conectando con el servicio local...',
      progress: 2,
    );

    final startRes = await http.post(
      Uri.parse('$baseUrl/api/download'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'url': info.webpageUrl,
        'format': format,
        'quality': quality,
        'title': info.title,
      }),
    );

    final startData = jsonDecode(startRes.body) as Map<String, dynamic>;
    if (startRes.statusCode != 200) {
      yield DownloadProgress(
        status: 'error',
        stage: 'Error',
        progress: 0,
        error: startData['error']?.toString() ?? 'No se pudo iniciar la descarga.',
      );
      return;
    }

    final jobId = startData['jobId'] as String;

    while (true) {
      await Future<void>.delayed(const Duration(milliseconds: 650));
      final pollRes = await http.get(Uri.parse('$baseUrl/api/progress/$jobId'));
      final pollData = jsonDecode(pollRes.body) as Map<String, dynamic>;
      final status = pollData['status'] as String? ?? 'running';
      final stage = pollData['stage'] as String? ?? 'Procesando...';
      final progress = (pollData['progress'] as num?)?.toDouble() ?? 0;

      if (status == 'error') {
        yield DownloadProgress(
          status: 'error',
          stage: 'Error',
          progress: progress,
          error: pollData['error']?.toString() ?? 'Error en la descarga.',
        );
        return;
      }

      if (status == 'completed') {
        yield const DownloadProgress(
          status: 'running',
          stage: 'Guardando en tu biblioteca...',
          progress: 98,
        );

        final docsDir = await getApplicationDocumentsDirectory();
        final targetDir = Directory(p.join(docsDir.path, 'KDEV_Music'));
        if (!await targetDir.exists()) {
          await targetDir.create(recursive: true);
        }
        final fileName =
            pollData['fileName'] as String? ?? '${info.id}.$format';
        final targetPath = p.join(
          targetDir.path,
          '${DateTime.now().millisecondsSinceEpoch}_$fileName',
        );

        final fileRes = await http.get(Uri.parse('$baseUrl/api/file/$jobId'));
        if (fileRes.statusCode != 200) {
          yield const DownloadProgress(
            status: 'error',
            stage: 'Error',
            progress: 98,
            error: 'No se pudo transferir el archivo descargado.',
          );
          return;
        }
        await File(targetPath).writeAsBytes(fileRes.bodyBytes);

        yield DownloadProgress(
          status: 'completed',
          stage: '¡Listo!',
          progress: 100,
          localPath: targetPath,
        );
        return;
      }

      yield DownloadProgress(
        status: 'running',
        stage: stage,
        progress: progress,
      );
    }
  }
}
