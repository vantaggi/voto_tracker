import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voto_tracker/main.dart';
import 'package:voto_tracker/models/settings.dart';
import 'package:voto_tracker/providers/scrutiny_provider.dart';
import 'package:voto_tracker/screens/app_settings_page.dart';
import 'package:voto_tracker/screens/ballot_reading_screen.dart';
import 'package:voto_tracker/screens/home_page.dart';
import 'package:voto_tracker/screens/projector_mode_screen.dart';
import 'package:voto_tracker/widgets/tally_marks.dart';

import 'home_test_utils.dart';

/// Controllo UI del 31/12, voci 1-3: nessuna parola spezzata a metà, né nelle
/// righe dei candidati né nelle impostazioni, su un telefono piccolo e col
/// testo al 200%.
/// Il carattere di prova Ahem ha ogni lettera larga quanto alta, il doppio di
/// Roboto: qui servono le misure vere.
Future<void> _loadRoboto() async {
  var dir = File(Platform.resolvedExecutable).parent;
  while (!Directory('${dir.path}/artifacts/material_fonts').existsSync()) {
    dir = dir.parent;
  }
  final fonts = '${dir.path}/artifacts/material_fonts';
  for (final family in ['Roboto', 'Bitter']) {
    final loader = FontLoader(family);
    final files = family == 'Roboto'
        ? ['$fonts/Roboto-Regular.ttf', '$fonts/Roboto-Medium.ttf']
        : ['assets/fonts/Bitter-Regular.ttf', 'assets/fonts/Bitter-Bold.ttf'];
    for (final f in files) {
      loader.addFont(
        Future.value(ByteData.view(File(f).readAsBytesSync().buffer)),
      );
    }
    await loader.load();
  }
}

void main() {
  setUpAll(_loadRoboto);

  const names = ['Maria Teresa Bianchi Esposito', 'Alessandro Esposito'];

  Future<ScrutinyProvider> pump(
    WidgetTester tester,
    Size size, {
    double textScale = 2,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({'locale': 'it'});
    await tester.pumpWidget(const VotoTrackerApp());
    await tester.pumpAndSettle();
    final p = Provider.of<ScrutinyProvider>(
      tester.element(find.byType(HomePage)),
      listen: false,
    );
    p.updateSettings(Settings(totalVoters: 300));
    p.renameCandidate(0, names[0]);
    p.renameCandidate(1, names[1]);
    p.vote(1);
    await tester.pumpAndSettle(const Duration(seconds: 6));
    return p;
  }

  /// Le parole di [words] che, dove compaiono, finiscono su due righe.
  List<String> splitWords(WidgetTester tester, List<String> words) {
    final broken = <String>[];
    for (final element in find.byType(RichText).evaluate()) {
      final paragraph = element.renderObject! as RenderParagraph;
      final text = paragraph.text.toPlainText();
      for (final w in words) {
        final at = text.indexOf(w);
        if (at < 0) continue;
        final boxes = paragraph.getBoxesForSelection(
          TextSelection(baseOffset: at, extentOffset: at + w.length),
        );
        final tops = boxes.map((b) => b.top.round()).toSet();
        // Una parola accorciata coi puntini non ha box per la parte tagliata:
        // conta solo se compare davvero su due righe diverse.
        if (tops.length > 1) broken.add('$w in «$text»');
      }
    }
    return broken;
  }

  testWidgets('nomi lunghi a 320 dp col testo al 200%', (tester) async {
    await pump(tester, const Size(320, 640));
    expect(splitWords(tester, ['Alessandro', 'Esposito', 'Teresa']), isEmpty);
  });

  // BUG-026: il proiettore tenuto in verticale spezzava i nomi ("Candida-te").
  for (final (label, size, scale) in [
    ('320 dp', const Size(320, 640), 1.0),
    ('320 dp col testo al 200%', const Size(320, 640), 2.0),
    ('360 dp col testo al 200%', const Size(360, 780), 2.0),
  ]) {
    testWidgets('proiettore in verticale, $label', (tester) async {
      await pump(tester, size, textScale: scale);
      await openHomeProjector(tester);
      expect(find.byType(ProjectorModeScreen), findsOneWidget);
      expect(
        splitWords(tester, ['Alessandro', 'Esposito', 'Maria', 'Teresa']),
        isEmpty,
      );
      expect(tester.takeException(), isNull);
    });
  }

  /// I testi con [needle] che finiscono coi puntini.
  List<String> ellipsized(WidgetTester tester, String needle) => [
    for (final element in find.byType(RichText).evaluate())
      if ((element.renderObject! as RenderParagraph).didExceedMaxLines &&
          (element.renderObject! as RenderParagraph).text
              .toPlainText()
              .contains(needle))
        (element.renderObject! as RenderParagraph).text.toPlainText(),
  ];

  // BUG-028: fra 320 e 360 dp (anche con lo zoom dello schermo di Android)
  // le righe dei candidati, le tessere di Lettura schede e il tema
  // spezzavano le parole; titolo e riepilogo mettevano i puntini.
  for (final (size, scale) in [
    (const Size(340, 714), 1.3),
    (const Size(359, 754), 1.0),
    (const Size(320, 672), 2.0),
  ]) {
    final label = '${size.width.toInt()} dp al ${(scale * 100).round()}%';
    testWidgets('Home, Lettura schede e tema a $label', (tester) async {
      final p = await pump(tester, size, textScale: scale);
      await p.renameScrutiny(p.currentScrutinyId!, 'Rappresentanti 3ª B');
      p
        ..vote(0)
        ..vote(0);
      await tester.pumpAndSettle(const Duration(seconds: 3));
      expect(ellipsized(tester, 'Rappresentanti'), isEmpty);
      const words = ['Alessandro', 'Esposito', 'Maria', 'Teresa', 'Candidato'];
      expect(splitWords(tester, words), isEmpty);
      expect(ellipsized(tester, 'Maria Teresa'), isEmpty);
      expect(ellipsized(tester, 'rimanenti'), isEmpty);

      await tester.tap(find.byIcon(Icons.ballot_outlined));
      await tester.pumpAndSettle();
      expect(splitWords(tester, words), isEmpty);
      expect(ellipsized(tester, 'Maria Teresa'), isEmpty);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      AppSettingsPage.open(tester.element(find.byType(HomePage)));
      await tester.pumpAndSettle();
      expect(splitWords(tester, ['Automatico', 'Chiaro', 'Scuro']), isEmpty);
    });
  }

  // BUG-029: sul Pixel_9a a 320 dp col testo al 200% (Android 14+, non
  // lineare) la percentuale diventava "30.0…", "90 remaini…" e il nome del
  // primo coi puntini. In inglese e in italiano.
  for (final locale in ['en', 'it']) {
    testWidgets('320 dp, testo al 200% di Android, $locale', (tester) async {
      tester.view.physicalSize = const Size(320, 718);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({'locale': locale});
      await tester.pumpWidget(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQueryData.fromView(View.of(context))
                .copyWith(textScaler: const AndroidTextScaler200()),
            child: const VotoTrackerApp(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final p = Provider.of<ScrutinyProvider>(
        tester.element(find.byType(HomePage)),
        listen: false,
      );
      p.updateSettings(Settings(totalVoters: 100));
      p.renameCandidate(0, 'Massimiliano Della Valle Costantini');
      p.renameCandidate(1, 'Alessandra Bianchi-Ferraris');
      for (final i in [0, 0, 0, 0, 0, 0, 1, 1, 1, 2]) {
        p.vote(i);
      }
      await tester.pumpAndSettle(const Duration(seconds: 3));
      expect(ellipsized(tester, 'Massimiliano'), isEmpty);
      expect(ellipsized(tester, '%'), isEmpty);
      expect(ellipsized(tester, '90 '), isEmpty);
      expect(
        splitWords(tester, ['Massimiliano', 'Costantini', 'Alessandra']),
        isEmpty,
      );

      // Lettura schede: nomi interi, mai sopra le stanghette.
      await tester.tap(find.byIcon(Icons.ballot_outlined));
      await tester.pumpAndSettle();
      expect(ellipsized(tester, 'Massimiliano'), isEmpty);
      expect(ellipsized(tester, 'Alessandra'), isEmpty);
      expect(
        splitWords(tester, ['Massimiliano', 'Costantini', 'Alessandra']),
        isEmpty,
      );
      for (final n in [
        'Massimiliano Della Valle Costantini',
        'Alessandra Bianchi-Ferraris',
      ]) {
        final label = find.descendant(
          of: find.byType(BallotReadingScreen),
          matching: find.text(n),
        );
        final name = tester.getRect(label);
        final tile = tester.getRect(
          find.ancestor(of: label, matching: find.byType(InkWell)).first,
        );
        final marks = tester.getRect(
          find
              .descendant(
                of: find.ancestor(of: label, matching: find.byType(InkWell)),
                matching: find.byType(TallyMarks),
              )
              .first,
        );
        expect(tile.contains(name.topLeft), isTrue);
        expect(name.bottom, lessThanOrEqualTo(marks.top), reason: n);
      }
      // BUG-030: "Spoiled"/"Nulla" non arriva a ridosso del suo numero.
      for (final label in ['Spoiled', 'Nulla', 'Blank', 'Bianca']) {
        final text = find.descendant(
          of: find.byType(BallotReadingScreen),
          matching: find.text(label),
        );
        if (text.evaluate().isEmpty) continue;
        final button = find.ancestor(
          of: text,
          matching: find.byType(OutlinedButton),
        );
        final count = find.descendant(of: button, matching: find.text('0'));
        final gap = tester.getRect(count).left - tester.getRect(text).right;
        expect(gap, greaterThanOrEqualTo(8), reason: label);
      }
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await openHomeProjector(tester);
      // BUG-030: in inglese la stessa voce ha lo stesso nome ovunque.
      if (locale == 'en') {
        expect(find.textContaining('Null'), findsNothing);
        expect(find.textContaining('Spoiled'), findsWidgets);
      }
      expect(
        splitWords(tester, ['Massimiliano', 'Costantini', 'Alessandra']),
        isEmpty,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('impostazioni col testo al 200%', (tester) async {
    await pump(tester, const Size(360, 780));
    await openHomeSettings(tester);
    expect(splitWords(tester, ['Votanti', 'Candidati', 'Almeno']), isEmpty);
  });
}

/// L'ingrandimento del testo di Android 14+ al 200%: non lineare, i
/// caratteri piccoli raddoppiano, quelli grandi crescono meno (tabella di
/// `FontScaleConverterFactory`, interpolata come fa Android). Col fattore
/// lineare dei test il difetto BUG-029 non si vedeva.
class AndroidTextScaler200 extends TextScaler {
  const AndroidTextScaler200();

  static const _sp = [8.0, 10, 12, 14, 18, 20, 24, 30, 100];
  static const _dp = [16.0, 20, 24, 26, 30, 34, 36, 38, 100];

  @override
  double scale(double fontSize) {
    if (fontSize <= _sp.first) return fontSize * 2;
    for (var i = 1; i < _sp.length; i++) {
      if (fontSize <= _sp[i]) {
        final t = (fontSize - _sp[i - 1]) / (_sp[i] - _sp[i - 1]);
        return _dp[i - 1] + (_dp[i] - _dp[i - 1]) * t;
      }
    }
    return fontSize;
  }

  @override
  double get textScaleFactor => 2;

  @override
  TextScaler clamp({double minScaleFactor = 0, double maxScaleFactor = 1e9}) =>
      maxScaleFactor < 2 ? TextScaler.linear(maxScaleFactor) : this;

  @override
  bool operator ==(Object other) => other is AndroidTextScaler200;

  @override
  int get hashCode => 200;
}
