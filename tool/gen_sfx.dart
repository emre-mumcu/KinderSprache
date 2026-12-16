// Kullanım: dart run tool/gen_sfx.dart
//
// Ses efektlerini (doğru, yanlış, başarı, kart çevirme) matematiksel olarak
// üretir ve assets/sfx/ altına WAV olarak yazar. Harici ses dosyası/lisans gerekmez.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const rate = 22050;

/// Yumuşak zarflı sinüs notası (+ hafif üst harmonik).
List<double> tone(double freq, double seconds, {double endFreq = 0, double volume = 0.5}) {
  final n = (seconds * rate).round();
  final out = List<double>.filled(n, 0);
  var phase = 0.0;
  for (var i = 0; i < n; i++) {
    final t = i / n;
    final f = endFreq > 0 ? freq + (endFreq - freq) * t : freq;
    phase += 2 * math.pi * f / rate;
    final attack = math.min(1.0, i / (rate * 0.008));
    final env = attack * math.pow(1 - t, 2);
    out[i] = volume * env * (math.sin(phase) + 0.25 * math.sin(2 * phase));
  }
  return out;
}

List<double> silence(double s) => List<double>.filled((s * rate).round(), 0);

void writeWav(String path, List<double> samples) {
  final data = ByteData(44 + samples.length * 2);
  void str(int o, String s) => s.codeUnits.asMap().forEach((i, c) => data.setUint8(o + i, c));
  str(0, 'RIFF');
  data.setUint32(4, 36 + samples.length * 2, Endian.little);
  str(8, 'WAVE');
  str(12, 'fmt ');
  data.setUint32(16, 16, Endian.little);
  data.setUint16(20, 1, Endian.little); // PCM
  data.setUint16(22, 1, Endian.little); // mono
  data.setUint32(24, rate, Endian.little);
  data.setUint32(28, rate * 2, Endian.little);
  data.setUint16(32, 2, Endian.little);
  data.setUint16(34, 16, Endian.little);
  str(36, 'data');
  data.setUint32(40, samples.length * 2, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    data.setInt16(44 + i * 2, (samples[i].clamp(-1.0, 1.0) * 32767).round(), Endian.little);
  }
  File(path).writeAsBytesSync(data.buffer.asUint8List());
}

void main() {
  Directory('assets/sfx').createSync(recursive: true);
  writeWav('assets/sfx/correct.wav', [...tone(1047, 0.09), ...tone(1319, 0.2)]);
  writeWav('assets/sfx/wrong.wav', tone(260, 0.25, endFreq: 190, volume: 0.35));
  writeWav('assets/sfx/success.wav', [
    ...tone(523, 0.1),
    ...tone(659, 0.1),
    ...tone(784, 0.1),
    ...tone(1047, 0.35),
    ...silence(0.05),
  ]);
  writeWav('assets/sfx/flip.wav', tone(900, 0.05, endFreq: 600, volume: 0.3));
  stdout.writeln('assets/sfx/ altına 4 efekt yazıldı.');
}
