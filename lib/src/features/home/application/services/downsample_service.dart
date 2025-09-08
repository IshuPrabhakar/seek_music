import 'package:scidart/numdart.dart';
import 'package:fftea/fftea.dart' as fftea;

import '../../domain/models/peak.dart';

const int dspRatio = 4;
const int freqBinSize = 1024;
const double maxFreq = 5000.0; // 5kHz
const int hopSize = freqBinSize ~/ 32;

Future<List<List<Complex>>> spectrogram(
  List<double> samples,
  int sampleRate,
) async {
  // Step 1: Low-pass filter
  final filtered = lowPassFilter(maxFreq, sampleRate.toDouble(), samples);

  // Step 2: Downsample
  final downsampled = downsample(
    filtered,
    sampleRate,
    (sampleRate ~/ dspRatio),
  );

  final numOfWindows = downsampled.length ~/ (freqBinSize - hopSize);
  final spectrogram = List.generate(numOfWindows, (_) => <Complex>[]);

  // Hamming window
  final window = List.generate(
    freqBinSize,
    (i) => 0.54 - 0.46 * cos(2 * pi * i / (freqBinSize.toDouble() - 1)),
  );

  // STFT
  final fft = fftea.FFT(freqBinSize); // reuse FFT plan
  for (int i = 0; i < numOfWindows; i++) {
    final start = i * hopSize;
    final end = min(start + freqBinSize, downsampled.length);

    final bin = List<double>.filled(freqBinSize, 0.0);
    for (int j = start; j < end; j++) {
      bin[j - start] = downsampled[j] * window[j - start];
    }

    // fftea returns ComplexArray (already has Complex values)
    final result = fft.realFft(bin);
    spectrogram[i] = result.toList().map((e) => Complex.ri(e.x, e.y)).toList();
  }

  return spectrogram;
}

/// Low-pass filter
List<double> lowPassFilter(
  double cutoffFrequency,
  double sampleRate,
  List<double> input,
) {
  final rc = 1.0 / (2 * pi * cutoffFrequency);
  final dt = 1.0 / sampleRate;
  final alpha = dt / (rc + dt);

  final filtered = List<double>.filled(input.length, 0.0);
  double prevOutput = 0.0;

  for (int i = 0; i < input.length; i++) {
    if (i == 0) {
      filtered[i] = input[i] * alpha;
    } else {
      filtered[i] = alpha * input[i] + (1 - alpha) * prevOutput;
    }
    prevOutput = filtered[i];
  }
  return filtered;
}

/// Downsample function
List<double> downsample(
  List<double> input,
  int originalSampleRate,
  int targetSampleRate,
) {
  if (targetSampleRate <= 0 || originalSampleRate <= 0) {
    throw ArgumentError('Sample rates must be positive');
  }
  if (targetSampleRate > originalSampleRate) {
    throw ArgumentError('Target sample rate must be <= original sample rate');
  }

  final ratio = originalSampleRate ~/ targetSampleRate;
  if (ratio <= 0) {
    throw ArgumentError('Invalid ratio');
  }

  final resampled = <double>[];
  for (int i = 0; i < input.length; i += ratio) {
    final end = min(i + ratio, input.length);
    final segment = input.sublist(i, end);
    final avg = segment.reduce((a, b) => a + b) / segment.length;
    resampled.add(avg);
  }

  return resampled;
}

/// Extract peaks
List<Peak> extractPeaks(List<List<Complex>> spectrogram, double audioDuration) {
  if (spectrogram.isEmpty) return [];

  final bands = [
    {'min': 0, 'max': 10},
    {'min': 10, 'max': 20},
    {'min': 20, 'max': 40},
    {'min': 40, 'max': 80},
    {'min': 80, 'max': 160},
    {'min': 160, 'max': 512},
  ];

  final peaks = <Peak>[];
  final binDuration = audioDuration / spectrogram.length;

  for (int binIdx = 0; binIdx < spectrogram.length; binIdx++) {
    final bin = spectrogram[binIdx];
    final maxMags = <double>[];
    final maxFreqs = <Complex>[];
    final freqIndices = <double>[];

    for (var band in bands) {
      double maxMag = 0.0;
      Complex? maxFreq;
      int freqIdx = 0;

      for (
        int idx = band['min']!;
        idx < band['max']! && idx < bin.length;
        idx++
      ) {
        final magnitude = bin[idx].real.abs();
        if (magnitude > maxMag) {
          maxMag = magnitude;
          maxFreq = bin[idx];
          freqIdx = idx;
        }
      }

      if (maxFreq != null) {
        maxMags.add(maxMag);
        maxFreqs.add(maxFreq);
        freqIndices.add(freqIdx.toDouble());
      }
    }

    if (maxMags.isEmpty) continue;

    final avg = maxMags.reduce((a, b) => a + b) / maxMags.length;

    for (int i = 0; i < maxMags.length; i++) {
      if (maxMags[i] > avg) {
        final peakTimeInBin =
            freqIndices[i] * binDuration / bin.length.toDouble();
        final peakTime = binIdx * binDuration + peakTimeInBin;

        peaks.add(Peak(peakTime, maxFreqs[i]));
      }
    }
  }

  return peaks;
}
