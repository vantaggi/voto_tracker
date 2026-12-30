# Voto Tracker — istruzioni per Claude

Leggi prima `README.md` (Master Brain Index, Regole Assolute, ordine di lettura dei docs).
Questo file aggiunge solo comandi, definizione di "fatto" e trappole già pagate.

## Interfaccia: UI Constitution

Il lavoro sull'interfaccia segue la UI Constitution di Mad Town: copia leggibile in
`conoscenza/ui-constitution/` del repo `Mad-Town/mad-town` (parti da `LEGGIMI.md`,
poi `README.md`), originale https://claude.ai/artifact/8DhrtZW85wiHTsfw1vmXSn.
Se non riesci ad aprirla, fermati e chiedila: non disegnare a memoria.
L'identità del progetto (le nove righe), i token e le eccezioni dichiarate sono in
`docs/DESIGN_SYSTEM.md` § 0: vincono sui valori di esempio della Constitution.
Prima di un cambio visivo: piano breve (gerarchia, stati, movimento, accessibilità,
conflitti con le regole), bozze con difesa e accusa, poi la scelta di Cioti.

## Comandi

```bash
flutter pub get
flutter gen-l10n            # dopo ogni modifica a lib/l10n/*.arb
flutter analyze             # deve dire "No issues found!"
flutter test                # i golden (test/home_golden_test.dart) girano solo su Linux
flutter test --update-goldens test/home_golden_test.dart   # solo per cambi visivi voluti
dart format <file toccati>
flutter build apk --debug   # solo sul PC (nel cloud manca l'Android SDK)
```

Nel cloud Flutter non è preinstallato: scarica lo stable da
`https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json` in `/tmp/flutter`.

## Fatto = verificato

- `flutter analyze` pulito, sempre.
- I test sono grandi quanto la modifica. Le modifiche piccole chieste insieme si fanno tutte e si
  provano una volta sola, con i soli file di test della parte toccata
  (`flutter test test/nome_test.dart ...`).
- `flutter test` intero quando la modifica è grossa, quando cambia qualcosa che usano tutti
  (forma dei dati salvati, motore dello scrutinio, librerie, token e componenti comuni),
  sempre prima di una release e almeno una volta a settimana (se l'ultimo giro intero scritto in
  `CHANGELOG.md`, nel commit o in una PR ha più di 7 giorni, il prossimo lavoro lo fa).
- I test lunghi (suite intera, golden, `integration_test` sul telefono o sull'emulatore) girano in
  background mentre si va avanti con altro; prima di dire "fatto" se ne legge l'esito.
- Nel commit o nella PR: comando, esito e cosa non è stato provato.
- Cambi visivi: golden rigenerati e guardati, non solo aggiornati.
- `docs/BOARD.md`, `CHANGELOG.md` e, se sposti file, `docs/STRUCTURE.md` aggiornati nella stessa PR.
- Quello che serve provare a mano sul telefono va elencato nella PR.

## Trappole note

- Import Material da `package:material_ui/material_ui.dart`, mai `package:flutter/material.dart`
  (deprecato da Flutter 3.47).
- Delegate di localizzazione: sempre `appLocalizationsDelegates` (`lib/l10n/l10n_delegates.dart`).
  Quelli generati da gen-l10n con `material_ui` fanno ignorare l'italiano.
- `flutter pub get` e le build riscrivono i registranti in `windows/`, `linux/`, `macos/` e
  riformattano `lib/l10n/app_localizations*.dart`: se cambia solo l'ordine o la formattazione,
  ripristinali con `git checkout` prima di committare.
- Build di debug Android: package `com.cioti.voto_tracker.debug`, convive con la release.
  Mai disinstallare la release dal telefono per provare: si perdono gli scrutini salvati.
- `android/gradle.properties` ha `kotlin.incremental=false`: serve con il progetto su D: e la
  pub cache su C: (Windows).
- Chiave di firma della release: non è nel repo. Sta in OneDrive di Cioti
  (`Documenti\Key-ANDROID\VotoTracker\`), vedi "Chiave di firma" in `PLAY_STORE_LISTING.md`.
  Mai generarne una nuova né stampare le password di `key.properties`.
