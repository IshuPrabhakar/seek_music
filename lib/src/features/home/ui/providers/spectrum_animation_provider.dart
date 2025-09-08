import 'dart:ui';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seek_music/src/features/home/ui/providers/recorder_provider.dart';

// Animated (lerped) version of spectrum data
final spectrumAnimationProvider =
    StateNotifierProvider<SpectrumAnimationNotifier, List<SpectrumData>>(
      (ref) => SpectrumAnimationNotifier(ref),
    );

class SpectrumAnimationNotifier extends StateNotifier<List<SpectrumData>> {
  SpectrumAnimationNotifier(this.ref) : super([]) {
    _ticker = Ticker(_onTick)..start();
  }

  final Ref ref;
  late final Ticker _ticker;

  void _onTick(Duration elapsed) {
    final data = ref.read(spectrumDataProvider);
    if (state.isEmpty) {
      state = data;
    } else {
      final updated = <SpectrumData>[];
      for (var i = 0; i < data.length; i++) {
        updated.add((
          spectrum: state[i].spectrum,
          value: lerpDouble(state[i].value, data[i].value, 0.1)!,
        ));
      }
      state = updated;
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}
