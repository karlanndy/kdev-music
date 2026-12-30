import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'kdev_theme.dart';

/// Estilos de visualizador de ondas de sonido reactivos alrededor del disco K-DEV.
enum WaveVisualizerStyle {
  rhythmBars,
  smoothSpectrum,
  circularWave,
  particles,
}

extension WaveVisualizerStyleInfo on WaveVisualizerStyle {
  String get label => switch (this) {
        WaveVisualizerStyle.rhythmBars => 'Barras de Ritmo',
        WaveVisualizerStyle.smoothSpectrum => 'Espectro Suave',
        WaveVisualizerStyle.circularWave => 'Onda Circular',
        WaveVisualizerStyle.particles => 'Partículas',
      };

  String get subtitle => switch (this) {
        WaveVisualizerStyle.rhythmBars => 'Barras simétricas con brillo',
        WaveVisualizerStyle.smoothSpectrum => 'Ondas sinusoidales fluidas',
        WaveVisualizerStyle.circularWave => 'Halo pulsante alrededor del disco',
        WaveVisualizerStyle.particles => 'Destellos flotantes reactivos',
      };

  IconData get icon => switch (this) {
        WaveVisualizerStyle.rhythmBars => Icons.equalizer_rounded,
        WaveVisualizerStyle.smoothSpectrum => Icons.waves_rounded,
        WaveVisualizerStyle.circularWave => Icons.blur_circular_rounded,
        WaveVisualizerStyle.particles => Icons.auto_awesome_rounded,
      };
}

class WaveColorPreset {
  const WaveColorPreset({
    required this.name,
    required this.primary,
    required this.secondary,
  });

  final String name;
  final Color primary;
  final Color secondary;
}

const kWaveColorPresets = <WaveColorPreset>[
  WaveColorPreset(
    name: 'Plateado / Lila',
    primary: Color(0xFFC4B5FD),
    secondary: Color(0xFFE5E7EB),
  ),
  WaveColorPreset(
    name: 'Verde / Turquesa',
    primary: Color(0xFF2DD4BF),
    secondary: Color(0xFF34D399),
  ),
  WaveColorPreset(
    name: 'Dorado / Ámbar',
    primary: Color(0xFFF59E0B),
    secondary: Color(0xFFFDE68A),
  ),
  WaveColorPreset(
    name: 'Cian / Magenta',
    primary: Color(0xFF22D3EE),
    secondary: Color(0xFFEC4899),
  ),
  WaveColorPreset(
    name: 'Violeta / Rosa',
    primary: Color(0xFFA855F7),
    secondary: Color(0xFFF472B6),
  ),
];

class ThemeController extends ChangeNotifier {
  ThemeController._();
  static final ThemeController instance = ThemeController._();

  static const _prefKey = 'kdev_music_theme_id';
  static const _waveStyleKey = 'kdev_music_wave_style';
  static const _wavePrimaryKey = 'kdev_music_wave_primary';
  static const _waveSecondaryKey = 'kdev_music_wave_secondary';

  KDevThemeId _currentId = KDevThemeId.perlaLunar;
  WaveVisualizerStyle _waveStyle = WaveVisualizerStyle.circularWave;
  Color? _customWavePrimary;
  Color? _customWaveSecondary;

  KDevThemeId get currentId => _currentId;
  WaveVisualizerStyle get waveStyle => _waveStyle;
  Color? get customWavePrimary => _customWavePrimary;
  Color? get customWaveSecondary => _customWaveSecondary;

  double get activeHue {
    final c = _customWavePrimary ?? tokens.accent;
    return HSVColor.fromColor(c).hue;
  }

  KDevThemeTokens get tokens {
    final base = KDevThemeTokens.fromId(_currentId);
    final primary = _customWavePrimary;
    if (primary == null) return base;
    return base.withCustomWaveColor(primary, _customWaveSecondary);
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    var changed = false;

    final savedTheme = prefs.getString(_prefKey);
    if (savedTheme != null) {
      final match = KDevThemeId.values.where((e) => e.name == savedTheme);
      if (match.isNotEmpty) {
        _currentId = match.first;
        changed = true;
      }
    }

    final savedStyle = prefs.getString(_waveStyleKey);
    if (savedStyle != null) {
      final match = WaveVisualizerStyle.values.where((e) => e.name == savedStyle);
      if (match.isNotEmpty) {
        _waveStyle = match.first;
        changed = true;
      }
    }

    final savedPrimary = prefs.getInt(_wavePrimaryKey);
    final savedSecondary = prefs.getInt(_waveSecondaryKey);
    if (savedPrimary != null) {
      _customWavePrimary = Color(savedPrimary);
      _customWaveSecondary = savedSecondary != null ? Color(savedSecondary) : null;
      changed = true;
    }

    if (changed) notifyListeners();
  }

  Future<void> select(KDevThemeId id) async {
    if (_currentId == id && _customWavePrimary == null) return;
    _currentId = id;
    _customWavePrimary = null;
    _customWaveSecondary = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, id.name);
    await prefs.remove(_wavePrimaryKey);
    await prefs.remove(_waveSecondaryKey);
  }

  Future<void> selectWaveStyle(WaveVisualizerStyle style) async {
    if (_waveStyle == style) return;
    _waveStyle = style;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_waveStyleKey, style.name);
  }

  Future<void> selectWaveColors({Color? primary, Color? secondary}) async {
    if (_customWavePrimary == primary && _customWaveSecondary == secondary) {
      return;
    }
    _customWavePrimary = primary;
    _customWaveSecondary = secondary;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    if (primary == null) {
      await prefs.remove(_wavePrimaryKey);
      await prefs.remove(_waveSecondaryKey);
    } else {
      await prefs.setInt(_wavePrimaryKey, primary.toARGB32());
      if (secondary != null) {
        await prefs.setInt(_waveSecondaryKey, secondary.toARGB32());
      } else {
        await prefs.remove(_waveSecondaryKey);
      }
    }
  }

  Future<void> setWaveHue(double hue) async {
    final normalized = hue.clamp(0.0, 360.0) % 360.0;
    final primary = HSVColor.fromAHSV(1.0, normalized, 0.72, 0.96).toColor();
    final secondary =
        HSVColor.fromAHSV(1.0, (normalized + 40.0) % 360.0, 0.68, 0.98).toColor();
    await selectWaveColors(primary: primary, secondary: secondary);
  }
}
