# 🎨 Voto Tracker — Design System

Token UI e regole di stile. Responsabilità unica: **come deve apparire** l'app.
Fonte tecnica: `lib/theme/app_theme.dart` e `AppDimensions` in
`lib/utils/app_constants.dart`.

> **Regola d'oro:** niente valori hardcoded nei widget. Colori dal `ColorScheme`
> (o `CandidatePalette` / `TrendColors`), spaziature da `AppSpacing`, raggi da
> `AppShapes`, testi dal `textTheme` e dai file ARB via `context.l10n`.
> `test/design_tokens_test.dart` fallisce se in `lib/widgets` o `lib/screens`
> compaiono `Colors.*` (tranne `transparent`), `fontSize`, `EdgeInsets`,
> `SizedBox` o `BorderRadius.circular` con numeri.

## 0. UI Constitution: identità ed eccezioni

L'app segue la UI Constitution di Mad Town (vedi `CLAUDE.md`). Qui le nove righe
d'identità, ricavate dalle scelte già fatte (UI-012, FIX-015, FIX-017), e le
deroghe dichiarate. Verifica del 30/12/2026: tredici punti confrontati, esito in
UI-013 sulla board.

```text
Product character: il verbale dello scrutatore, carta e grafite, preciso e calmo
Density: balanced
Geometry: soft (rettangoli morbidi, nessuna pillola dove non serve)
Accent behavior: restrained (grafite; il colore saturo è solo dei candidati)
Motion character: precise
Primary domain pattern: CounterRow + UndoBar (righe di conteggio con + pieno da 56 dp)
Identity face: Bitter, 600/700, per titoli e numeri focali
Identity field: il riepilogo in cima alla Home (primaryContainer grafite, ocra senza vincitore)
Signature gesture: il + che segna una stanghetta, come sul foglio dello scrutatore
Distinctive visual behavior: l'esito come un timbro sul verbale
Tones and accent: background-canvas = surface carta 0xFFF6F1E6 (scuro 0xFF1B1A17),
  background-surface = card, accent-default = primary grafite, field-default = primaryContainer
```

Eccezioni dichiarate (decisioni di Cioti, non da correggere):

- **Annulla sempre presente** (FIX-017, poi UI-016): la Constitution vuole la
  barra Annulla sospesa che compare col primo voto; qui Annulla vive sempre
  nell'isola in fondo, spento finché non c'è un voto, così non sposta niente e
  non copre l'ultima riga. L'isola unisce Annulla e la navigazione: è una sola
  superficie sospesa al posto della NavigationBar, con le stesse regole
  (indicatore unico che scivola, etichette visibili, stesso ordine ovunque).
- **Timbro in maiuscolo spaziato** ("ELETTO", "VITTORIA MATEMATICA") nel riepilogo,
  nell'immagine e nel proiettore: è il timbro di UI-012. Altrove sentence case.
- **Pressione**: inchiostro Material al posto della scala 0,97, perché i + non devono
  muoversi sotto il dito (FIX-015).
- **Icone**: Material Symbols a contorno, come la Constitution chiede su Android;
  la tabella `icone.md` decide il concetto (Condividi = share, Esporta = download,
  Importa = upload, Elimina = delete_outline).
- **Riordino del proiettore** con curva `easeInOutCubic` sulla durata
  `AppMotion.surface` invece di una molla.

Movimento: durate solo da `AppMotion` (`lib/theme/app_motion.dart`) e sempre con
`AppMotion.of(context, …)`, che le azzera con "Rimuovi animazioni". Vibrazione: un
impulso breve sul +, mai su −, Annulla, Ripeti. Il PDF usa solo caratteri nel
pacchetto (`test/offline_test.dart`). Il grafico Andamento compare dalla terza scheda.

## 1. Colore

- **Identità "Scheda" (UI-012):** carta calda e grafite, come il verbale dello
  scrutatore. `AppTheme.brandScheme` (light e dark, `ThemeMode.system`) parte
  dal seed grafite `0xFF33353A` (variante `neutral`) e ridefinisce superfici
  carta (`0xFFF6F1E6` in chiaro, `0xFF1B1A17` in scuro), primario grafite
  (carta `0xFFECE6DA` in scuro), `primaryContainer` grafite per l'esito come un
  timbro, `tertiaryContainer` ocra per gli esiti senza vincitore. Il colore
  saturo resta **solo ai candidati**: niente rossi, blu o viola d'interfaccia.
- **Colore dinamico** (`dynamic_color`, **default spento** da UI-012): se
  l'utente lo accende, su Android 12+ lo schema nasce dal primario dello sfondo
  con la variante `tonalSpot`; carattere e forme restano quelli del brand. I
  temi si leggono con `context.read<AppThemes>()` (es. il proiettore usa
  sempre `dark`).
- Usa **sempre** i ruoli del `ColorScheme`: `surface*`, `onSurface*`,
  `outline*`, `primary*`, `secondaryContainer`, `error*`.
- **Candidati:** `CandidatePalette` (`lib/theme/candidate_palette.dart`), 8 colori
  HCT tono 52 croma 70, contrasto ≥ 3:1 su entrambe le superfici; bianche
  `0xFF8B8B8B`, nulle `0xFF6A6A6A`. Testo sopra: `CandidatePalette.onColor`.
- **Swing:** `TrendColors.of(context)` (ThemeExtension): `positive` verde HCT,
  `negative` = `colorScheme.error`.

## 2. Forma (border radius) — `AppShapes`

| Token | Valore | Uso |
|:--|:--:|:--|
| `extraSmall` | 4 | barre di avanzamento |
| `small` | 8 | badge, chip dei grafici |
| `medium` | 12 | pill del rank, box informativi |
| `large` | 16 | card (UI-012), pulsanti della lettura schede |
| `largeIncreased` | 20 | indicatore delle tab |
| `extraLargeCard` | 24 | barra delle tab |
| `extraLarge` | 28 | dialog |

## 3. Spaziatura e dimensioni — `AppSpacing`, `AppTouch`

Scala a multipli di 4: `xs` 4 · `s` 8 · `m` 12 · `l` 16 · `lPlus` 20 · `xl` 24 ·
`xxl` 32 · `xxxl` 48; `bottomBarClearance` 80 in fondo alle liste.
Area di tocco minima `AppTouch.minTarget` = 48 dp (verificata da
`androidTapTargetGuideline` nei test). Breakpoint `AppDimensions.compactBreakpoint`
= 600 dp (isola sotto, NavigationRail sopra). Le dimensioni dei grafici
restano in `AppDimensions`.

## 3.1 Accessibilità

- Testo al 200% senza overflow (`test/accessibility_test.dart`): righe con testo
  variabile in `Expanded`/`Flexible`.
- Etichette parlate: conteggio voti per candidato, "+"/"−" con il nome, reset
  come pulsante con azione long press.
- Edge-to-edge: barre di sistema trasparenti; inset gestiti da AppBar,
  `SafeArea` e barra dei controlli.

## 4. Tipografia

`Typography.material2021()` (black per light, white per dark). **Bitter**
(`AppTheme.displayFont`, asset in `assets/fonts`, licenza OFL registrata nella
pagina delle licenze) per `display*`, `headline*` e `titleLarge`, peso 700:
titoli, nomi nelle tessere e numeri grandi. Il resto (corpo, etichette, nomi
nelle righe) resta il carattere di sistema. Titolo AppBar `titleLarge`, titoli
dialog `headlineSmall`. Non impostare `fontSize` arbitrari: parti dal
`textTheme` del contesto.

## 5. Componenti (override nel tema)

Già tematizzati centralmente — **non** ridefinirli inline nei widget: AppBar
(piatta, centrata, senza tint), Card (bordo `outlineVariant`, elevation 0),
Dialog, bottoni (Elevated/Filled/Text/Outlined), input (filled, senza
bordo a riposo, bordo `primary` al focus), FAB, Slider, Switch, Divider,
SnackBar (floating, `inverseSurface`).

## 5.1 Home (ridisegno R1-R7)

- Righe di conteggio: 84 dp di altezza minima (64 per bianche e nulle),
  pallino del candidato da 40 dp con la posizione, + pieno da 56 dp
  (`IconButton.filled`), − standard con area da 48 dp, voti in cifre
  tabellari in un riquadro da 48 dp.
- Il + è l'unico elemento pieno della riga; bianche e nulle usano il +
  tonale. Il + dei candidati usa la variante **Material 3 Expressive**
  (`IconButtonTheme` con `StyleVariant.material3Expressive` solo attorno al +,
  `ButtonSizeVariant.medium`, `ButtonShapeVariant.square`): quadrato morbido
  che cambia forma alla pressione senza cambiare posto (UI-012).
- Sotto percentuale e tendenza, le **stanghette** a gruppi di cinque
  (`TallyMarks`, 14 dp, colore del candidato) al posto della barretta della
  quota: altezza fissa per qualunque numero di voti, tremolio fisso per
  posizione, puntini quando i gruppi non entrano (il numero è sempre accanto).
- Con un eletto il riepilogo mostra il **bollino a biscotto** (`WinnerSeal`,
  `MaterialShapes.cookie12Sided`, 56 dp) nel colore del vincitore con la
  spunta e un anello del colore del testo; le due righe di testo gli lasciano
  posto in larghezza, l'altezza non cambia. Numero delle schede in
  `displaySmall`. L'ordine delle righe non cambia mai: la classifica sta nel pallino.
- Riepilogo su `surfaceContainerHigh`; esito su `primaryContainer`
  (`tertiaryContainer` se senza vincitore) con tutto il testo `on*Container`.
- Isola in fondo sul telefono (UI-016, sotto 600 dp e in verticale): una sola superficie sospesa (`surfaceContainerHigh`, raggio 28, bordo `outlineVariant`, alta 64 dp, a 12 dp dai lati e dal fondo più l'area sicura) al posto della barra Annulla e della NavigationBar. A sinistra Annulla col nome in grassetto su due righe ("Annulla" / "Sara Verdi") e Ripeti (quadrato 48 dp, bordo `outline`), poi Archivio e Scrutinio con un solo indicatore che scivola. Scrutinio è l'ultima a destra: sotto la colonna dei + sta solo la voce già scelta, che toccata non fa niente. Nell'Archivio al posto di Annulla c'è "Nuovo scrutinio" (niente pulsante sospeso sopra l'isola). Le etichette restano su una riga e si fermano a 14 punti; il nome di Annulla si ferma a 1,3x e si accorcia come prima ("M. Bianchi", poi il cognome), mai coi puntini. Lo spazio in fondo alle liste si calcola una volta (`IslandScope`), il contenuto sfuma dietro l'isola senza prendere tocchi, gli avvisi compaiono sopra. In orizzontale, su tablet e nella Lettura schede resta la barra Annulla fissa di UI-015 (`UndoBar`) con la NavigationRail.
- Niente `iconButtonTheme` con `foregroundColor`: renderebbe grigia l'icona
  delle IconButton piene.

## 5.2 Altre schermate (ridisegno S1-S7)

- `VoteStackedBar` è l'unica barra dei voti: 12 dp in Home, 6 dp nelle righe
  dell'Archivio, 8 dp in Lettura schede e in Condividi, 12 dp nel proiettore.
  Ordine: classifica, poi bianche e nulle; il resto è `surfaceContainerHighest`.
- Impostazioni: gruppi con titolo `titleSmall` in `primary`, contatori − / +
  con `IconButton.outlined` e campo da 88 dp. Pagina intera sotto 600 dp,
  finestra da 560 dp sopra. Salva pieno; diventa "Salva e azzera" su `error`
  quando si perderebbero voti.
- Lettura schede: tessere 88–300 dp, nome `headlineSmall` (`headlineMedium`
  da 160 dp), voti in un riquadro piccolo nell'angolo e stanghette da 24 dp in
  fondo (UI-012); bianche e nulle `OutlinedButton` da 72 dp.
- Proiettore: tema scuro, righe 56–160 dp su `surfaceContainer` con la quota
  in colore al 45%; primo posto su `primary`.
- Colori dei candidati scelti solo da `CandidatePalette.candidates`, cerchi
  da 36 dp in aree da 48 dp.

## 5.3 Condivisioni e grafici (C1-C6)

- Tutti gli export partono da una sola `ResultsSnapshot` e formattano con
  `ExportFormat`: virgola decimale in italiano, variazioni "+6,7 punti" con
  il segno sempre scritto, date "12 novembre 2026, 10:28", file
  "Titolo - AAAA-MM-GG.ext".
- Immagine: 540 × 675 dp catturati a 2x, tema scuro, righe 36–64 dp con barra
  da 8 dp, al massimo quante ne entrano e poi "+N altri".
- PDF: A4 verticale, schema chiaro (`PdfPalette`), esito su
  `primaryContainer` (`tertiaryContainer` senza vincitore), una sola tabella
  dei risultati; firme solo a scrutinio completo.
- Grafici: linee a gradini (mai curve), tacche intere con passo 1/2/5,
  `FilterChip` come legenda; Confronto a barre con tacca sul precedente.

## 5.4 Icona e splash (I1-I5)

- Icona "Stanghette": quattro stanghette carta `#F6F1E6` e la diagonale ocra
  `#B08A2E` su grafite `#33353A` (primary chiaro dell'identità "Scheda",
  UI-012), nel quadro da 108 dp con tutto dentro la zona sicura (raggio 33).
  Livello monocromatico per le icone a tema. Geometria e colori solo in
  `scripts/make_icons.py`.
- Debug: banda ambra `#FFC857` con "DEBUG" in basso.
- Splash: fondo `surface` (carta `#F6F1E6` / `#1B1A17`), uguale alla finestra e
  all'app, quindi nessun salto di colore all'avvio. Al centro la stessa icona
  su cerchio grafite in chiaro e in scuro. Niente animazione né logo in basso.

## 6. Regole pratiche

- Nuovo testo visibile → aggiungilo a `lib/l10n/app_en.arb` e `app_it.arb`,
  rigenera con `flutter gen-l10n` e usalo via `context.l10n`.
- Nuovo padding/raggio → usa il token più vicino di `AppSpacing`/`AppShapes`;
  una dimensione specifica (es. altezza di un grafico) va in `AppDimensions`.
- Nuovo colore → derivalo dal `ColorScheme`; se serve un colore-dato (es. nuova
  categoria di scheda), documenta la scelta qui.
- Il PDF (`PdfExportService`) prende i colori dallo schema chiaro dell'app
  con `PdfPalette.fromScheme`: segue anche il colore dinamico.
