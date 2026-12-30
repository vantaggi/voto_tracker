import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// L'app funziona senza rete (UI Constitution, 06-states Offline): niente di
/// quello che serve a disegnare una pagina o un file viene scaricato. La
/// release non ha il permesso INTERNET: un carattere preso dalla rete nel PDF
/// ripiegava in silenzio su Helvetica.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('nessun carattere scaricato dalla rete in lib/', () {
    final offenders = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            RegExp(r'PdfGoogleFonts|GoogleFonts\.')
                .hasMatch(f.readAsStringSync()))
          f.path,
    ];
    expect(offenders, isEmpty);
  });

  test('i caratteri del PDF sono nel pacchetto', () async {
    for (final file in ['Roboto-Regular.ttf', 'Roboto-Bold.ttf']) {
      final data = await rootBundle.load('assets/fonts/$file');
      expect(data.lengthInBytes, greaterThan(100000), reason: file);
    }
  });
}
