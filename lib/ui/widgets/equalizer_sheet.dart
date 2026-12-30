import 'package:flutter/material.dart';
import '../../models/equalizer_model.dart';
import '../../themes/kdev_theme.dart';

class EqualizerSheet extends StatefulWidget {
  const EqualizerSheet({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  final EqualizerSettings initial;
  final ValueChanged<EqualizerSettings> onChanged;

  @override
  State<EqualizerSheet> createState() => _EqualizerSheetState();
}

class _EqualizerSheetState extends State<EqualizerSheet> {
  late EqualizerSettings _settings;

  @override
  void initState() {
    super.initState();
    _settings = widget.initial;
  }

  void _emit(EqualizerSettings next) {
    setState(() => _settings = next);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = KDevThemeTokens.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.tune_rounded, color: tokens.accent),
                const SizedBox(width: 10),
                Text(
                  'Ecualizador de 5 bandas',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Spacer(),
                Switch(
                  value: _settings.enabled,
                  onChanged: (v) => _emit(_settings.copyWith(enabled: v)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in EqualizerSettings.presets.entries)
                  ChoiceChip(
                    label: Text(entry.key),
                    selected: _settings.presetName == entry.key,
                    onSelected: (_) => _emit(
                      _settings.copyWith(
                        enabled: true,
                        presetName: entry.key,
                        bandsDb: List<double>.from(entry.value),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 190,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (var i = 0; i < 5; i++)
                    Column(
                      children: [
                        Text(
                          '${_settings.bandsDb[i] >= 0 ? '+' : ''}${_settings.bandsDb[i].toStringAsFixed(1)} dB',
                          style: TextStyle(
                            fontSize: 11,
                            color: tokens.textMuted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Expanded(
                          child: RotatedBox(
                            quarterTurns: 3,
                            child: Slider(
                              value: _settings.bandsDb[i],
                              min: -12,
                              max: 12,
                              onChanged: _settings.enabled
                                  ? (val) {
                                      final next =
                                          List<double>.from(_settings.bandsDb);
                                      next[i] = val;
                                      _emit(
                                        _settings.copyWith(
                                          presetName: 'Personalizado',
                                          bandsDb: next,
                                        ),
                                      );
                                    }
                                  : null,
                            ),
                          ),
                        ),
                        Text(
                          EqualizerSettings.bandLabels[i],
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: tokens.textPrimary,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
