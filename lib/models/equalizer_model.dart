class EqualizerSettings {
  const EqualizerSettings({
    required this.enabled,
    required this.presetName,
    required this.bandsDb,
  });

  /// 5 bandas: 60Hz, 230Hz, 910Hz, 3.6kHz, 14kHz (-12 dB a +12 dB)
  final bool enabled;
  final String presetName;
  final List<double> bandsDb;

  static const bandLabels = ['60Hz', '230Hz', '910Hz', '3.6kHz', '14kHz'];
  static const bandFrequencies = [60, 230, 910, 3600, 14000];

  static const Map<String, List<double>> presets = {
    'Plana': [0.0, 0.0, 0.0, 0.0, 0.0],
    'Graves intensos': [6.5, 4.0, 0.5, -0.5, 1.0],
    'Vocal': [-1.5, 1.0, 4.5, 3.5, 0.5],
    'Acústico': [2.5, 1.5, 2.0, 3.0, 2.0],
    'Electrónica': [5.0, 2.0, -1.0, 3.5, 5.5],
  };

  static const flat = EqualizerSettings(
    enabled: false,
    presetName: 'Plana',
    bandsDb: [0.0, 0.0, 0.0, 0.0, 0.0],
  );

  EqualizerSettings copyWith({
    bool? enabled,
    String? presetName,
    List<double>? bandsDb,
  }) {
    return EqualizerSettings(
      enabled: enabled ?? this.enabled,
      presetName: presetName ?? this.presetName,
      bandsDb: bandsDb ?? this.bandsDb,
    );
  }
}
