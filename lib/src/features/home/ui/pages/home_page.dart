import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/recorder_provider.dart';
import '../providers/spectrum_animation_provider.dart';
import '../widgets/waveform.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});
  static const routeName = '/home';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final isRecording = ref.watch(recorderProvider);
    final animatedData = ref.watch(spectrumAnimationProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        // title: Text(
        //   'Audio Visualizer',
        //   style: TextStyle(
        //     color: theme.colorScheme.onSurface,
        //     fontWeight: FontWeight.bold,
        //   ),
        // ),
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [theme.colorScheme.surface, theme.colorScheme.surface],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Visualize Your Sound',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Start recording to see the magic happen',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: .7),
                  ),
                ),
                const SizedBox(height: 48),
                if (isRecording)
                  SizedBox(
                    height: 200,
                    width: MediaQuery.sizeOf(context).width,
                    child: WaveFormWidgetEq(
                      data: animatedData,
                      barWidth: 4,
                      maxY: 80,
                      minY: -80,
                      barColor: theme.colorScheme.primary,
                      barAlpha: 0.6,
                      animationDuration: const Duration(milliseconds: 120),
                      updateInterval: const Duration(milliseconds: 48),
                    ),
                  ),
                const SizedBox(height: 48),
                FilledButton.icon(
                  onPressed: () async {
                    // final notifier = ref.read(recorderProvider.notifier);
                    // final isNowRecording = !isRecording;
                    // // ref.read(recorderProvider.notifier).state = isNowRecording;

                    // if (isNowRecording) {
                    //   notifier.start((data) {
                    //     ref.read(spectrumDataProvider.notifier).state = data;
                    //   });
                    // } else {
                    //   notifier.stop();
                    // }
                    final notifier = ref.read(recorderProvider.notifier);
                    final isRecording = ref.read(recorderProvider);
                    if (isRecording) {
                      notifier.stop();
                    } else {
                      notifier.start();
                    }
                  },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                  ),
                  icon: Icon(isRecording ? Icons.stop : Icons.mic),
                  label: Text(
                    isRecording ? 'Stop Recording' : 'Start Recording',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
