# Changelog

Tutte le modifiche rilevanti a questo progetto sono documentate qui.
Il formato segue [Keep a Changelog](https://keepachangelog.com/it/1.1.0/) e il
progetto aderisce al [Versionamento Semantico](https://semver.org/lang/it/).

Le sezioni sono generate dai commit convenzionali (vedi
`docs/CONVENTIONAL_COMMITS.md`) tramite `scripts/bump_version.py`.

> Nota: le versioni `1.1.1` e `1.1.2` sono state generate da un workflow CI di
> auto-bump poi rimosso. Il loro contenuto reale è consolidato qui sotto in
> `[1.1.2]`; `1.1.1` è una versione "ghost" senza modifiche proprie.

## [Unreleased]

### ✨ Novità
- ONB-002: i nomi si danno di fila. A scrutinio vuoto il riquadro del nome
  dice quanti ne mancano e ha "Avanti" (anche Invio sulla tastiera), che salva
  e apre il prossimo candidato col nome predefinito già selezionato; "Fine"
  salva e chiude. Con un voto il riquadro è quello di sempre. L'etichetta
  "Percentuale della volta scorsa" sta sopra il campo: al 200% non si taglia
  più. Test `name_sequence_test.dart`; suite intera 272 passate (2/1/2027).
- ONB-003: se la regola di vittoria non è quella predefinita, il riepilogo
  vuoto la dice prima di contare ("Maggioranza assoluta · quorum 50%") al
  posto di "Tocca + per contare la prima scheda". Sparisce al primo voto.
- ONB-001: chi apre uno scrutinio vuoto capisce subito come prepararlo. Nel
  riepilogo, finché non c'è un voto, "4 candidati · 30 schede" con "Cambia"
  apre le impostazioni; sotto i nomi ancora da dare "Dai un nome". Al
  primo voto tutto torna come prima, senza spostare i pulsanti. Niente pagine
  di benvenuto.
- BAR-001: nel menu ⋮ della Home la voce "Impostazioni" diventa "Impostazioni
  scrutinio" (in inglese "Count settings"), così non si confonde con
  "Impostazioni dell'app" subito sotto. Barra in alto e Condividi restano dove
  sono.

### ♿ Accessibilità (A11Y-001, prove sull'emulatore del 31/12)
- Con TalkBack si possono attivare Annulla, Archivio e Scrutinio nell'isola, i
  riquadri dei candidati in Lettura schede e i colori in Modifica candidato:
  prima l'etichetta c'era ma il tocco no.
- In inglese l'isola dice "Undo" e non "Cancel".
- "1 voto" al singolare nelle righe lette da TalkBack (Home e proiettore).

### 🐛 Correzioni (prima di caricare la 2.3.0)
- BUG-025: il gesto Indietro dall'Archivio non chiude più l'app: torna allo
  Scrutinio, e solo da lì si esce.
- BUG-026: il proiettore tenuto in verticale non spezza più i nomi a metà
  parola, anche lunghi, a 320 dp e col testo grande: il nome va a capo fra le
  parole e si stringe se serve, la percentuale va sotto i voti; con molti
  candidati il nome non viene più tagliato in basso.
- BUG-027: in Lettura schede e nel dettaglio dell'archivio il gesto Indietro
  di Android mostra di nuovo l'anteprima: la pagina rientra verso il suo
  pulsante mentre il dito scorre.
- BUG-028: fra 320 e 360 dp (anche con lo schermo ingrandito dalle
  impostazioni di Android) e col testo grande, nessuna parola spezzata nelle
  righe dei candidati, nelle tessere di Lettura schede e nella scelta del
  tema; titolo, nome del primo e schede rimanenti non finiscono più coi
  puntini.
- BUG-029: col testo grande di Android 14+ (che ingrandisce di più i caratteri
  piccoli) percentuali, schede rimanenti e nome del primo non finiscono più
  coi puntini; in Lettura schede i nomi lunghi o col trattino restano interi
  e non toccano più le stanghette, e i puntini accanto alle stanghette
  compaiono solo quando i gruppi non entrano davvero.
- BUG-030: in inglese le schede nulle si chiamano "Spoiled" ovunque (prima
  "Null votes" sul proiettore e nelle impostazioni); in Lettura schede il nome
  non tocca più il numero col testo grande.

## [2.3.0] - 2026-12-31 (test chiuso sul Play Store, codice 9)

### 🖼️ Store
- Screenshot dello store rifatti con la grafica nuova; feature graphic invariata.

### 🎨 Testi che non entrano (UI-017, controllo UI del 31/12)
- Nessuna parola spezzata a metà: i nomi lunghi si stringono un poco e, se
  ancora non ci stanno (telefono piccolo, testo grande), vanno su una riga
  propria sopra i pulsanti, uguale per tutte le righe.
- Riepilogo: "In testa · mancano 8 voti" sopra e il nome intero sotto, come
  "ELETTO"; nel pareggio compaiono i nomi.
- Impostazioni dello scrutinio: titolo "Impostazioni"; col testo grande nome e
  spiegazione stanno sopra e i pulsanti − + sotto, il numero ha più spazio.
- Condividi: "Condividi" piccolo sopra e il nome dello scrutinio come titolo.
- Titoli delle barre in alto sempre a sinistra.

### 🎨 Pagina Impostazioni (UI-017, voci 5 e 23-26)
- Aperta dal menu ⋮, sale dal basso sopra la Home scurita e ci torna quando si
  chiude; le modifiche si applicano a chiusura finita, senza ritardi fissi.
- La X o il tasto indietro con modifiche non salvate chiedono "Scartare le
  modifiche?".
- Regola di vittoria e base della maggioranza come righe "nome → valore" che
  aprono la scelta con la spunta.
- Salva, esporta e importa lista in una riga "Liste di candidati".
- "Impostazioni dell'app" ora sta nel menu ⋮ della Home (e dell'Archivio).

### 🎨 Si apre dal punto toccato (UI-017, voci 4 e 27)
- La Lettura schede cresce dal suo pulsante e ci rientra quando si chiude.
- Nell'Archivio la riga si allarga nella sua pagina di dettaglio e ci torna.
- Le finestre (Modifica candidato, Azzera, Chiudi, Rinomina, Elimina…)
  crescono da poco più piccole verso il punto toccato, su un velo che scurisce.
- I menu ⋮ si aprono sotto i puntini senza coprirli e crescono dall'angolo;
  nel menu di una riga dell'archivio "Elimina" sta in fondo, dopo una linea.
- Con "Rimuovi animazioni" tutto compare con una breve dissolvenza.

### 🎨 Tasti in basso coerenti (UI-018)
- Annulla e Ripeti hanno la stessa forma dell'isola anche in Lettura schede,
  sul tablet e col telefono in orizzontale, larghi e messi come nella parte
  sinistra dell'isola dello Scrutinio: stesso posto in ogni pagina, niente
  sotto la colonna dei +. Via la vecchia riga fissa.
- Nell'isola le icone restano a contorno anche sulla voce scelta.
- Dettaglio dell'archivio: "Esporta" ha l'icona di scarica (salva un file).

### 🎨 Riepilogo a fascia (UI-017, voce 21)
- Sul telefono il riepilogo in cima è una fascia da bordo a bordo, col testo
  allineato al titolo della barra; sul tablet resta la scheda.

### ♿ Alto contrasto (UI-017, voce 22)
- Se sul telefono è attivo il testo ad alto contrasto, l'app usa temi più
  marcati: testo secondario almeno 7:1 e bordi almeno 3:1, anche nel
  proiettore.

### 🎨 Rifiniture (UI-017, voci 15, 16 e 20)
- I voti cambiano nel verso del cambio: la cifra vecchia esce, poi entra la
  nuova, dentro lo stesso riquadro (niente si sposta).
- Proiettore sul telefono in orizzontale: titolo, barra e righe più bassi,
  tutta la classifica sta in vista.
- Condividi: il foglio resta aperto finché il file è pronto; se ci vuole più
  di un secondo il pulsante toccato mostra una rotella.

### 🎨 Coerenza (UI-017, voci 11, 12, 18 e 19)
- Il numero delle schede si scrive sempre "13 di 30 schede" (barra, riepilogo,
  archivio); "In testa Marco" senza due punti anche nell'archivio.
- Dettaglio dell'archivio: "Vai al conteggio" (o "Riapri") pieno e largo,
  "Duplica come modello" ed "Esporta" come pulsanti di testo sulla stessa riga.
- Modifica candidato: il campo si chiama "Percentuale della volta scorsa
  (facoltativo)".
- Lettura schede: i due riquadri dicono "Bianca" e "Nulla".

### 🎨 Impostazioni dell'app (UI-017, voci 7, 8 e 17)
- Tema: Automatico (segue il telefono, è quello di partenza), Chiaro o Scuro;
  la scelta resta.
- Sezione "Dati": dice che gli scrutini stanno solo su questo telefono e offre
  Esporta archivio e Importa da file.
- Interruttore "Vibrazione" (acceso): un colpo leggero a ogni voto, due quando
  lo scrutinio si completa, anche in Lettura schede (prima un colpo forte).

### 🎨 Isola in fondo (UI-016)
- Sul telefono la barra Annulla e la barra di navigazione diventano una sola
  isola sospesa: Annulla col nome a sinistra, poi Archivio e Scrutinio.
- Sotto la colonna dei + c'è solo Scrutinio, già scelto: un tocco sbagliato
  mentre si conta non fa niente.
- Nell'Archivio "Nuovo scrutinio" sta dentro l'isola, non più sospeso sopra.
- L'ultima riga resta tutta raggiungibile; gli avvisi compaiono sopra l'isola.
- In orizzontale, su tablet e nella Lettura schede resta la barra di UI-015.

### 🎨 Barra Annulla ridisegnata (UI-015)
- Annulla è un vero pulsante col nome in grassetto ("Annulla **Sara Verdi**"),
  su fondo carta e staccato dalla barra di navigazione.
- Ripeti è un quadrato da 48 dp sempre nello stesso punto, con il bordo pieno
  quando serve e tenue quando è spento.
- I nomi lunghi si accorciano ("Annulla M. Bianchi", poi "M. Bianchi"), mai con
  i puntini; il lettore di schermo legge sempre il nome intero.

### 🐛 Correzioni
- **Impostazioni dello scrutinio**: il titolo non tocca più il pulsante "Salva"
  su alcuni telefoni o col testo ingrandito (UI-014, segnalato su Pixel 6).

## [2.2.0] - 2026-12-31 (test chiuso sul Play Store, codice 8, pubblicata il 31/12)

### 🧪 Regola sui test (DOC-007)
- Le modifiche piccole si provano una volta, solo con i test della parte toccata;
  la suite intera gira per le modifiche grosse o che toccano tutta l'app, prima
  di una release e una volta a settimana. I test lunghi girano in background.

### 🗳️ Casi di vittoria (WIN-001..005)
- **Maggioranza assoluta sui voti validi**: nelle impostazioni si sceglie se la
  metà più uno si conta su tutte le schede (come prima) o solo sui voti validi,
  senza bianche e nulle.
- **Ballottaggio, non pareggio**: con la maggioranza assoluta un 40-40-20 a
  scrutinio chiuso diceva "Pareggio"; ora "Ballottaggio" con i nomi di chi ci va
  (o "Parità per il secondo posto").
- **Chiudi scrutinio** nel menu ⋮ quando vota meno gente del previsto; avvisa
  se il quorum non è più raggiunto.
- Un candidato unico senza voti non risulta più "Eletto" (caso latente).
- Prove sull'emulatore (WIN-006): con i voti validi PDF e immagine scrivono
  "5 su 9 voti validi (55,6%)" e il nome della regola; "Azzera" dopo "Chiudi
  scrutinio" torna alle schede previste; un ballottaggio già certo a scrutinio
  aperto mostra i nomi solo se sono certi, altrimenti "Da decidere chi va al
  ballottaggio".
- PDF, immagine da condividere e TV dicono chi va al ballottaggio, con la
  stessa regola della Home (WIN-007).

### 🐛 Correzioni (verifica con la UI Constitution, UI-013)
- **PDF anche senza rete.** I caratteri Roboto erano scaricati da internet, ma la
  release non ha il permesso INTERNET: il PDF usciva in Helvetica, in silenzio.
  Ora Roboto è nel pacchetto (licenza OFL nella pagina delle licenze).
- **Vibrazione solo quando si dà un voto**: niente su −, Annulla e Ripeti.
- **Ripeti dice cosa ripete** ("Ripeti Bianchi"); maiuscole sistemate in
  "Modalità proiettore", "Numero candidati", "Esporta o condividi".
- **Icone**: Condividi con l'icona di Android, una sola icona per Elimina,
  Esporta e Importa non più invertite, icone a contorno.
- **Andamento dalla terza scheda**: prima la linea non diceva niente.
- **Lettura schede: nessun tocco perso in silenzio.** Un secondo tocco entro
  350 ms non conta (come prima) ma ora il riquadro lo dice per 2 secondi:
  "Già contata" sullo stesso candidato, "Non contata" su un altro, anche per
  il lettore di schermo. Col testo grande i nomi nelle tessere restano interi.
- **"Rimuovi animazioni" rispettato**: proiettore, lettura schede, grafici e
  dialogo cambiano subito; durate da `AppMotion`.

### 📝 Documentazione
- `CLAUDE.md` rimanda alla UI Constitution; `docs/DESIGN_SYSTEM.md` § 0 con le
  nove righe d'identità e le eccezioni dichiarate.
- `PLAY_STORE_LISTING.md` allineato alla scheda salvata in Play Console il 29/12:
  descrizione breve di 78 caratteri (era 82, oltre il limite di 80), categoria
  Produttività, email di contatto pubblica, questionario IARC e asset IA.

### 📺 Premium in preparazione (non attivo nell'app)
- **Grafici su Chromecast, primi due passi (FEAT-013).** `CastView`
  (`lib/services/cast_view.dart`) trasforma i risultati nel messaggio per la TV;
  la pagina TV `cast_receiver/v1/index.html` lo disegna (classifica e andamento,
  palette Proiettore, area sicura del 5%). Con `?demo` mostra uno scrutinio
  simulato che avanza da solo, da aprire in Chrome e trasmettere alla TV.
  Spec in `specs/chromecast.md`. Nessun cambio alla build Android.

## [2.1.0] - 2026-12-29 (test interno e chiuso sul Play Store, codice 7)

### 🏪 Play Store
- **Prima versione per il Play Store**, gratuita, senza pubblicità né acquisti.
- Scheda store aggiornata e risposte per i questionari della Console in
  `PLAY_STORE_LISTING.md`; informativa privacy riscritta (nessun dato
  raccolto, autorizzazioni reali dell'app).
- Screenshot 1080×2340 con la nuova grafica e feature graphic 1024×500 in
  `store/` (`test/store_screenshots_test.dart`, `scripts/make_store_assets.py`).
- **Marchio dello studio**: in fondo alle Impostazioni dell'app, sezione
  "Informazioni", il marchio Mad Town Apps (variante chiara e su scuro) e
  "un'app di Cioti".

### 🐛 Correzioni (caccia ai bug, 24/12)
- **Nessun "Eletto" con 0 voti.** Se tutte le schede erano bianche o nulle,
  a scrutinio chiuso risultava eletto il primo candidato in lista. Ora
  l'esito è "Pareggio" (BUG-019).
- **Ripeti non supera più le schede attese** se nel frattempo sono state
  ridotte (BUG-020).
- **Le schede attese non scendono sotto quelle già contate**: prima si
  poteva salvare "13 di 10" con rimanenti negativi (BUG-021).
- **Esporta e importa candidati**: bianche e nulle non diventano più
  candidati al reimport (anche dai file vecchi), un file non valido mostra
  un messaggio invece di non fare nulla, e le impostazioni restano allineate
  (BUG-022).
- **Nomi su una riga**: a 360 dp "Giulia Rossi" non va più a capo, e il
  totale del riepilogo non si tronca sugli schermi stretti (BUG-023).
- **+ a scrutinio completo**: un contorno vuoto al posto del blocco grigio
  che sembrava rotto (BUG-024).

### 💄 Interfaccia
- **Nuova identità "Scheda": carta, grafite e stanghette.** L'app aveva
  l'aspetto di serie di Android (viola su lilla). Ora ha superfici color
  carta, + in grafite (color carta nel tema scuro) e titoli e numeri in
  Bitter. Sotto ogni candidato ci sono le stanghette a gruppi di cinque, come
  sul foglio dello scrutatore, anche nelle tessere della Lettura schede. Il
  colore resta solo ai candidati. Da Material 3 Expressive vengono il + che
  cambia forma alla pressione e il bollino a biscotto col colore del
  vincitore sull'esito. Il colore di sistema (Material You) ora è spento di
  default, si riaccende dalle impostazioni. È stata scelta fra tre direzioni
  dopo tre giri difesa/accusa (UI-012).
- **Icona e splash in grafite e ocra.** Stesso disegno delle stanghette, ora
  su grafite con stanghette color carta e diagonale ocra, come il + dell'app.
  Lo splash chiaro passa dal lilla chiaro alla carta: niente più salto di
  colore all'avvio; quello scuro mostra la stessa icona toccata (UI-012).
- **Barra Annulla fissa al posto della pillola.** La pillola scura "Annulla
  Nome" galleggiava in mezzo allo schermo e copriva le ultime righe. Ora c'è
  una barra sottile sempre presente sopra Scrutinio/Archivio (e in fondo a
  Lettura schede), dello stesso colore della navigazione: "↶ Annulla Nome" a
  sinistra, Ripeti in un punto fisso, niente comandi sotto la colonna dei +.
  Non compare e non scompare, quindi non sposta né copre nulla. Scelta fra
  tre bozze dopo un confronto difesa/accusa (FIX-017).
- **Telefono in orizzontale: due colonne.** Con poca altezza (sotto 500 dp)
  e almeno 600 dp di larghezza la Home mette il riepilogo accanto alla lista:
  prima riepilogo e barra Annulla lasciavano vedere una riga sola (FIX-018).

### 🐞 Bug Fix
- **Home: i + e i − non si spostano più durante lo scrutinio.** Il riepilogo
  in cima cambiava altezza alla vittoria matematica e a scrutinio chiuso
  (comparivano "ELETTO" e il pulsante Condividi), e su schermi stretti la
  tendenza accanto alla percentuale andava a capo allungando la riga: in
  entrambi i casi i tasti si spostavano sotto il dito. Ora il riepilogo ha la
  stessa struttura e altezza in ogni stato (riga grande con chi è in testa o
  l'esito, riga piccola sotto, barra, numeri; "Condividi" prende il posto
  delle schede rimanenti) e percentuale e tendenza stanno su una riga sola.
  L'ordine dei candidati resta quello di inserimento. Test
  `home_stable_layout_test.dart` su uno scrutinio intero a 360 e 412 dp
  (FIX-015).
- "Manca 1 voto per la vittoria" al singolare (prima "Mancano 1 voti").
- **Riepilogo: pareggio in testa.** Con lo stesso numero di voti il riepilogo
  diceva "In testa" al primo inserito; ora dice "Pareggio in testa"
  (FIX-016, trovato provando FIX-015 sul telefono).

## [2.0.0] - 2026-11-12

### 🐞 Bug Fix
- **Home: i + non saltano più al primo voto.** Il riquadro "Nessuna scheda
  ancora" era più alto di quello del conteggio: al primo voto la lista saliva
  di circa 60 dp e i tocchi veloci successivi cadevano fuori dal +. Ora il
  riepilogo ha sempre la stessa forma ("0 / 100 schede" e "Tocca + per
  contare la prima scheda") e la riga "In testa" tiene il posto di due righe.
  Imposta e Lettura schede restano nel menu e nella barra in alto (FIX-014).

### 🚀 Nuove Funzionalità
- **Archivio scrutini:** più scrutini salvati, con nuovo, duplica come modello
  (stessi candidati, nessuna scheda), riapri, rinomina ed elimina con conferma.
- **Navigazione Scrutinio / Archivio:** barra in basso sul telefono, barra
  laterale su tablet e desktop.
- **Regole di vittoria:** maggioranza relativa (come prima) o assoluta, e quorum
  di affluenza; nuovi esiti "Ballottaggio" e "Quorum non raggiunto".
- **Lettura schede:** una scheda alla volta con pulsanti grandi, "Scheda N di M",
  annulla sempre visibile e protezione dai doppi tocchi.
- **Colore dinamico (Material You):** su Android 12+ l'app prende i colori dello
  sfondo; si può disattivare in Impostazioni → Aspetto.
- **Esporta e importa l'archivio:** tutti gli scrutini in un file JSON da
  condividere (backup, cambio telefono); l'import aggiunge senza sovrascrivere.
- **Liste di candidati:** salva i candidati come lista e parti da lì per un
  nuovo scrutinio; le impostazioni si possono usare anche per i nuovi.
- **Archivio a due colonne sui tablet:** elenco a sinistra, esito e classifica
  dello scrutinio scelto a destra.
- I nomi predefiniti dei candidati seguono la lingua dell'app.
- Il PDF usa i colori dell'app (anche quelli dinamici) e mostra pareggio,
  ballottaggio e quorum non raggiunto con colori neutri.

### 🎨 Interfaccia & Design
- **Home ridisegnata:** tutti i + nella prima schermata (righe da 84 dp al
  posto delle card), riepilogo in cima con chi è in testa e quanti voti
  mancano, pillola "Annulla Rossi" sempre a portata, grafici Storico e
  Percentuali in una card apribile (il grafico "Corrente" non c'è più), titolo
  dello scrutinio nella barra in alto. Proiettore, impostazioni e "Azzera
  scrutinio" (ora con conferma) sono nel menu ⋮. Sul tablet lista, riepilogo
  e grafico stanno insieme.
- **Altre schermate ridisegnate:**
  - Impostazioni a pagina intera sul telefono (finestra sul tablet), in tre
    gruppi, con − e + per votanti e candidati; lingua e aspetto spostati in
    "Impostazioni dell'app" (dal menu dell'Archivio).
  - Archivio con "Aperto ora" in cima, barra dei voti in ogni riga, ricerca
    oltre 8 scrutini e un dettaglio con Riapri, Duplica ed Esporta; "Nuovo
    scrutinio" offre vuoto, copia dello scrutinio aperto o una lista.
  - Lettura schede con tessere che riempiono lo schermo, bianche e nulle in
    fondo e la pillola "Annulla Rossi".
  - Proiettore a schermo intero, con intestazione e barra, righe che si
    riordinano con un'animazione, bianche e nulle fuori classifica.
  - Foglio Condividi con Immagine e PDF in evidenza; "Modifica candidato"
    permette di scegliere il colore.
- **Condivisioni ridisegnate:**
  - Immagine 4:5 (1080 × 1350) con titolo, data, stato, esito, barra dei voti
    e una riga con barra per ogni candidato (fino a 8, poi "+N altri"); non
    esce più dai bordi quando c'è un vincitore.
  - PDF "Verbale dei risultati": titolo dello scrutinio, data in italiano,
    esito, numeri chiave, una sola tabella con barre e "Rispetto a prima",
    andamento a gradini con legenda, firme a scrutinio completo, più pagine
    se servono.
  - CSV che si apre bene in Excel italiano (punto e virgola, virgola
    decimale, accenti), senza righe di totale e protetto dalle formule.
  - JSON nel formato dell'Archivio: si reimporta da "Importa da file".
  - File con il nome dello scrutinio e la data.
- **Icona e splash nuovi:** icona "Stanghette" (quattro stanghette e la barra
  che le chiude) adaptive, con la versione per le icone a tema di Android 13+;
  splash chiaro o scuro come il telefono, con la schermata di avvio di Android
  12+. La build di debug ha la banda "DEBUG" e si chiama "Voto Tracker debug".
- **Grafici della Home:** "Andamento" con linee a gradini, chip con nome e voti
  per accendere e spegnere le linee e lettura a una scheda col dito;
  "Confronto" con barre e il risultato precedente al posto della ciambella.
- Percentuali con la virgola decimale in italiano.
- Palette dei candidati ridisegnata (HCT) per essere leggibile in light e dark;
  le schede nulle non sono più nere (invisibili nel tema scuro).
- Spaziature, raggi e testi solo da token e `textTheme`; aree di tocco ≥ 48 dp.
- Edge-to-edge con barre di sistema trasparenti; etichette per i lettori di
  schermo su voti, +/- e reset; nessun overflow con testo al 200%.

### 🐛 Correzioni
- Cambiare il numero di candidati (o bianche e nulle) nelle impostazioni non
  cancella più nomi, colori e risultati precedenti: si azzerano solo i voti,
  con un avviso e il pulsante "Salva e azzera". Anche "Azzera scrutinio" ora
  tiene nomi e colori.
- Nel grafico dell'andamento due candidati con lo stesso nome finivano su
  una sola linea: ora la storia è per posizione.

### 🛠️ Refactoring
- Logica dello scrutinio in `ScrutinyEngine` (puro, testato a parte) e
  persistenza in `ScrutinyRepository` con schema v2. I dati della 1.x vengono
  migrati al primo avvio; le vecchie chiavi restano come copia di sicurezza.
- Migrazione a Flutter 3.50 e ai package `material_ui` / `cupertino_ui` (Material
  e Cupertino sono usciti dal framework in Flutter 3.47). Corretto un problema
  che con il nuovo Material faceva ignorare la lingua italiana.
- Dipendenze aggiornate: `flutter_lints` 6, `share_plus` 13, `file_picker` 13,
  `wakelock_plus` 1.8, `fl_chart` 1.3 e minori.
- Lo schermo resta acceso solo mentre Home o proiettore sono aperti (prima il
  wakelock veniva riattivato a ogni rebuild e mai spento).
- I voti si salvano a gruppi (al massimo uno ogni 300 ms) e sempre quando
  l'app va in background: meno scritture a ogni tocco.
- Rimossi i getter `winner`/`winnerLabel` del provider: l'esito passa solo da
  `winnerStatus` e `winnerName`.
- Test d'integrazione in `integration_test/` da lanciare sul telefono.
- Esportazioni riunite in `ExportController`; widget grandi divisi in file più
  piccoli. Aggiunti test sul controller, sul menu export e golden della Home.

### 🎨 Interfaccia & Design
- Grafico "Corrente": asse Y con pochi tick leggibili (niente più interi
  duplicati) ed etichette dei candidati orizzontali con ellissi al posto dei
  nomi ruotati e illeggibili.

### 🐞 Bug Fix
- Modalità proiettore: sul telefono con testo grande le righe uscivano dallo
  schermo; ora sono leggibili anche da TalkBack (una riga per candidato).
- Chiudere il dialog "Modifica nome" (Salva, Annulla o tocco fuori) mandava
  l'app in errore (schermo rosso): i campi di testo venivano liberati mentre
  l'animazione di chiusura li usava ancora.
- "Mancano N voti per la vittoria" non considera più bianche e nulle come
  leader; a parità di voti la classifica non cambia più ordine a caso.
- Corretto l'overflow della barra dei controlli quando la label del reset è più
  lunga (es. in italiano "Tieni premuto per resettare"): il bottone ora si
  comprime con ellissi. Aggiunto `navigatorKey` stabile e test di interazione
  (apri/chiudi e cambio lingua delle impostazioni) per prevenire regressioni.

## [1.2.0] - 2026-06-09

### 🚀 Nuove Funzionalità
- **Interfaccia multilingua Italiano/Inglese** (`flutter_localizations` + ARB),
  con selettore di lingua nelle impostazioni ("Sistema" per seguire il
  dispositivo); identità di schede/vincitore portata su `enum` per consentire la
  traduzione senza toccare la logica. Localizzate anche le esportazioni (PDF,
  immagine social, testo di condivisione).
- Export dei risultati in **CSV** e **JSON** dal menu di condivisione (i dati
  erano già calcolati ma non raggiungibili dall'interfaccia).
- **Redo** ora funzionante: il pulsante di ripristino riapplica l'ultima azione
  annullata (prima era inerte).

### ⚡ Prestazioni
- I voti aggiornano i conteggi in modo incrementale invece di rigiocare l'intero
  storico a ogni tap: da O(voti) a O(candidati) per operazione (il replay
  completo resta solo al caricamento e ai reset).

### 🛠️ Refactoring
- Identità di schede e vincitore portata su `enum` (`CandidateType`,
  `WinnerStatus`), rimuovendo i confronti fragili su stringhe.
- Stringhe della UI e delle esportazioni centralizzate (l10n / `AppStrings`
  ridotto ai soli semi-dati non localizzati).

### 🧪 Test
- Aggiunta copertura su `ScrutinyProvider` e `Settings` (vote-log, vincitore,
  undo/redo, tipi, clamp, export) e sulla localizzazione: 24 test, tutti verdi.

## [1.1.2] - 2026-06-07

### 🐞 Bug Fix
- Export PDF: la classifica e la tabella ora mostrano i candidati ordinati per
  voti (prima usavano l'ordine originale, marcando come leader la prima riga).
- Corretto un memory leak nel dialog di rinomina (controller non disposti).
- Le impostazioni ora validano il numero di votanti/candidati (clamp a valori
  minimi) impedendo conteggi negativi.
- Etichetta del vincitore resa accurata ("Vittoria matematica" per vantaggio
  incolmabile) e centralizzata, eliminando le diciture duplicate.

### ⚙️ Manutenzione
- Azzerati tutti gli avvisi dell'analyzer (`withValues`, rimozione di codice
  morto, lint minori): da 31 a 0 issue.
- Adottato l'AI Workflow Kit: flotta di subagent in `.claude/agents/` e script
  di versioning manuale (`scripts/bump_version.py`).
- Rimosso il workflow CI `auto-version.yml`: bumpava ad ogni push su `master`
  generando commit di versione "ghost". Il bump ora è manuale, alla release.

### 📝 Documentazione
- README come Master Brain Index e `docs/` (STRUCTURE, BOARD, PROJECT_GUIDE,
  CONVENTIONAL_COMMITS, DESIGN_SYSTEM).

## [1.1.0] - 2025

### 🚀 Nuove Funzionalità
- Tema scuro, statistiche avanzate, calcolo matematico del vincitore e
  miglioramenti al grafico storico.
- Modalità proiettore, export PDF e immagine social, import/export configurazione.

## [1.0.0]

### 🚀 Nuove Funzionalità
- Prima versione: tracciamento voti in tempo reale, grafici, calcolo vincitore,
  configurazione scrutinio ed esportazione CSV/JSON.

[Unreleased]: https://github.com/vantaggi/voto_tracker/compare/v1.2.0...HEAD
[1.2.0]: https://github.com/vantaggi/voto_tracker/releases/tag/v1.2.0
[1.1.2]: https://github.com/vantaggi/voto_tracker/releases/tag/v1.1.2
[1.1.0]: https://github.com/vantaggi/voto_tracker/releases/tag/v1.1.0
[1.0.0]: https://github.com/vantaggi/voto_tracker/releases/tag/v1.0.0
