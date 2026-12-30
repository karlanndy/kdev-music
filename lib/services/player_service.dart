import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/equalizer_model.dart';
import '../models/media_item.dart';
import 'database_service.dart';

enum PlaybackRepeatMode { off, all, one }

class PlayerService extends ChangeNotifier {
  PlayerService._() {
    _player = Player(
      configuration: const PlayerConfiguration(
        title: 'K-DEV Music',
      ),
    );
    _videoController = VideoController(_player);
    _bindStreams();
  }

  static final PlayerService instance = PlayerService._();

  late final Player _player;
  late final VideoController _videoController;

  VideoController get videoController => _videoController;

  List<MediaItem> _queue = [];
  int _currentIndex = -1;
  bool _isPlaying = false;
  bool _shuffle = false;
  PlaybackRepeatMode _repeatMode = PlaybackRepeatMode.off;
  double _speed = 1.0;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _preferVideoView = true;
  EqualizerSettings _equalizer = EqualizerSettings.flat;
  String? _lastError;

  Timer? _sleepTimer;
  int _sleepMinutes = 0; // 0 = off, -1 = end of track, >0 = minutes
  DateTime? _sleepEndsAt;

  List<MediaItem> get queue => List.unmodifiable(_queue);
  int get currentIndex => _currentIndex;
  MediaItem? get currentItem =>
      (_currentIndex >= 0 && _currentIndex < _queue.length)
          ? _queue[_currentIndex]
          : null;
  bool get isPlaying => _isPlaying;
  bool get shuffle => _shuffle;
  PlaybackRepeatMode get repeatMode => _repeatMode;
  double get speed => _speed;
  Duration get position => _position;
  Duration get duration => _duration;
  bool get preferVideoView => _preferVideoView;
  EqualizerSettings get equalizer => _equalizer;
  int get sleepMinutes => _sleepMinutes;
  String? get lastError => _lastError;

  bool get showVideoSurface =>
      (currentItem?.isVideo ?? false) && _preferVideoView;

  String get sleepLabel {
    if (_sleepMinutes == 0) return 'Temporizador';
    if (_sleepMinutes == -1) return 'Fin de pista';
    if (_sleepEndsAt != null) {
      final rem = _sleepEndsAt!.difference(DateTime.now());
      if (rem.inSeconds > 0) {
        final m = rem.inMinutes;
        final s = (rem.inSeconds % 60).toString().padLeft(2, '0');
        return '$m:$s';
      }
    }
    return '$_sleepMinutes min';
  }

  void _bindStreams() {
    _player.stream.playing.listen((playing) {
      _isPlaying = playing;
      notifyListeners();
    });
    _player.stream.position.listen((pos) {
      _position = pos;
      notifyListeners();
    });
    _player.stream.duration.listen((dur) {
      _duration = dur;
      final item = currentItem;
      if (item != null && dur.inMilliseconds > 0 && item.durationMs == 0) {
        DatabaseService.instance.updateDuration(item.id, dur.inMilliseconds);
      }
      notifyListeners();
    });
    _player.stream.completed.listen((completed) {
      if (completed) {
        _handleTrackCompleted();
      }
    });
    _player.stream.error.listen((err) {
      if (err.trim().isNotEmpty) {
        _lastError = err;
        notifyListeners();
      }
    });
  }

  /// Resuelve la ruta real del archivo incluso si iOS cambió el UUID del sandbox
  /// tras reinstalar la app.
  Future<String?> _resolvePlayablePath(String storedPath) async {
    final direct = File(storedPath);
    if (await direct.exists() && await direct.length() > 0) {
      return direct.path;
    }
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final fallback = File(
        p.join(docsDir.path, 'KDEV_Music', p.basename(storedPath)),
      );
      if (await fallback.exists() && await fallback.length() > 0) {
        return fallback.path;
      }
    } catch (_) {}
    return null;
  }

  Future<void> playItem(MediaItem item, {List<MediaItem>? queue}) async {
    _lastError = null;
    if (queue != null && queue.isNotEmpty) {
      _queue = List<MediaItem>.from(queue);
      _currentIndex = _queue.indexWhere((e) => e.id == item.id);
      if (_currentIndex == -1) {
        _queue.insert(0, item);
        _currentIndex = 0;
      }
    } else {
      final existing = _queue.indexWhere((e) => e.id == item.id);
      if (existing != -1) {
        _currentIndex = existing;
      } else {
        _queue = [..._queue, item];
        _currentIndex = _queue.length - 1;
      }
    }

    _preferVideoView = item.isVideo;
    notifyListeners();

    final resolvedPath = await _resolvePlayablePath(item.path);
    if (resolvedPath == null) {
      _lastError =
          'Archivo no encontrado en este dispositivo. Vuelve a importarlo o descargarlo.';
      notifyListeners();
      return;
    }

    try {
      await _player.setVolume(100.0);
      await _player.open(
        Media(Uri.file(resolvedPath).toString()),
        play: true,
      );
      if (item.isVideo) {
        final sidecarAudio = File('$resolvedPath.audio.m4a');
        if (await sidecarAudio.exists()) {
          try {
            await _player.setAudioTrack(
              AudioTrack.uri(Uri.file(sidecarAudio.path).toString()),
            );
          } catch (_) {}
        }
      }
      try {
        await _player.setRate(_speed);
      } catch (_) {}
      try {
        await _applyEqualizerToEngine();
      } catch (_) {}
      await _player.play();
    } catch (e) {
      _lastError = 'No se pudo reproducir la pista: $e';
    }
    notifyListeners();
  }

  void addToQueue(MediaItem item) {
    if (_queue.any((e) => e.id == item.id)) return;
    _queue = [..._queue, item];
    notifyListeners();
  }

  void removeFromQueue(int index) {
    if (index < 0 || index >= _queue.length) return;
    final wasCurrent = index == _currentIndex;
    _queue = List<MediaItem>.from(_queue)..removeAt(index);
    if (_queue.isEmpty) {
      stop();
      return;
    }
    if (wasCurrent) {
      _currentIndex = index.clamp(0, _queue.length - 1);
      playItem(_queue[_currentIndex], queue: _queue);
    } else if (index < _currentIndex) {
      _currentIndex--;
    }
    notifyListeners();
  }

  Future<void> togglePlayPause() async {
    if (currentItem == null) return;
    await _player.playOrPause();
  }

  Future<void> seek(Duration target) async {
    await _player.seek(target);
  }

  Future<void> next() async {
    if (_queue.isEmpty) return;
    if (_shuffle && _queue.length > 1) {
      final rng = math.Random();
      var nextIdx = _currentIndex;
      while (nextIdx == _currentIndex) {
        nextIdx = rng.nextInt(_queue.length);
      }
      _currentIndex = nextIdx;
    } else if (_currentIndex + 1 < _queue.length) {
      _currentIndex++;
    } else if (_repeatMode == PlaybackRepeatMode.all) {
      _currentIndex = 0;
    } else {
      return;
    }
    await playItem(_queue[_currentIndex], queue: _queue);
  }

  Future<void> previous() async {
    if (_queue.isEmpty) return;
    if (_position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }
    if (_currentIndex > 0) {
      _currentIndex--;
    } else if (_repeatMode == PlaybackRepeatMode.all) {
      _currentIndex = _queue.length - 1;
    }
    await playItem(_queue[_currentIndex], queue: _queue);
  }

  Future<void> stop() async {
    await _player.stop();
    _isPlaying = false;
    _position = Duration.zero;
    _duration = Duration.zero;
    _currentIndex = -1;
    setSleepTimer(0);
    notifyListeners();
  }

  void toggleShuffle() {
    _shuffle = !_shuffle;
    notifyListeners();
  }

  void cycleRepeatMode() {
    _repeatMode = switch (_repeatMode) {
      PlaybackRepeatMode.off => PlaybackRepeatMode.all,
      PlaybackRepeatMode.all => PlaybackRepeatMode.one,
      PlaybackRepeatMode.one => PlaybackRepeatMode.off,
    };
    notifyListeners();
  }

  void toggleAudioVideoMode() {
    if (!(currentItem?.isVideo ?? false)) return;
    _preferVideoView = !_preferVideoView;
    notifyListeners();
  }

  Future<void> setSpeed(double value) async {
    _speed = value;
    await _player.setRate(value);
    notifyListeners();
  }

  void setSleepTimer(int minutes) {
    _sleepTimer?.cancel();
    _sleepMinutes = minutes;
    _sleepEndsAt = null;
    if (minutes > 0) {
      _sleepEndsAt = DateTime.now().add(Duration(minutes: minutes));
      _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_sleepEndsAt != null && DateTime.now().isAfter(_sleepEndsAt!)) {
          timer.cancel();
          _sleepMinutes = 0;
          _sleepEndsAt = null;
          _player.pause();
        }
        notifyListeners();
      });
    }
    notifyListeners();
  }

  Future<void> updateEqualizer(EqualizerSettings settings) async {
    _equalizer = settings;
    await _applyEqualizerToEngine();
    notifyListeners();
  }

  Future<void> _applyEqualizerToEngine() async {
    final native = _player.platform;
    if (native is NativePlayer) {
      if (!_equalizer.enabled) {
        await native.setProperty('af', '');
      } else {
        final filters = <String>[];
        for (var i = 0; i < EqualizerSettings.bandFrequencies.length; i++) {
          final freq = EqualizerSettings.bandFrequencies[i];
          final gain = _equalizer.bandsDb[i].toStringAsFixed(1);
          filters.add('equalizer=f=$freq:t=q:w=1.2:g=$gain');
        }
        await native.setProperty('af', 'lavfi=[${filters.join(',')}]');
      }
    }
  }

  void _handleTrackCompleted() {
    if (_sleepMinutes == -1) {
      _sleepMinutes = 0;
      _player.pause();
      notifyListeners();
      return;
    }
    if (_repeatMode == PlaybackRepeatMode.one && currentItem != null) {
      playItem(currentItem!, queue: _queue);
      return;
    }
    next();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    _player.dispose();
    super.dispose();
  }
}
