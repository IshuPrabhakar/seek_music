import 'package:flutter_audio_capture/flutter_audio_capture.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
// ignore: depend_on_referenced_packages
import 'package:fftea/fftea.dart';

import '../../../../utils/constants.dart';
import '../../domain/models/waveform_spectrum.dart';

/// Represents one spectrum data point
typedef SpectrumData = ({FrequencySpectrum spectrum, double value});

/// Holds the latest FFT analysis data
final spectrumDataProvider = StateProvider<List<SpectrumData>>((ref) => []);

/// Manages recording state (true if recording, false otherwise)
final recorderProvider = NotifierProvider<RecorderNotifier, bool>(
  () => RecorderNotifier(sampleRate: 48000, bufferSize: 256),
);

class RecorderNotifier extends Notifier<bool> {
  final int sampleRate;
  final int bufferSize;

  RecorderNotifier({required this.sampleRate, required this.bufferSize});

  final _flutterAudioCapture = FlutterAudioCapture();
  late List<FrequencySpectrum> _frequencySpectrum;

  @override
  bool build() {
    _initialize();
    return false;
  }

  /// Initialize audio capture
  Future<void> _initialize() async {
    final isInitialized = await _flutterAudioCapture.init();
    if (isInitialized != true) {
      throw Exception('Failed to initialize FlutterAudioCapture');
    }
    _frequencySpectrum = AudioWaveFormConstants.defaultFrequencySpectrum;
  }

  /// Update spectrum configuration
  set frequencySpectrum(List<FrequencySpectrum> value) {
    _frequencySpectrum = value;
  }

  /// Check & request microphone permissions
  Future<bool> _ensurePermission() async {
    final mic = await Permission.microphone.request();
    return mic.isGranted;
  }

  /// Start recording & real-time FFT analysis
  Future<void> start() async {
    if (state) return;
    if (!await _ensurePermission()) {
      throw Exception('Microphone permission not granted');
    }

    state = true;

    _flutterAudioCapture.start(
      (buffer) {
        // Perform FFT analysis
        final fft = FFT(buffer.length);
        final frequencies = fft.realFft(buffer);
        final magnitudes = frequencies
            .discardConjugates()
            .magnitudes()
            .toList();

        final frequencyValues = _frequencySpectrum.map((spectrum) {
          final minIndex = fft.indexOfFrequency(
            spectrum.min.toDouble(),
            sampleRate.toDouble(),
          );
          final maxIndex = fft.indexOfFrequency(
            spectrum.max.toDouble(),
            sampleRate.toDouble(),
          );

          final value = magnitudes
              .sublist(minIndex.floor(), maxIndex.ceil())
              .reduce((a, b) => a + b);

          return (spectrum: spectrum, value: value);
        }).toList();

        // Update provider with new spectrum data
        ref.read(spectrumDataProvider.notifier).state = frequencyValues;
      },
      (error) {
        // gracefully handle capture error
        state = false;
        throw Exception('Audio capture failed: $error');
      },
      sampleRate: sampleRate,
      bufferSize: bufferSize,
    );
  }

  /// Stop recording
  Future<void> stop() async {
    if (!state) return;
    await _flutterAudioCapture.stop();
    state = false;
  }

  // @override
  // void dispose() {
  //   _flutterAudioCapture.stop();
  //   super.dispose();
  // }
}
