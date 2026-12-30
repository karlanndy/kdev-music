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

class _InnerTubeClient {
  const _InnerTubeClient({
    required this.clientName,
    required this.clientVersion,
    required this.clientId,
    required this.userAgent,
    required this.deviceMake,
    required this.deviceModel,
    required this.osName,
    required this.osVersion,
  });

  final String clientName;
  final String clientVersion;
  final String clientId;
  final String userAgent;
  final String deviceMake;
  final String deviceModel;
  final String osName;
  final String osVersion;
}

class _StreamEntry {
  const _StreamEntry({
    required this.itag,
    required this.url,
    required this.mimeType,
    required this.bitrate,
    required this.contentLength,
    this.height,
  });

  final int itag;
  final String url;
  final String mimeType;
  final int bitrate;
  final int contentLength;
  final int? height;

  bool get isAudio => mimeType.startsWith('audio/');
  bool get isAudioMp4 => mimeType.startsWith('audio/mp4');
  bool get isVideoMp4 => mimeType.startsWith('video/mp4');
}

class _PlayerResult {
  const _PlayerResult({
    required this.client,
    required this.json,
  });

  final _InnerTubeClient client;
  final Map<String, dynamic> json;
}

/// Servicio 100% autónomo en el dispositivo (iOS, Android y Windows) que usa
/// directamente InnerTube (`IOS_PRODUCER` con respaldo `VISIONOS`), sin PO
/// tokens, sin desafíos JS y sin servidor en PC.
class YouTubeService {
  static const _playerEndpoint =
      'https://www.youtube.com/youtubei/v1/player?prettyPrint=false';
  static const _swDataEndpoint = 'https://www.youtube.com/sw.js_data';
  static const _chunkSize = 512 * 1024; // 512 KB

  static String? _cachedVisitorData;
  static String? _cachedCookies;
  static final Map<String, ({_PlayerResult result, DateTime fetchedAt})>
      _playerCache = {};

  static const _clients = <_InnerTubeClient>[
    _InnerTubeClient(
      clientName: 'IOS_PRODUCER',
      clientVersion: '0.147.945',
      clientId: '92',
      userAgent:
          'com.google.ios.youtubeproducer/0.147.945 (iPhone16,2; U; CPU iOS 18_3_2 like Mac OS X;)',
      deviceMake: 'Apple',
      deviceModel: 'iPhone16,2',
      osName: 'iPhone',
      osVersion: '18.3.2.22D82',
    ),
    _InnerTubeClient(
      clientName: 'VISIONOS',
      clientVersion: '1.02',
      clientId: '101',
      userAgent:
          'Mozilla/5.0 (Macintosh; Intel Mac OS X 15_7_3) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.0 Safari/605.1.15',
      deviceMake: 'Apple',
      deviceModel: 'RealityDevice17,1',
      osName: 'visionOS',
      osVersion: '26.5.23O471',
    ),
  ];

  static final _rawIdRegex = RegExp(r'^[a-zA-Z0-9_-]{11}$');

  static String? extractVideoId(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;
    if (_rawIdRegex.hasMatch(trimmed)) return trimmed;

    final uri = Uri.tryParse(trimmed);
    if (uri == null) return null;

    final host = uri.host.toLowerCase();
    if (host == 'youtu.be' || host.endsWith('.youtu.be')) {
      final seg = uri.pathSegments.where((s) => s.trim().isNotEmpty).firstOrNull;
      if (seg != null && _rawIdRegex.hasMatch(seg)) return seg;
    }

    if (host.contains('youtube.com') || host.contains('youtube-nocookie.com')) {
      final v = uri.queryParameters['v'];
      if (v != null && _rawIdRegex.hasMatch(v)) return v;

      final segments = uri.pathSegments;
      if (segments.length >= 2 &&
          const {'shorts', 'embed', 'live', 'v'}.contains(segments[0])) {
        final candidate = segments[1];
        if (_rawIdRegex.hasMatch(candidate)) return candidate;
      }
    }

    return null;
  }

  String _sanitize(String name) {
    final cleaned = name.replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '').trim();
    if (cleaned.isEmpty) return 'kdev_media';
    return cleaned.length > 90 ? cleaned.substring(0, 90) : cleaned;
  }

  Future<void> _ensureSession(
    http.Client httpClient, {
    String? videoId,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh &&
        _cachedVisitorData != null &&
        _cachedVisitorData!.isNotEmpty) {
      return;
    }

    // 1. Intentar obtener visitorData + cookies desde /sw.js_data
    try {
      final swRes = await httpClient
          .get(
            Uri.parse(_swDataEndpoint),
            headers: {
              'User-Agent': _clients.first.userAgent,
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 12));
      if (swRes.statusCode == 200) {
        final rawCookie = swRes.headers['set-cookie'];
        if (rawCookie != null && rawCookie.isNotEmpty) {
          _cachedCookies = rawCookie
              .split(RegExp(r',(?=\s*[^;=]+=)'))
              .map((c) => c.split(';').first.trim())
              .where((c) => c.contains('='))
              .join('; ');
        }
        var txt = swRes.body;
        if (txt.startsWith(")]}'")) txt = txt.substring(4);
        final decoded = jsonDecode(txt);
        if (decoded is List && decoded.isNotEmpty) {
          final vd = decoded[0]?[2]?[0]?[0]?[13]?.toString();
          if (vd != null && vd.isNotEmpty) {
            _cachedVisitorData = vd;
            return;
          }
        }
      }
    } catch (_) {}

    // 2. Respaldo: extraer VISITOR_DATA desde la página del video
    if (videoId != null) {
      try {
        final wpRes = await httpClient
            .get(
              Uri.parse(
                'https://www.youtube.com/watch?v=$videoId&bpctr=9999999999&has_verified=1',
              ),
              headers: {
                'User-Agent': _clients.last.userAgent,
                'Accept-Language': 'es-MX,es;q=0.9,en;q=0.8',
              },
            )
            .timeout(const Duration(seconds: 12));
        if (wpRes.statusCode == 200) {
          final rawCookie = wpRes.headers['set-cookie'];
          if (rawCookie != null && rawCookie.isNotEmpty) {
            _cachedCookies = rawCookie
                .split(RegExp(r',(?=\s*[^;=]+=)'))
                .map((c) => c.split(';').first.trim())
                .where((c) => c.contains('='))
                .join('; ');
          }
          final match = RegExp(r'"VISITOR_DATA":"([^"]+)"').firstMatch(wpRes.body);
          if (match != null) {
            _cachedVisitorData = match.group(1);
          }
        }
      } catch (_) {}
    }
  }

  Future<_PlayerResult> _fetchPlayerJson(
    http.Client httpClient,
    String videoId, {
    bool useCache = true,
  }) async {
    if (useCache) {
      final cached = _playerCache[videoId];
      if (cached != null &&
          DateTime.now().difference(cached.fetchedAt) <
              const Duration(minutes: 5)) {
        return cached.result;
      }
    }

    String? lastError;
    var hitBotCheck = false;

    for (var pass = 0; pass < 2; pass++) {
      await _ensureSession(
        httpClient,
        videoId: videoId,
        forceRefresh: pass > 0,
      );

      for (final client in _clients) {
        try {
          final vd = _cachedVisitorData;
          final cookies = _cachedCookies;
          final response = await httpClient
              .post(
                Uri.parse(_playerEndpoint),
                headers: {
                  'Content-Type': 'application/json',
                  'User-Agent': client.userAgent,
                  'X-Youtube-Client-Name': client.clientId,
                  'X-Youtube-Client-Version': client.clientVersion,
                  'Origin': 'https://www.youtube.com',
                  if (vd != null && vd.isNotEmpty) 'X-Goog-Visitor-Id': vd,
                  if (cookies != null && cookies.isNotEmpty) 'Cookie': cookies,
                },
                body: jsonEncode({
                  'videoId': videoId,
                  'contentCheckOk': true,
                  'racyCheckOk': true,
                  'context': {
                    'client': {
                      'clientName': client.clientName,
                      'clientVersion': client.clientVersion,
                      'deviceMake': client.deviceMake,
                      'deviceModel': client.deviceModel,
                      'userAgent': client.userAgent,
                      'osName': client.osName,
                      'osVersion': client.osVersion,
                      'hl': 'es',
                      if (vd != null && vd.isNotEmpty) 'visitorData': vd,
                    },
                  },
                }),
              )
              .timeout(const Duration(seconds: 25));

          if (response.statusCode != 200) {
            lastError =
                'YouTube respondió HTTP ${response.statusCode} (${client.clientName}).';
            continue;
          }

          final json = jsonDecode(response.body) as Map<String, dynamic>;
          final playability = json['playabilityStatus'] as Map<String, dynamic>?;
          final status = playability?['status'] as String?;
          final streamingData = json['streamingData'] as Map<String, dynamic>?;
          final adaptive = (streamingData?['adaptiveFormats'] as List?) ?? const [];
          final formats = (streamingData?['formats'] as List?) ?? const [];

          if (status == 'OK' && (adaptive.isNotEmpty || formats.isNotEmpty)) {
            final res = _PlayerResult(client: client, json: json);
            _playerCache[videoId] = (result: res, fetchedAt: DateTime.now());
            return res;
          }

          final reason = (playability?['reason'] as String?)?.trim() ?? '';
          if (status == 'LOGIN_REQUIRED' ||
              reason.toLowerCase().contains('bot')) {
            hitBotCheck = true;
          }
          lastError = reason.isNotEmpty
              ? reason
              : 'Video no disponible con ${client.clientName} (estado: ${status ?? 'desconocido'}).';
        } on TimeoutException {
          lastError = 'Tiempo de espera agotado al consultar YouTube.';
        } catch (e) {
          lastError = 'Error al consultar YouTube: $e';
        }
      }

      if (!hitBotCheck) break;
      _cachedVisitorData = null;
      _cachedCookies = null;
    }

    if (hitBotCheck) {
      throw Exception(
        'YouTube pidió verificación de red en esta conexión ("Sign in to confirm you\'re not a bot"). '
        'Prueba cambiar entre Wi-Fi y datos móviles (o desactivar VPN) e inténtalo de nuevo.',
      );
    }

    throw Exception(lastError ?? 'No se pudo obtener el video de YouTube.');
  }

  List<_StreamEntry> _parseStreams(Map<String, dynamic> playerJson) {
    final streamingData = playerJson['streamingData'] as Map<String, dynamic>?;
    final rawLists = <List<dynamic>>[
      (streamingData?['adaptiveFormats'] as List?) ?? const [],
      (streamingData?['formats'] as List?) ?? const [],
    ];

    final entries = <_StreamEntry>[];
    for (final list in rawLists) {
      for (final raw in list) {
        if (raw is! Map<String, dynamic>) continue;
        final url = (raw['url'] as String?)?.trim() ?? '';
        if (url.isEmpty) continue;
        final mimeType = (raw['mimeType'] as String?)?.trim() ?? '';
        final itag = (raw['itag'] as num?)?.toInt() ?? 0;
        final bitrate = (raw['bitrate'] as num?)?.toInt() ?? 0;
        final contentLength =
            int.tryParse(raw['contentLength']?.toString() ?? '') ?? 0;
        final height = (raw['height'] as num?)?.toInt();
        entries.add(
          _StreamEntry(
            itag: itag,
            url: url,
            mimeType: mimeType,
            bitrate: bitrate,
            contentLength: contentLength,
            height: height,
          ),
        );
      }
    }
    return entries;
  }

  Future<YouTubeVideoInfo> fetchInfo(String url) async {
    final videoId = extractVideoId(url);
    if (videoId == null) {
      throw Exception('Enlace de YouTube no válido. Verifica la URL.');
    }

    final httpClient = http.Client();
    try {
      final result = await _fetchPlayerJson(httpClient, videoId);
      final details = result.json['videoDetails'] as Map<String, dynamic>?;
      final title = (details?['title'] as String?)?.trim();
      final author = (details?['author'] as String?)?.trim();
      final durationSeconds =
          int.tryParse(details?['lengthSeconds']?.toString() ?? '') ?? 0;

      String thumbnail = 'https://i.ytimg.com/vi/$videoId/hqdefault.jpg';
      final thumbList = (details?['thumbnail'] as Map<String, dynamic>?)?['thumbnails'];
      if (thumbList is List && thumbList.isNotEmpty) {
        final last = thumbList.last;
        if (last is Map<String, dynamic>) {
          final candidate = (last['url'] as String?)?.trim() ?? '';
          if (candidate.isNotEmpty) thumbnail = candidate;
        }
      }

      return YouTubeVideoInfo(
        id: videoId,
        title: (title != null && title.isNotEmpty) ? title : 'Video de YouTube',
        uploader: (author != null && author.isNotEmpty) ? author : 'YouTube',
        durationSeconds: durationSeconds,
        thumbnail: thumbnail,
        webpageUrl: 'https://www.youtube.com/watch?v=$videoId',
      );
    } finally {
      httpClient.close();
    }
  }

  Future<void> _downloadToFile({
    required http.Client httpClient,
    required String streamUrl,
    required String userAgent,
    required File targetFile,
    required int contentLength,
    required void Function(double fraction) onProgress,
  }) async {
    IOSink? sink;
    try {
      sink = targetFile.openWrite();
      var totalBytes = contentLength;
      var offset = 0;

      while (totalBytes <= 0 || offset < totalBytes) {
        final end = totalBytes > 0
            ? (offset + _chunkSize - 1).clamp(offset, totalBytes - 1)
            : offset + _chunkSize - 1;

        http.Response? response;
        Object? lastChunkErr;

        for (var attempt = 0; attempt < 3; attempt++) {
          try {
            response = await httpClient
                .get(
                  Uri.parse(streamUrl),
                  headers: {
                    'User-Agent': userAgent,
                    'Range': 'bytes=$offset-$end',
                  },
                )
                .timeout(const Duration(seconds: 30));
            if (response.statusCode == 206 || response.statusCode == 200) {
              break;
            }
            lastChunkErr = Exception(
              'YouTube rechazó la descarga (HTTP ${response.statusCode}).',
            );
            if (response.statusCode == 403 || response.statusCode == 404) {
              break;
            }
          } catch (e) {
            lastChunkErr = e;
          }
          if (attempt < 2) {
            await Future<void>.delayed(Duration(milliseconds: 350 * (attempt + 1)));
          }
        }

        if (response == null ||
            (response.statusCode != 206 && response.statusCode != 200)) {
          throw lastChunkErr ??
              Exception('No se pudo descargar el flujo de YouTube.');
        }

        final bytes = response.bodyBytes;
        if (bytes.isEmpty) {
          if (totalBytes <= 0 && offset > 0) break;
          throw Exception('YouTube devolvió datos vacíos durante la descarga.');
        }

        if (totalBytes <= 0 && response.statusCode == 206) {
          final contentRange = response.headers['content-range'] ?? '';
          final match = RegExp(r'/(\d+)$').firstMatch(contentRange);
          if (match != null) {
            totalBytes = int.tryParse(match.group(1) ?? '') ?? 0;
          }
        }

        sink.add(bytes);
        offset += bytes.length;

        if (totalBytes > 0) {
          onProgress((offset / totalBytes).clamp(0.0, 1.0));
        }

        if (response.statusCode == 200) {
          // Server ignored Range and returned the full body in one shot.
          onProgress(1.0);
          break;
        }
      }

      await sink.flush();
      await sink.close();
      sink = null;
    } catch (_) {
      await sink?.close();
      try {
        if (await targetFile.exists()) await targetFile.delete();
      } catch (_) {}
      rethrow;
    }
  }

  _StreamEntry? _pickBestAudio(List<_StreamEntry> streams) {
    final mp4Audio = streams.where((s) => s.isAudioMp4).toList();
    final pool = mp4Audio.isNotEmpty
        ? mp4Audio
        : streams.where((s) => s.isAudio).toList();
    if (pool.isEmpty) return null;
    pool.sort((a, b) => b.bitrate.compareTo(a.bitrate));
    return pool.first;
  }

  _StreamEntry? _pickBestVideo(List<_StreamEntry> streams, int targetHeight) {
    final mp4Videos = streams.where((s) => s.isVideoMp4).toList();
    if (mp4Videos.isEmpty) return null;

    final fitting = mp4Videos
        .where((s) => (s.height ?? 0) > 0 && (s.height ?? 0) <= targetHeight)
        .toList();
    if (fitting.isNotEmpty) {
      fitting.sort((a, b) {
        final hCmp = (b.height ?? 0).compareTo(a.height ?? 0);
        if (hCmp != 0) return hCmp;
        return b.bitrate.compareTo(a.bitrate);
      });
      return fitting.first;
    }

    mp4Videos.sort((a, b) => (a.height ?? 0).compareTo(b.height ?? 0));
    return mp4Videos.first;
  }

  Stream<DownloadProgress> download({
    required YouTubeVideoInfo info,
    required String format, // 'mp3' (audio M4A) | 'mp4' (video MP4 + audio sidecar)
    required String quality, // '128','192','320' | '720','480','360'
  }) async* {
    final httpClient = http.Client();
    File? targetFile;
    File? sidecarFile;
    try {
      yield const DownloadProgress(
        status: 'running',
        stage: 'Obteniendo flujos de YouTube...',
        progress: 4,
      );

      final videoId = extractVideoId(info.id) ?? extractVideoId(info.webpageUrl);
      if (videoId == null) {
        throw Exception('ID de video de YouTube no válido.');
      }

      final result = await _fetchPlayerJson(httpClient, videoId);
      final streams = _parseStreams(result.json);
      if (streams.isEmpty) {
        throw Exception('No se encontraron flujos descargables para este video.');
      }

      final docsDir = await getApplicationDocumentsDirectory();
      final targetDir = Directory(p.join(docsDir.path, 'KDEV_Music'));
      if (!await targetDir.exists()) {
        await targetDir.create(recursive: true);
      }

      final safeTitle = _sanitize(info.title);
      final stamp = DateTime.now().millisecondsSinceEpoch;

      if (format != 'mp4') {
        final audio = _pickBestAudio(streams);
        if (audio == null) {
          throw Exception('No se encontró un flujo de audio disponible.');
        }
        final ext = audio.isAudioMp4 ? 'm4a' : 'webm';
        targetFile = File(p.join(targetDir.path, '${stamp}_$safeTitle.$ext'));

        final progressController = StreamController<double>();
        final dlFuture = _downloadToFile(
          httpClient: httpClient,
          streamUrl: audio.url,
          userAgent: result.client.userAgent,
          targetFile: targetFile,
          contentLength: audio.contentLength,
          onProgress: (frac) {
            if (!progressController.isClosed) progressController.add(frac);
          },
        ).whenComplete(() => progressController.close());

        var lastPct = -1;
        await for (final frac in progressController.stream) {
          final pct = (5.0 + frac * 94.0).clamp(5.0, 99.0);
          final rounded = pct.round();
          if (rounded != lastPct) {
            lastPct = rounded;
            yield DownloadProgress(
              status: 'running',
              stage: 'Descargando audio (${audio.isAudioMp4 ? 'M4A' : 'AUDIO'})...',
              progress: pct,
            );
          }
        }
        await dlFuture;

        yield DownloadProgress(
          status: 'completed',
          stage: '¡Descarga completada!',
          progress: 100,
          localPath: targetFile.path,
          actualFormat: ext.toUpperCase(),
        );
      } else {
        final targetHeight = int.tryParse(quality) ?? 720;
        final video = _pickBestVideo(streams, targetHeight);
        if (video == null) {
          throw Exception('No se encontró un flujo de video MP4 compatible.');
        }
        final audio = _pickBestAudio(streams);

        final videoPath = p.join(targetDir.path, '${stamp}_$safeTitle.mp4');
        targetFile = File(videoPath);

        final videoProgress = StreamController<double>();
        final videoFuture = _downloadToFile(
          httpClient: httpClient,
          streamUrl: video.url,
          userAgent: result.client.userAgent,
          targetFile: targetFile,
          contentLength: video.contentLength,
          onProgress: (frac) {
            if (!videoProgress.isClosed) videoProgress.add(frac);
          },
        ).whenComplete(() => videoProgress.close());

        var lastPct = -1;
        final maxVideoPct = audio != null ? 78.0 : 98.0;
        await for (final frac in videoProgress.stream) {
          final pct = (5.0 + frac * (maxVideoPct - 5.0)).clamp(5.0, maxVideoPct);
          final rounded = pct.round();
          if (rounded != lastPct) {
            lastPct = rounded;
            yield DownloadProgress(
              status: 'running',
              stage: 'Descargando video MP4 (${video.height ?? targetHeight}p)...',
              progress: pct,
            );
          }
        }
        await videoFuture;

        if (audio != null) {
          sidecarFile = File('$videoPath.audio.m4a');
          final audioProgress = StreamController<double>();
          final audioFuture = _downloadToFile(
            httpClient: httpClient,
            streamUrl: audio.url,
            userAgent: result.client.userAgent,
            targetFile: sidecarFile,
            contentLength: audio.contentLength,
            onProgress: (frac) {
              if (!audioProgress.isClosed) audioProgress.add(frac);
            },
          ).whenComplete(() => audioProgress.close());

          await for (final frac in audioProgress.stream) {
            final pct = (78.0 + frac * 20.0).clamp(78.0, 98.0);
            final rounded = pct.round();
            if (rounded != lastPct) {
              lastPct = rounded;
              yield DownloadProgress(
                status: 'running',
                stage: 'Sincronizando pista de audio...',
                progress: pct,
              );
            }
          }
          await audioFuture;
        }

        yield DownloadProgress(
          status: 'completed',
          stage: '¡Descarga completada!',
          progress: 100,
          localPath: targetFile.path,
          actualFormat: 'MP4',
        );
      }
    } catch (e) {
      try {
        if (sidecarFile != null && await sidecarFile.exists()) {
          await sidecarFile.delete();
        }
      } catch (_) {}
      yield DownloadProgress(
        status: 'error',
        stage: 'Error',
        progress: 0,
        error: e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      httpClient.close();
    }
  }
}
