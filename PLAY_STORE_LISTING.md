# Voto Tracker - Play Store Listing Info

## Titolo (Max 30 caratteri)

Voto Tracker - Scrutini Live

## Descrizione Breve (Max 80 caratteri)

Monitora scrutini elettorali in tempo reale con grafici, statistiche ed esiti.

## Descrizione Completa (Max 4000 caratteri)

**Voto Tracker** ti aiuta a contare le schede di uno scrutinio senza errori: rappresentanti di classe, assemblee, consigli, associazioni, seggi. Tocchi il + del candidato, l'app tiene il conto, calcola chi è in testa e ti dice quando il risultato è deciso.

**Conta le schede**
- Tutti i candidati in una schermata, il + resta fermo sotto il dito.
- Lettura schede: una scheda alla volta con pulsanti grandi e protezione dai doppi tocchi.
- Annulla e ripeti sempre a portata, schede bianche e nulle.

**Sai subito com'è andata**
- Maggioranza relativa o assoluta, quorum di affluenza facoltativo.
- Esiti chiari: eletto, pareggio, ballottaggio, quorum non raggiunto.
- "Mancano N voti per la vittoria" mentre conti.

**Grafici e proiettore**
- Andamento a gradini scheda per scheda e confronto con il risultato precedente.
- Modalità proiettore a schermo intero per mostrare lo spoglio in sala.

**Archivio e liste**
- Tieni tutti gli scrutini: riapri, duplica, rinomina.
- Liste di candidati da riusare.
- Esporta e importa l'archivio per un backup o per cambiare telefono.

**Condividi i risultati**
- Immagine pronta per WhatsApp e social.
- PDF "Verbale dei risultati" con le righe per le firme.
- CSV per Excel e JSON.

**Fatta per il tuo telefono**
- Tema automatico, chiaro o scuro, icona a tema e, se vuoi, i colori del tuo sfondo (Android 12+).
- Italiano e inglese, TalkBack, testo grande e alto contrasto.

**Gratis e senza pubblicità**
Tutte le funzioni sono gratuite: niente pubblicità, niente acquisti in-app.

**Privacy totale**
Voto Tracker funziona offline. I dati restano sul tuo dispositivo: nessun account, nessun cloud.

## Novità della versione 2.3.0 (Max 500 caratteri)

• Annulla, Archivio e Scrutinio in un'unica isola in fondo
• Nomi lunghi mai spezzati a metà
• Impostazioni in una pagina che chiede prima di perdere le modifiche
• Tema automatico, chiaro o scuro, e alto contrasto
• Vibrazione a ogni voto, disattivabile
• Pagine e finestre si aprono dal punto toccato

## Novità della versione 2.2.0 (Max 500 caratteri)

• Maggioranza assoluta anche sui soli voti validi, senza bianche e nulle
• Ballottaggio con i nomi di chi ci va, anche in PDF, immagine e TV
• Chiudi scrutinio quando vota meno gente del previsto
• PDF anche senza rete
• Lettura schede: avvisa se un tocco troppo ravvicinato non è contato

## Novità della versione 2.1.0 (Max 500 caratteri)

Prima versione sul Play Store:
• Conteggio schede con + che non si sposta sotto il dito
• Archivio di scrutini e liste di candidati
• Maggioranza relativa o assoluta, quorum, ballottaggio
• Lettura schede una alla volta e modalità proiettore
• Immagine, PDF verbale, CSV e JSON dei risultati
• Backup dell'archivio in un file
• Grafica nuova, tema chiaro e scuro

## Parole chiave

Il Play Store non ha un campo per i tag: queste parole vanno usate nel testo della descrizione.

elezioni, scrutinio, voti, rappresentante di classe, rappresentante di lista, conteggio schede, seggio, assemblea

## Requisiti Grafici

- **Icona App**: 512px x 512px (PNG, 32-bit): `assets/icon/play_store_512.png`, generata da `scripts/make_icons.py` (icona "Stanghette").
- **Immagine in Evidenza (Feature Graphic)**: 1024px x 500px (PNG senza canale alpha): `store/feature_graphic.png`, generata da `scripts/make_store_assets.py`.
- **Screenshot Telefono**: 1080 x 2340 (9:19,5), generati dai test con la grafica attuale: `store/screenshots/` (rigenera con `flutter test --update-goldens test/store_screenshots_test.dart`). Ordine consigliato: Home in corso, esito "Eletto", lettura schede, archivio, condividi, tema scuro.

## Note per la Pubblicazione

1. La versione è in `pubspec.yaml` (`2.3.0+9`: il numero dopo `+` è il `versionCode`, deve crescere a ogni caricamento). Build: `flutter build appbundle --release` con `android/key.properties`.
2. La chiave di upload esiste già: vedi "Chiave di firma" qui sotto. Non generarne un'altra.
3. Compilare i questionari della Console con le risposte della sezione "Risposte per la Console" qui sotto.
4. Alla prima pubblicazione scegliere la **firma dell'app gestita da Google** (Play App Signing): se la chiave di upload si perde, si chiede a Google di sostituirla.

## Risposte per la Console

| Voce | Risposta |
| --- | --- |
| Nome sviluppatore | Mad Town Apps (Dettagli account in Play Console) |
| Norme sulla privacy (URL) | `https://github.com/vantaggi/voto_tracker/blob/master/PRIVACY_POLICY.md` |
| Accesso all'app | Tutte le funzioni sono disponibili senza restrizioni (nessun login) |
| Annunci | No, l'app non contiene annunci |
| Classificazione dei contenuti | Categoria "Utilità, produttività, comunicazione o altro"; nessuna violenza, nessun contenuto sessuale, nessuna interazione tra utenti, nessun acquisto |
| Pubblico di destinazione | 13-15, 16-17, 18+ (non sotto i 13: così non si applicano le norme Famiglie) |
| App di notizie | No |
| Sicurezza dei dati | L'app non raccoglie né condivide dati; nessun dato in transito, quindi niente crittografia da dichiarare; nessuna richiesta di eliminazione perché non ci sono account |
| App governative | No |
| Funzionalità finanziarie | Nessuna |
| Salute | Nessuna |
| Categoria | Produttività |
| Email di contatto (pubblica) | madtown.gubbio@gmail.com, la stessa per tutti i progetti Mad Town; mai l'indirizzo personale |
| Questionario IARC | Tutte le risposte "No", con la stessa email di contatto |
| Asset creati con l'IA | Non etichettare |
| Stato di commerciante | Non commerciante (finché l'app è gratuita e senza acquisti) |

## Chiave di firma

La chiave **non è nel repository** (`android/.gitignore` esclude `key.properties` e `*.jks`).
È salvata sul PC di Cioti, in OneDrive:

```
C:\Users\cioti\OneDrive\Documenti\Key-ANDROID\VotoTracker\
├── upload-keystore.jks   chiave di upload
├── key.properties        alias e password (copia di quello in android/)
└── LEGGIMI.txt           cosa sono e come si usano
```

- Alias `upload`, creata il 21/12/2025, RSA 2048, valida fino al 2053.
- Certificato SHA-256: `98:94:A3:44:A4:67:BF:40:B2:4D:A4:42:EC:2F:A3:BE:D7:54:50:D2:58:6A:C3:C8:04:06:24:36:98:25:89:84`.
- È la stessa chiave della 1.1.0 installata a mano sul telefono, quindi la 2.0.0 si installa sopra senza disinstallare.
- Per firmare su un PC nuovo: copiare `key.properties` da OneDrive in `android/` del progetto. La riga
  `storeFile` punta già al `.jks` in OneDrive; se il percorso cambia, aggiornare solo quella riga.
- Le password sono solo in `key.properties`: **mai** scriverle nel repository, in chat o nei commit.

Gli screenshot per la scheda stanno sul PC in `store_screenshots/` del clone (escluso da git con
`.git/info/exclude`).
