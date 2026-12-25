# FEAT-013 — Grafici in diretta su Chromecast (premium)

Piano approvato da Cioti il 25/12/2026 ("Completo, pago più avanti"): schermata
TV nostra su Chromecast, telefono che continua a contare. Piano completo con
alternative e critica: doc "Voto Tracker — Grafici su Chromecast (premium)".

## Architettura

- **Telefono:** Cast SDK ufficiale (Kotlin, dietro un canale verso Flutter), app
  receiver registrata nella Google Cast SDK Developer Console (5 $ una tantum,
  li paga Cioti al passo C0).
- **TV:** Custom Web Receiver statico in `cast_receiver/v1/index.html`, da
  pubblicare su GitHub Pages (`/cast/v1/`). Non calcola niente: disegna lo
  stato che riceve.
- **Messaggi:** JSON sul canale `urn:x-cast:com.cioti.voto_tracker`, costruiti
  da `CastView.fromSnapshot` (`lib/services/cast_view.dart`) a partire da
  `ResultsSnapshot`, la stessa fonte di immagine, PDF e CSV.
- **Fuori dalla 2.1.0 gratuita:** niente libreria Cast né permessi nella build
  finché il premium non esce (interruttore `votoCast`, passo C3).

## Schema del messaggio (versione 1)

Ogni messaggio è lo **stato intero**: la TV non somma differenze.

| Campo | Tipo | Significato |
| --- | --- | --- |
| `v` | int | Versione dello schema. La TV mostra "Aggiorna Voto Tracker" se è diversa dalla sua |
| `id` | string | Id dello scrutinio. Un id nuovo azzera il progressivo |
| `seq` | int | Progressivo crescente. La TV scarta `seq` ≤ all'ultimo dello stesso `id` |
| `at` | string | Ora dell'ultimo aggiornamento, già formattata ("21:14") |
| `title` | string | Titolo dello scrutinio, massimo 120 caratteri |
| `count` | string | "120 di 180 schede" |
| `rest` | string | "60 rimanenti" o "Completato" |
| `outcome` | `{k, t}` | `k` ∈ win, math, tie… (vedi sotto); `t` testo già tradotto, vuoto se `k` = none |
| `labels` | `{ranking, trend, axis}` | Titoli dei pannelli e dell'asse |
| `rows` | lista | Candidati reali in ordine di classifica: `n` nome (max 60 caratteri, poi "…"), `v` voti, `p` percentuale formattata, `w` barra 0–1, `c` colore `#RRGGBB`, `r` posizione |
| `tech` | lista | Bianche e nulle, stessi campi senza `r` |
| `stack` | lista | Barra impilata: `w` quota sulle schede attese 0–1, `c` colore |
| `hist` | lista di liste | `hist[k][j]`: voti della riga `j` di `rows` al punto `k`; al massimo 120 punti, primo e ultimo sempre |

Valori di `outcome.k`: `win` (eletto), `math` (vittoria matematica), `end`
(pareggio, ballottaggio, quorum non raggiunto), `lead_tie` (pareggio in testa,
scrutinio in corso), `need` (voti che mancano alla vittoria), `none`.

Tetto: un messaggio resta sotto `CastView.maxBytes` (48 KB, sotto il limite di
64 KB dei messaggi Cast), anche con 30 candidati dal nome lungo.

## Criteri di accettazione

### C1 — Modello di vista (fatto)

- [x] Righe in ordine di classifica, bianche e nulle a parte senza posizione.
- [x] Testi tradotti in italiano e inglese, percentuali nel formato della lingua.
- [x] Esiti: eletto, vittoria matematica, pareggio, pareggio in testa, voti mancanti, nessun voto.
- [x] Scrutinio vuoto senza divisioni per zero.
- [x] Storia ricampionata a 120 punti, primo e ultimo punto sempre.
- [x] 30 candidati con nomi lunghi sotto il tetto in byte; nomi oltre 60 caratteri troncati.
- [x] Stesso stato, stesso messaggio (a parte `seq`).

Test: `test/cast_view_test.dart`. Rigenera anche i messaggi di prova della pagina
TV: `UPDATE_CAST_FIXTURES=true flutter test test/cast_view_test.dart`.

### C2 — Pagina TV (fatto)

- [x] Schermate: in corso, eletto, pareggio in testa, 8 e 20 candidati, vuoto,
      collegamento perso, in attesa, aggiorna l'app.
- [x] Fino a 10 candidati in una colonna, oltre in due.
- [x] Nessun elemento fuori dall'area sicura (margine del 5%) in nessuno stato:
      `node scripts/cast_receiver_check.js [cartella_screenshot]`.
- [x] Modalità dimostrazione (`index.html?demo`): scrutinio di 60 schede calcolato
      dal vero motore, uno stato ogni 1,2 s. Si apre in Chrome sul PC e si
      trasmette alla TV dal menu ⋮ → Trasmetti, gratis.
- [x] Receiver vero (senza parametri): carica il Cast SDK di Google solo lì,
      `disableIdleTimeout`, a fine sessione torna alla schermata neutra.

### Stato: sospeso (25/12/2026)

Cioti non paga la registrazione Cast. Fatti C1 e C2 (su master, demo su
https://vantaggi.github.io/voto_tracker/cast_receiver/v1/?demo). L'app di prova
per C0 è sul branch `claude/cast-prova-c0`, non unito: ponte nativo solo nella
build di debug, campo per l'ID del receiver, 2 test verdi, **APK mai compilato**
(429 di Maven Central). Per riprendere: registrazione da 5 $ con receiver
`https://vantaggi.github.io/voto_tracker/cast_receiver/v1/`, numero di serie
della TV fra i dispositivi di prova, compilare e provare l'APK di debug.

### C0 — Prova sul Chromecast vero (sospeso, serve la registrazione da 5 $)

- [ ] Console registrata, numero di serie della TV come dispositivo di prova.
- [ ] La classifica compare sulla TV entro 2 s dal voto in almeno 2 di 3 reti
      (Wi-Fi di casa, hotspot del telefono, rete ospiti).
- [ ] Misurare il limite reale dei messaggi e se servono regole di sicurezza
      (CSP) compatibili con il Cast SDK.

### C3–C6 (da fare, dopo il caricamento della 2.1.0)

Cast nativo con interruttore `votoCast` e stub, pulsante e stati, ciclo di vita,
prova completa: vedi il piano.
