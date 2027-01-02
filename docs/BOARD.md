# 🗳️ Voto Tracker — Project Board

Source of Truth per task, idee e avanzamento. Leggibile da umani e IA.
Se un'informazione può stare qui, **non creare un nuovo `.md`**: il BOARD è
l'unico posto dove vive lo stato dei task.

## 🚀 Stato Corrente: v2.3.0 (prima pubblicazione sul Play Store)

**Versione:** `2.3.0+9` (2.2.0+8 attiva nel test chiuso dal 31/12), gratuita e senza premium (decisione del 24/12) · **Scadenza:** Google chiude l'account sviluppatore il 20/2/2027 se non pubblica nulla · **Ultimo aggiornamento:** 2026-12-31

L'app è funzionante e pubblicabile. Backlog Wave 1/1.1/2 completato: kit
documentale, audit & bugfix, test, redo, performance e i18n IT/EN.

## 🎯 Wave 1 — Fondamenta AI-driven (giugno 2026)

| ID | Task | Status | Priorità | Rischio | Stima | Target |
|:--|:--|:--:|:--:|:--:|:--:|:--:|
| DOC-001 | **README come Master Brain Index** (AI Guide + Regole Assolute) | ✅ Fatto | 🔴 Alta | 🟢 Basso | - | 2026-06-07 |
| DOC-002 | **docs/STRUCTURE, PROJECT_GUIDE, DESIGN_SYSTEM, CONVENTIONAL_COMMITS** | ✅ Fatto | 🔴 Alta | 🟢 Basso | - | 2026-06-07 |
| DOC-003 | **CHANGELOG.md** (Keep a Changelog + semver) | ✅ Fatto | 🟡 Media | 🟢 Basso | - | 2026-06-07 |
| INFRA-001 | **Flotta subagent** in `.claude/agents/` | ✅ Fatto | 🟡 Media | 🟢 Basso | - | 2026-06-07 |
| INFRA-002 | **Script di versioning manuale** (`scripts/bump_version.py`) | ✅ Fatto | 🟡 Media | 🟢 Basso | - | 2026-06-07 |
| INFRA-003 | **Rimosso il workflow CI `auto-version.yml`** (ghost version su ogni push) | ✅ Fatto | 🟡 Media | 🟢 Basso | - | 2026-06-07 |

## 🐞 Wave 1.1 — Audit & Bugfix (giugno 2026)

Esito dell'audit del codice + `dart analyze` (31 issue → 0).

| ID | Task | Status | Priorità | Rischio | Stima | Target |
|:--|:--|:--:|:--:|:--:|:--:|:--:|
| FIX-001 | **PDF export: classifica ordinata** (usava ordine originale) | ✅ Fatto | 🔴 Alta | 🟢 Basso | - | 2026-06-07 |
| FIX-002 | **Dispose dei controller** nel dialog di rinomina (leak) | ✅ Fatto | 🟡 Media | 🟢 Basso | - | 2026-06-07 |
| FIX-003 | **Clamp `totalVoters`/`participants`** nel costruttore `Settings` | ✅ Fatto | 🟡 Media | 🟢 Basso | - | 2026-06-07 |
| FIX-004 | **`winnerLabel` centralizzato + dicitura accurata** (no duplicazione) | ✅ Fatto | 🟡 Media | 🟢 Basso | - | 2026-06-07 |
| FIX-005 | **Azzera gli issue dell'analyzer** (`withValues`, codice morto, lint) | ✅ Fatto | 🟢 Bassa | 🟢 Basso | - | 2026-06-07 |

## 🔭 Wave 2 — Backlog candidato (idee, non pianificate)

| ID | Task | Status | Priorità | Rischio | Stima | Note |
|:--|:--|:--:|:--:|:--:|:--:|:--|
| FEAT-001 | **Internazionalizzazione reale IT/EN** (`flutter_localizations` + ARB) | ✅ Fatto | 🟡 Media | 🟡 Medio | - | ARB IT/EN, `context.l10n`, toggle lingua; 4 test l10n. Da verificare a runtime |
| REFACTOR-003 | **Rimuovere le costanti `AppStrings` UI ora superate da l10n** | ✅ Fatto | 🟢 Bassa | 🟢 Basso | - | `AppStrings` ridotto a 10 semi-dati non localizzati |
| FEAT-003 | **Esporre export CSV/JSON in UI** | ✅ Fatto | 🟡 Media | 🟢 Basso | - | `DataExportService` + voci nel menu di export |
| REFACTOR-001 | **Centralizzare le stringhe UI** di screen e widget in `AppStrings` | ✅ Fatto | 🟢 Bassa | 🟢 Basso | - | home_page, settings, proiettore, card, charts |
| REFACTOR-002 | **Localizzare le superfici di export** (PDF, social card, share text) | ✅ Fatto | 🟢 Bassa | 🟢 Basso | - | `ExportLabels` risolto da `context.l10n` e iniettato nei servizi |
| TEST-001 | **Test unitari su `ScrutinyProvider`** (vote-log, vincitore, undo) | ✅ Fatto | 🔴 Alta | 🟢 Basso | - | 14 test in `test/`, tutti verdi |
| FEAT-002 | **Redo** | ✅ Fatto | 🟢 Bassa | 🟢 Basso | - | Redo-stack nel provider; il pulsante UI esistente ora funziona |
| PERF-001 | **Aggiornamento incrementale dei voti** (no replay a ogni tap) | ✅ Fatto | 🟢 Bassa | 🟢 Basso | - | Da O(voti) a O(candidati) per voto; replay solo su load/reset |

## 🧱 Wave 3 — Modernizzazione, Fase 1: Fondamenta (novembre 2026)

Spec: `specs/fase-1-fondamenta.md`. Piano completo nel documento di modernizzazione.

| ID | Task | Status | Priorità | Rischio | Stima | Note |
|:--|:--|:--:|:--:|:--:|:--:|:--|
| INFRA-005a | **Migrazione a `material_ui` / `cupertino_ui`** (Flutter 3.47+) | ✅ Fatto | 🔴 Alta | 🟡 Medio | - | Corretto bug: italiano non riconosciuto con i delegate generati |
| INFRA-005b | **`flutter_lints` 6** + `dart fix` | ✅ Fatto | 🟡 Media | 🟢 Basso | - | |
| INFRA-005c | **Dipendenze minori** aggiornate, SDK `^3.13.0` | ✅ Fatto | 🟡 Media | 🟢 Basso | - | |
| INFRA-005d | **Major:** share_plus 13, file_picker 13, wakelock_plus 1.8, fl_chart 1.3 | 🏗️ In corso | 🟡 Media | 🟡 Medio | - | Codice migrato; da verificare a mano in locale (export, import, grafici, build Android) |
| REFACTOR-004a | **Wakelock fuori dal `build`** con conteggio delle richieste | ✅ Fatto | 🟡 Media | 🟢 Basso | - | `KeepScreenOn` + `WakelockService` |
| REFACTOR-004b | **`ExportController`** + `export_sheet.dart` | ✅ Fatto | 🟡 Media | 🟢 Basso | - | `home_page.dart` 167 → 77 righe |
| REFACTOR-004c | **Split dei widget** sopra 200 righe | ✅ Fatto | 🟢 Bassa | 🟢 Basso | - | Golden della Home invariati |
| DOC-004 | **Docs allineate** (testi da ARB, `material_ui`, nuova struttura) | ✅ Fatto | 🟢 Bassa | 🟢 Basso | - | |

## 🌙 Wave 4 — Modernizzazione, Fasi 2-4 (notte 11→12 novembre 2026)

Spec: `specs/notte-2026-11-11.md`. Fatto nel cloud con Flutter 3.50; la prova sul
telefono resta da fare (vedi PR).

| ID | Task | Status | Priorità | Rischio | Stima | Note |
|:--|:--|:--:|:--:|:--:|:--:|:--|
| DOC-005 | **`CLAUDE.md` del repo** | ✅ Fatto | 🟡 Media | 🟢 Basso | - | Comandi, definizione di fatto, trappole note |
| UI-001 | **Colore dinamico** (`dynamic_color`) con ripiego indigo | 🏗️ In corso | 🔴 Alta | 🟡 Medio | - | Interruttore in Impostazioni → Aspetto; da provare su Android 12+ |
| UI-002 | **Palette candidati HCT**, contrasto ≥ 3:1 in light e dark | ✅ Fatto | 🟡 Media | 🟢 Basso | - | Nero puro delle nulle 1.2 → grigio scuro al caricamento |
| UI-003 | **Token** `AppSpacing` / `AppShapes` / `AppTouch`, `TrendColors` | ✅ Fatto | 🟡 Media | 🟢 Basso | - | `test/design_tokens_test.dart` blocca i letterali |
| UI-004 | **Edge-to-edge, Semantics, testo grande** | 🏗️ In corso | 🟡 Media | 🟡 Medio | - | Test con textScaler 2.0; da provare con TalkBack e Android 15 |
| REFACTOR-005 | **`ScrutinyEngine`** puro in `lib/domain/` | ✅ Fatto | 🔴 Alta | 🟡 Medio | - | Magic number ora solo fra candidati reali |
| REFACTOR-006 | **`ScrutinyRepository`** schema v2 + migrazione v1 | 🏗️ In corso | 🔴 Alta | 🔴 Alto | - | Test con dati 1.2; da provare aggiornando sopra una debug con dati |
| FEAT-004 | **Archivio scrutini** (nuovo, duplica, riapri, rinomina, elimina) | ✅ Fatto | 🔴 Alta | 🟡 Medio | - | |
| UI-005 | **Navigazione adattiva** Scrutinio / Archivio | ✅ Fatto | 🟡 Media | 🟢 Basso | - | NavigationBar < 600 dp, NavigationRail sopra |
| FEAT-005 | **Regole**: relativa, assoluta, quorum di affluenza | ✅ Fatto | 🟡 Media | 🟡 Medio | - | Esiti Ballottaggio / Quorum non raggiunto |
| FEAT-006 | **Lettura scheda** | ✅ Fatto | 🟡 Media | 🟢 Basso | - | Protezione dai doppi tocchi (350 ms) |
| DOC-006 | **Docs allineate** alla Wave 4 | ✅ Fatto | 🟢 Bassa | 🟢 Basso | - | |
| FEAT-007 | **Widget home screen / Quick Settings tile** | 📅 Pianificato | 🟢 Bassa | 🟡 Medio | - | Codice nativo: rimandato alla 2.1 (piano master, decisione D1) |
| FIX-006 | **Dialog modifica candidato:** controller liberati prima della fine dell'animazione | ✅ Fatto | 🔴 Alta | 🟢 Basso | - | Schermo rosso sul telefono alla prima prova; riprodotto e coperto da `test/edit_candidate_dialog_test.dart` |

## 🧭 Wave 5 — Piano master v2.0, passi P3-P11 (12 novembre 2026)

Piano: documento "Voto Tracker — Piano master del refactor (v2.0)", approvato
("Ok tutto") il 12/11. Fatto nel cloud; la prova sul telefono è il passo P13.

| ID | Task | Status | Priorità | Rischio | Stima | Note |
|:--|:--|:--:|:--:|:--:|:--:|:--|
| PERF-002 | **Salvataggi raggruppati** (P3) | ✅ Fatto | 🟡 Media | 🟡 Medio | - | 300 ms; salvataggio forzato quando l'app esce dal primo piano |
| FEAT-009 | **Nomi predefiniti localizzati** (P4) | ✅ Fatto | 🟢 Bassa | 🟢 Basso | - | Rinomina i predefiniti solo se lo scrutinio non ha schede |
| REFACTOR-007 | **Via `winner`/`winnerLabel`** dal provider (P5) | ✅ Fatto | 🟢 Bassa | 🟢 Basso | - | L'esito passa solo da `winnerStatus` + `winnerName` |
| FEAT-010 | **PDF con esito e colori del tema** (P6) | 🏗️ In corso | 🟡 Media | 🟢 Basso | - | `PdfPalette`; da guardare un PDF vero sul telefono |
| FEAT-011 | **Esporta / importa archivio** (P7) | 🏗️ In corso | 🔴 Alta | 🟡 Medio | - | JSON via Condividi; da provare il giro completo sul telefono |
| UI-006 | **Archivio a due colonne** sui tablet (P8) | ✅ Fatto | 🟢 Bassa | 🟢 Basso | - | Da 720 dp |
| UI-007 | **Proiettore accessibile** (P9) | ✅ Fatto | 🟡 Media | 🟢 Basso | - | Corretto overflow a 360 dp con testo grande |
| FEAT-008 | **Liste di candidati e impostazioni predefinite** (P10) | ✅ Fatto | 🟡 Media | 🟡 Medio | - | Niente "voto di lista": liste da riusare per nuovi scrutini |
| TEST-002 | **Test d'integrazione** sul dispositivo (P11) | 🏗️ In corso | 🟡 Media | 🟢 Basso | - | Scritto; da lanciare sul telefono (P13) |

## 🏠 Wave 6 — Ridisegno della Home e delle altre schermate (12 novembre 2026)

Piano: documento "Voto Tracker — Ridisegno della Home" (50 giri di critica e
bozze), approvato ("ok tutto ma fallo subito su PR 3") il 12/11. Poi
"Voto Tracker — Ridisegno delle altre schermate", approvato ("ok tutto") il 12/11.
Poi "Voto Tracker — Ridisegno di condivisioni e grafici", approvato ("ok
tutto") il 12/11, e "Voto Tracker — Icona e splash screen", approvato ("ok
tutto") il 12/11.

| ID | Task | Status | Priorità | Rischio | Stima | Note |
|:--|:--|:--:|:--:|:--:|:--:|:--|
| UI-008 | **Ridisegno della Home** (R1-R7) | 🏗️ In corso | 🔴 Alta | 🟡 Medio | - | Fatto nel cloud, golden guardati; da provare sul telefono insieme a P13 |
| UI-009 | **Ridisegno delle altre schermate** (S1-S7, decisioni D1-D6) | 🏗️ In corso | 🔴 Alta | 🟡 Medio | - | Impostazioni, Archivio, Lettura schede, Proiettore, Condividi, Modifica candidato. Fatto nel cloud, rese guardate; da provare sul telefono |
| FIX-012 | **Impostazioni non cancellano più nomi e colori** (S1) | 🏗️ In corso | 🔴 Alta | 🟢 Basso | - | Cambiare il numero di candidati teneva solo i voti a zero ma azzerava anche i nomi; ora restano, con avviso "Salva e azzera" |
| UI-010 | **Condivisioni e grafici** (C1-C6, decisioni D1-D6) | 🏗️ In corso | 🔴 Alta | 🟡 Medio | - | Immagine 4:5, PDF "Verbale dei risultati", CSV per Excel italiano, JSON reimportabile, grafici Andamento e Confronto. Rese guardate; da provare sul telefono (condividere, stampare, aprire in Excel) |
| UI-011 | **Icona "Stanghette" e splash screen** (I1-I5, decisioni D1-D5) | ✅ Fatto | 🟡 Media | 🟢 Basso | - | Icona adaptive con livello a tema, debug con banda "DEBUG" e nome "Voto Tracker debug", splash Android 12+ e precedenti in chiaro e scuro, icone web/iOS/Play Store. Build di debug provata sul telefono il 12/11: icona con banda e splash scuro giusti |
| FIX-013 | **Andamento: candidati con lo stesso nome** (C5) | 🏗️ In corso | 🟡 Media | 🟢 Basso | - | La storia era per nome e due omonimi diventavano una linea; ora è per posizione |
| FIX-014 | **Home: i + saltavano al primo voto** | ✅ Fatto | 🔴 Alta | 🟢 Basso | - | Trovato sul telefono il 12/11: lista su di ~60 dp al primo voto, 19 tocchi su 20 persi. Riepilogo ora di altezza fissa; test `al primo voto i + non si spostano` |
| FIX-015 | **Home: i tasti si spostavano durante lo scrutinio** | ✅ Fatto | 🔴 Alta | 🟢 Basso | - | Segnalato il 13/11: il riepilogo cresceva alla vittoria matematica e a fine scrutinio, la tendenza andava a capo sotto i 400 dp. Riepilogo e righe ora ad altezza fissa; test `home_stable_layout_test.dart` (rosso prima, verde dopo) |
| FIX-016 | **Riepilogo: "In testa" con un pareggio** | ✅ Fatto | 🟡 Media | 🟢 Basso | - | Trovato sul telefono il 13/11: con un voto a testa diceva "In testa" al primo inserito. Ora conta tutti quelli col massimo; test `pareggio in testa con un voto a testa` |
| FIX-017 | **Annulla: barra fissa al posto della pillola** | ✅ Fatto | 🟡 Media | 🟢 Basso | - | Richiesta del 13/11: la pillola era grande e in mezzo. Scelta la bozza C fra tre (bozze e confronto in project files `annulla/`). Test `barra Annulla: sempre presente…` e `…lontani dalla colonna dei +` |
| UI-012 | **Identità visiva "Scheda"** (carta e grafite, Bitter, stanghette, tocchi Material 3 Expressive) | 🏗️ In corso | 🟡 Media | 🟢 Basso | - | Richiesta del 24/12 ("sembra fatta con l'IA?"). Scelta fra tre direzioni dopo tre giri difesa/accusa (bozze in project files `identita/`). Colore di sistema spento di default. Icona e splash in grafite e ocra (scelta A fra tre bozze). Test `identity_test.dart`, golden rigenerati; da provare sul telefono |
| FIX-018 | **Home in orizzontale: una riga sola visibile** | ✅ Fatto | 🟡 Media | 🟢 Basso | - | Visto sul telefono il 13/11 provando FIX-017: in orizzontale riepilogo e barra coprivano quasi tutto. Due colonne sotto 500 dp di altezza; test `telefono in orizzontale: riepilogo accanto alla lista` |
| BUG-019 | **Tutte schede bianche: "Eletto" con 0 voti** | ✅ Fatto | 🔴 Alta | 🟢 Basso | - | Caccia ai bug del 24/12: a scrutinio chiuso senza voti validi vinceva il primo in lista. Ora è pareggio; test `bug_hunt_test.dart` |
| BUG-020 | **Ripeti oltre le schede attese** | ✅ Fatto | 🟡 Media | 🟢 Basso | - | Annulla, riduci le schede attese, Ripeti: "3 di 2". Ripeti ora si ferma a scrutinio completo |
| BUG-021 | **Schede attese sotto le contate** | ✅ Fatto | 🟡 Media | 🟢 Basso | - | Le impostazioni accettavano 10 schede con 13 già contate (rimanenti negativi). Il minimo ora è il contato, con avviso nel campo |
| BUG-022 | **Esporta/importa candidati: bianche e nulle diventavano candidati** | ✅ Fatto | 🟡 Media | 🟢 Basso | - | L'export perdeva il tipo; file vuoti o rotti fallivano in silenzio. Ora tipo salvato, vecchi file riconosciuti dal nome, messaggio d'errore, 2-8 candidati |
| BUG-023 | **Nomi a capo e "/ 300 sche…"** | ✅ Fatto | 🟡 Media | 🟢 Basso | - | Il nome aveva ~84 dp: "Giulia / Rossi". Righe più strette (pallino 32, margini 12, + 56): a 360 dp nome e cognome stanno su una riga. Il totale del riepilogo si rimpicciolisce invece di troncarsi |
| REL-001 | **Prima pubblicazione 2.1.0 sul Play Store** | 🏗️ In corso | 🔴 Alta | 🟡 Medio | - | Piano "Voto Tracker — Release sul Play Store e premium" (24/12). Fatti: versione 2.1.0+7 (target API 36 da Flutter 3.50), scheda store e risposte per la Console, privacy policy riscritta, screenshot e feature graphic in `store/`, marchio Mad Town Apps in fondo alle Impostazioni (nome sviluppatore in Console: Mad Town Apps). 29/12: test interno pubblicato (2.1.0, codice 7), scheda store e questionari salvati in Console; `PLAY_STORE_LISTING.md` allineato a quanto salvato (descrizione breve di 78 caratteri). 29/12: test chiuso Alpha inviato in revisione (Italia, elenco condiviso "Tester Mad Town", 14 indirizzi dal 30/12). 30/12: 2.2.0+8 per il test chiuso. 31/12: test chiuso approvato, 2.2.0 attiva, elenco a 15 indirizzi; 2.3.0+9 con screenshot rifatti. Restano: caricare 2.3.0 e screenshot, 12 tester × 14 giorni, produzione |
| FEAT-012 | **Premium 0,99 € per un mese (PDF, CSV, JSON)** | 📅 Pianificato | 🟡 Media | 🟡 Medio | - | Rimandato il 24/12: prima uscita gratis, si valuta dopo i download e il commercialista. Progetto nel piano (prepagato 1 mese, Play Billing 8+) |
| FEAT-013 | **Grafici in diretta su Chromecast (premium)** | ⏸️ Sospeso | 🟡 Media | 🟠 Alto | - | Sospeso il 25/12: Cioti non paga la registrazione Cast (5 $), senza la quale il Chromecast non apre la nostra pagina. Su master: CastView + pagina TV con demo (GitHub Pages). App di prova non compilata sul branch `claude/cast-prova-c0`. Per riprendere: registrazione, ID del receiver, compilare l'APK di debug. Spec: `specs/chromecast.md` |
| BUG-024 | **+ disabilitato che sembra rotto** | ✅ Fatto | 🟡 Media | 🟢 Basso | - | A scrutinio completo il blocco grigio pieno sembrava un errore (e nel tema scuro un tasto attivo). Ora contorno vuoto, stessa forma e posto; scelto fra 4 varianti con difesa/accusa |
| UI-013 | **Verifica con la UI Constitution di Mad Town** | 🏗️ In corso | 🟡 Media | 🟢 Basso | - | 30/12: 13 punti confrontati, difesa e accusa. Fatti: PDF senza rete (Roboto nel pacchetto; in release ripiegava su Helvetica), vibrazione solo sul +, maiuscole e Ripeti col nome, icone per concetto, Andamento dalla terza scheda, durate a token e "Rimuovi animazioni", istruzioni e identità in `DESIGN_SYSTEM.md` § 0. Tocco ignorato in lettura schede: variante A2 scelta da Cioti, fatta (targhetta "Già contata" / "Non contata" sul riquadro per 2 s, annuncio al lettore di schermo, blocco di 350 ms su tutti i riquadri; nomi delle tessere fissi col testo grande). Con bozza: sezione Dati, interruttore vibrazione, cifre che scorrono, icona selezionata a contorno |
| UI-017 | **Controllo completo della UI (31/12)** | 🏗️ In corso | 🟡 Media | 🟢 Basso | - | Elenco di 27 voci con la UI Constitution (Claude Doc "Voto Tracker, controllo completo della UI", foto in project files `ui-constitution/controllo-completo/`). Cioti: "modifica tutto, accetto i consigliati". Passo 1 fatto: nessuna parola spezzata a metà (`FitText`; righe dei candidati col nome sopra quando non ci sta, impostazioni a due livelli), riepilogo con l'etichetta sopra e il nome intero sotto, titolo "Impostazioni", foglio Condividi col nome come titolo, titoli delle barre a sinistra. Test `text_fit_test.dart` con i font veri. Passo 2 fatto: Impostazioni dal menu salgono dal basso (`ModalPageRoute`) e si applicano a fine chiusura (via il ritardo di 150 ms), X con modifiche chiede "Scartare le modifiche?", regola di vittoria come riga nome-valore, liste in una riga, Impostazioni dell'app nel menu ⋮ della Home; curve e durate della Constitution in `AppMotion`. Passo 3 fatto: Lettura schede cresce dal suo pulsante e ci rientra (`GrowFromRoute`, N10), la riga dell'archivio cresce nel dettaglio (N6), le finestre crescono da 0,96 verso il punto toccato su un velo (`showAppDialog`, M5), i menu ⋮ si aprono sotto i puntini e crescono dall'angolo (`AnchoredMenuButton`, M1; Elimina dopo un separatore). Test `motion_test.dart`; fotogrammi e GIF in project files `ui-constitution/aperture/implementate/`. Passo 4 fatto: Impostazioni dell'app con tema Automatico/Chiaro/Scuro, sezione Dati (esporta, importa) e interruttore Vibrazione (`AppHaptics`: uno a voto, due a scrutinio completo). Test `app_settings_test.dart`. Passo 5 fatto: "13 di 30 schede" ovunque, "In testa" senza due punti, dettaglio dell'archivio con una sola azione piena, "Percentuale della volta scorsa (facoltativo)", "Bianca"/"Nulla" in Lettura schede. Passo 6 fatto: `NumberRoll` sui voti, proiettore basso sotto i 400 dp, Condividi aperto con rotella oltre 1 s. Test `number_roll_test.dart`, `export_sheet_test.dart`. Passo 7: alto contrasto che segue il telefono (`highContrastTheme`, testo 7:1, bordi 3:1, test in `appearance_test.dart`); riepilogo a fascia sul telefono (scheda sul tablet), in una PR a sé per poterlo togliere se a Cioti non piace; foto in project files `ui-constitution/fascia/implementata/` |
| UI-018 | **Tasti in basso coerenti (31/12)** | ✅ Fatto | 🟢 Bassa | 🟢 Basso | - | Cioti: "manca coerenza nella parte in basso". Scelta B: `UndoIsland` (forma dell'isola, larga come la sua parte sinistra) in Lettura schede, tablet e orizzontale al posto di `UndoBar` (tolta); icone dell'isola sempre a contorno; "Esporta" del dettaglio con l'icona di scarica. Test `bottom_bar_consistency_test.dart`; foto in project files `ui-constitution/tasti-in-basso/` |
| UI-015 | **Barra Annulla ridisegnata ("riga del verbale")** | ✅ Fatto | 🟡 Media | 🟢 Basso | - | Richiesta del 31/12 ("non fatta benissimo"). Tre bozze, due giri difesa/accusa (project files `annulla/revisione-2026-12/`), scelta A3: pulsante tonale col nome, Ripeti fermo, fondo carta, nome accorciato senza puntini. Test `barra Annulla: il nome lungo si accorcia…`, `testo di Annulla…`; da provare sul telefono |
| UI-016 | **Isola in fondo con Annulla, Archivio e Scrutinio** | ✅ Fatto | 🟡 Media | 🟡 Medio | - | Richiesta del 31/12 ("come l'app del padel"). Bozze A3, I-S, I-S2, I-D e giro difesa/accusa (project files `annulla/revisione-2026-12/isola/`); scelta I-S2: Annulla a sinistra, Scrutinio a destra sotto i +, "Nuovo scrutinio" nell'isola sull'Archivio. Test `isola: …` in `home_redesign_test.dart`, `home_stable_layout_test.dart` verde; da provare sul telefono (TalkBack, scuro, testo grande) |
| WIN-001 | **Maggioranza assoluta sui voti validi** | ✅ Fatto | 🟡 Media | 🟡 Medio | - | Nuova scelta "Metà più uno di: Tutte le schede / Voti validi". Con i voti validi la vittoria è certa solo se regge al caso peggiore (schede mancanti tutte valide e agli altri) |
| WIN-002 | **Candidato unico con 0 voti "Eletto"** | ✅ Fatto | 🟢 Bassa | 🟢 Basso | - | Latente (servono almeno 2 candidati), corretto nel motore con un test |
| WIN-003 | **40-40-20 con maggioranza assoluta diceva "Pareggio"** | ✅ Fatto | 🔴 Alta | 🟢 Basso | - | Ora "Ballottaggio"; pareggio solo se tutti i votati sono pari in testa (5-5, 0-0) |
| WIN-004 | **Chi va al ballottaggio** | ✅ Fatto | 🟡 Media | 🟢 Basso | - | Riga sopra "Ballottaggio": i due nomi, o "Parità per il secondo posto". Solo nella Home (non in PDF, immagine, TV) |
| DOC-007 | **Regola sui test più leggera** | ✅ Fatto | 🟢 Bassa | 🟢 Basso | - | Modifiche piccole: solo i test della parte toccata, una volta. Suite intera per modifiche grosse o comuni, prima di una release e una volta a settimana. Test lunghi in background |
| WIN-005 | **Chiudi scrutinio** con meno schede delle attese | ✅ Fatto | 🟡 Media | 🟢 Basso | - | Menu ⋮; le attese diventano le contate, la conferma avvisa se il quorum non regge più. "Azzera" rimette le schede previste prima della chiusura |
| WIN-006 | **Correzioni dalle prove sull'emulatore** | ✅ Fatto | 🟡 Media | 🟢 Basso | - | PDF e immagine con voti validi: "5 su 9 voti validi (55,6%)" e regola "Maggioranza assoluta dei voti validi" (anche `majorityBase` nel JSON); Azzera dopo Chiudi; ballottaggio a scrutinio aperto con i nomi se certi, altrimenti "Da decidere chi va al ballottaggio" |
| WIN-007 | **Nomi del ballottaggio in PDF, immagine e TV** | ✅ Fatto | 🟡 Media | 🟢 Basso | - | Stessa regola della Home: i due nomi se certi, "Parità per il secondo posto" o "Da decidere chi va al ballottaggio" |
| UI-014 | **Titolo delle Impostazioni attaccato a "Salva"** | ✅ Fatto | 🟡 Media | 🟢 Basso | - | Segnalato da un tester su Pixel 6 (31/12). Col titolo centrato che ci sta per pochi dp, la barra di Flutter lo appoggia al pulsante (es. 376 dp, o 407 dp col testo a 1,15). Ora 8 dp di margine anche a sinistra di Salva. Test `app_bar_spacing_test.dart` con i font veri, ogni larghezza 320-599 dp e testo 1-2x. Le altre barre hanno solo icone o nessun pulsante |
| A11Y-001 | **TalkBack non attivava isola e riquadri di Lettura** | ✅ Fatto | 🟡 Media | 🟢 Basso | - | Trovato sull'emulatore (31/12, prove 2.3.0): `Semantics(excludeSemantics: true)` toglieva anche il tocco dell'InkWell (uiautomator: clickable=false). Ridato `onTap` a Semantics in isola, Lettura schede e colori di Modifica candidato; "Undo" in inglese; plurale "1 voto". Test in `accessibility_test.dart` (fallisce senza la correzione) |
| BUG-025 | **Indietro dall'Archivio chiudeva l'app** | ✅ Fatto | 🔴 Alta | 🟢 Basso | - | Segnalato il 31/12 prima di caricare la 2.3.0. Ora Indietro dall'Archivio torna allo Scrutinio (`PopScope` nella shell, con l'animazione predittiva di Android) e solo da lì esce. Test `back_navigation_test.dart` (telefono e tablet, fallisce senza la correzione) |
| BUG-026 | **Proiettore in verticale spezzava i nomi** | ✅ Fatto | 🔴 Alta | 🟢 Basso | - | "Candida-te": il nome andava a capo dentro la parola. Ora `FitText` (a capo solo fra le parole, carattere fino al 40%), percentuale sotto i voti sotto i 480 dp; con molti candidati il nome cala o va su una riga invece di essere tagliato in altezza; `FitText` passa a una riga con i puntini se neanche al minimo la parola entra. Test in `text_fit_test.dart` con i font veri (320 dp, 320 e 360 dp al 200%) |
| BUG-027 | **Lettura schede e dettaglio dell'archivio senza anteprima di Indietro** | ✅ Fatto | 🟡 Media | 🟢 Basso | - | Con `GrowFromRoute` il gesto Indietro di Android chiudeva la pagina senza anteprima. Ora la pagina rientra verso il suo pulsante mentre il dito scorre (fino a metà, senza molla), annullato torna intera, confermato finisce di rientrare. Test `Indietro predittivo…` in `motion_test.dart` (fallisce senza la correzione) |
| BUG-028 | **Testi spezzati o coi puntini fra 320 e 360 dp** | ✅ Fatto | 🔴 Alta | 🟢 Basso | - | Con lo zoom dello schermo di Android si arriva a quelle larghezze. Trovati con un giro su Home, Impostazioni, Impostazioni dell'app, Lettura schede e Archivio a 320, 340 e 359 dp e testo al 100, 130 e 200%: nomi spezzati nelle righe ("Alessandr-o", per un arrotondamento di `FitText`) e nelle tessere, "Automati-co" nel tema, titolo, nome del primo, "rimanenti" e "Annulla" coi puntini. `FitText` con margine, che si stringe anche per stare nelle righe concesse; righe col nome sopra se il nome intero non sta in due righe; etichette del tema che si rimpiccioliscono. Test in `text_fit_test.dart` (3 combinazioni). Resta: a 320-340 dp col testo grande il nome sotto "Annulla" nell'isola sfuma dopo essersi stretto a tre quarti (l'isola è stretta per lasciare i + liberi) |
| BUG-029 | **Testi tagliati col testo grande di Android 14+** | ✅ Fatto | 🔴 Alta | 🟢 Basso | - | Trovato sull'emulatore (Pixel_9a, 320 dp, testo al 200%, 31/12): "30.0…", "90 remaini…", nome del primo e "In testa · mancano 44 v…" coi puntini; in Lettura schede "Alessandra Bi…" e "Massimiliano Della Valle Costantini" sopra le stanghette, con "…" orfano. Causa: Android 14+ ingrandisce in modo non lineare (i caratteri piccoli raddoppiano, i grandi crescono meno) e `FitText` rimpiccioliva la misura di partenza, non quella ingrandita. Ora `FitText`, il nome del proiettore e il nome sotto Annulla lavorano in pixel già ingranditi; si va a capo anche dopo il trattino; le tessere lasciano sopra e sotto il posto di numero e stanghette e il nome si stringe anche in altezza; le stanghette mettono i puntini solo se i gruppi non entrano. Test con la tabella di Android al 200% (`AndroidTextScaler200`) in `text_fit_test.dart`, in inglese e in italiano |
| BUG-030 | **Inglese: "Spoiled" e "Null votes" per la stessa voce** | ✅ Fatto | 🟢 Bassa | 🟢 Basso | - | Dall'emulatore (31/12): in Lettura "Spoiled", sul proiettore e nelle impostazioni "Null votes". Ora "Spoiled votes" ovunque in inglese, come già PDF, CSV e grafici; l'italiano non cambia. A 320 dp col testo al 200% "Spoiled" toccava lo 0: spazio fra nome e numero nelle tessere Bianca/Nulla. Test in `text_fit_test.dart`; golden della Home larga rigenerati |
| ONB-001 | **Guida a scrutinio vuoto (niente pagine di benvenuto)** | ✅ Fatto | 🟡 Media | 🟢 Basso | - | Chiesto il 2/1/2027 ("manca un onboarding?"), deciso con tre giri di difensore e accusatore e bozze: niente pagine introduttive, che chi ha fretta salta. Finché non c'è un voto la riga dei numeri del riepilogo dice "4 candidati · 30 schede" con "Cambia" (apre le impostazioni, dove quei numeri sono i primi); sotto i nomi ancora predefiniti "✎ Dai un nome" (la frase più lunga "Tocca per il nome" a 360 dp si tagliava; solo la matita se non entra, TalkBack lo dice come suggerimento). Scelta A di Cioti. Nessun dato salvato in più: vale per ogni scrutinio nuovo e torna se Annulla riporta a zero. La riga resta sopra i numeri invisibili, così al primo voto non si sposta niente. Test `home_setup_row_test.dart` (anche 200% e 320 dp) |
| ONB-002 | **Nomi di fila con "Avanti"** | ✅ Fatto | 🟡 Media | 🟢 Basso | ONB-001 | Scelto da Cioti il 2/1/2027 fra tre aiuti al primo avvio (bozze in `primo-avvio/bozze`). A scrutinio vuoto il riquadro del nome mostra "ne mancano N", "Fine" e "Avanti" (Invio = Avanti), salta i candidati già nominati e preseleziona il nome predefinito; all'ultimo torna Annulla/Salva. Due pulsanti soli: tre andavano in colonna a 360 dp. Corretto anche "Percentuale della volta…" tagliata al 200% (etichetta sopra il campo). Test `name_sequence_test.dart` |
| ONB-003 | **Regola di vittoria nel riepilogo vuoto** | ✅ Fatto | 🟢 Bassa | 🟢 Basso | ONB-001 | Con maggioranza assoluta o quorum la riga sotto "Nessuna scheda ancora" dice la regola invece di "Tocca +". Limite noto: al primo voto sparisce (durante lo scrutinio la regola non si vede nel riepilogo). Test `name_sequence_test.dart` |
| BAR-001 | **Nome distinto per le impostazioni dello scrutinio nel menu** | ✅ Fatto | 🟢 Bassa | 🟢 Basso | - | Chiesto il 2/1/2027: ingranaggio nella barra in alto e Condividi vicino al risultato? Due giri di difensore e accusatore su bozze (A: icona Condividi nel riepilogo, scartata perché a 320 dp rimpicciolisce "di 30 schede"; B: ingranaggio in barra e Condividi nel ⋮; C: oggi con la voce rinominata). Tutti e due scelgono C: a metà scrutinio le impostazioni sono rare e rischiose, un parziale si condivide spesso; B a 0 voti avrebbe due ingranaggi con "Cambia". Scelta C di Cioti: la voce del ⋮ diventa "Impostazioni scrutinio" ("Count settings"). Test `home_menu_names_test.dart` |

P1 e P2 fatti: PR #3 unita il 2026-11-12. P12 saltato: non ci sono ancora dati
veri da migrare. Restano P13 (giro sul telefono) e P14 (release 2.0.0: versione
`2.0.0+6` pronta, build firmata e Play Store sul PC).

## Convenzioni ID

Prefissi progressivi per sezione: `FEAT-`, `FIX-`, `INFRA-`, `DOC-`, `TEST-`, `PERF-`.
Mappano ai prefissi dei conventional commit (vedi `docs/CONVENTIONAL_COMMITS.md`).

**Status:** 📅 Pianificato → 🏗️ In corso → ✅ Fatto
**Priorità:** 🔴 Alta · 🟡 Media · 🟢 Bassa
**Rischio:** 🔴 Alto · 🟡 Medio · 🟢 Basso
