// Kullanım: dart run tool/sync_openmoji.dart <openmoji-svg-color klasörü>
//
// lib/ ve assets/content/ içinde geçen emojileri bulur ve yalnızca onların
// OpenMoji SVG dosyalarını assets/images/openmoji/ klasörüne kopyalar.
// İçerik eklendikçe yeniden çalıştırılabilir.
// OpenMoji: https://openmoji.org — lisans CC BY-SA 4.0 (bkz. docs/ATTRIBUTION.md).
import 'dart:io';

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('Kullanım: dart run tool/sync_openmoji.dart <openmoji-svg-klasörü>');
    exit(64);
  }
  final src = Directory(args[0]);
  final out = Directory('assets/images/openmoji');
  if (out.existsSync()) out.deleteSync(recursive: true);
  out.createSync(recursive: true);

  final buf = StringBuffer();
  for (final dir in ['lib', 'assets/content']) {
    for (final f in Directory(dir).listSync(recursive: true).whereType<File>()) {
      if (f.path.endsWith('.dart') || f.path.endsWith('.json')) buf.write(f.readAsStringSync());
    }
  }
  final text = buf.toString();
  final textNoVs = text.replaceAll('️', '');

  var n = 0;
  for (final f in src.listSync().whereType<File>().where((f) => f.path.endsWith('.svg'))) {
    final name = f.uri.pathSegments.last.replaceAll('.svg', '');
    final codes = name.split('-').map((h) => int.tryParse(h, radix: 16)).toList();
    if (codes.contains(null)) continue;
    final seq = String.fromCharCodes(codes.cast<int>());
    if (seq.runes.every((r) => r < 0x2000)) continue; // ASCII/Latin harfler, emoji değil
    final match = seq.contains('️') ? text.contains(seq) : textNoVs.contains(seq);
    if (match) {
      f.copySync('${out.path}/$name.svg');
      n++;
    }
  }
  stdout.writeln('$n SVG kopyalandı → ${out.path}');
}
