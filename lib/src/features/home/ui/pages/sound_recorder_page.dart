import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_utils/extension/extension.dart';
import 'package:flutter_utils/extension/num_extension.dart';
import 'package:seek_music/src/features/home/ui/providers/player_provider.dart';
import 'package:seek_music/src/features/home/ui/providers/recorder_provider.dart';

class SoundRecorderPage extends ConsumerStatefulWidget {
  const SoundRecorderPage({super.key});

  static const routeName = "/sound-recorder";

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _SoundRecorderPageState();
}

class _SoundRecorderPageState extends ConsumerState<SoundRecorderPage> {
  @override
  Widget build(BuildContext context) {
    var isRecording = ref.watch(recorderProvider);
    var isPlaying = ref.watch(playerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Tap to Record")),
      body: ListView(
        children: [
          SizedBox(height: context.height * 0.2),

          Center(
            child: TextButton(
              onPressed: () async {
                // var notifier = ref.read(recorderProvider.notifier);
                // if (await notifier.hasPermission) {
                //   if (isRecording) {
                //     await notifier.stop();
                //   } else {
                //     await notifier.start();
                //   }
                // } else {
                //   await notifier.requestPermission();
                // }
              },
              child: Text(isRecording ? "Stop Recording" : "Tap to Record"),
            ),
          ),

          SizedBox(height: 20.px),

          TextButton(
            onPressed: () async { 
              // await ref
              //     .read(playerProvider.notifier)
              //     .play(
              //       await ref.read(recorderProvider.notifier).audioFilePath,
              //     );
            },
            child: Text(isPlaying ? "Stop Playing" : "Play Recording"),
          ),
        ],
      ),
    );
  }
}
