# UI-012 — Identità visiva "Scheda"

Richiesta del 24/12/2026: l'app "sembra fatta con l'IA", serve più personalità,
con Material 3 Expressive come aiuto. Scelta fra tre direzioni (Scheda,
Tabellone, Expressive puro) dopo tre giri difesa/accusa. Bozze, render e
confronto: project files `identita/` (`finale/confronto.md`).

## Requisiti

1. Schema del brand carta e grafite, chiaro e scuro (`AppTheme.brandScheme`);
   nessun colore saturo d'interfaccia, il colore resta ai candidati.
2. Bitter (OFL, negli asset) per `display*`, `headline*`, `titleLarge`.
3. Colore di sistema spento di default; acceso, cambia solo i colori.
4. + dei candidati in variante Material 3 Expressive (medium, square).
5. Stanghette a gruppi di cinque sotto ogni candidato (14 dp) e nelle tessere
   della Lettura schede (24 dp), ad altezza fissa.
6. Bollino a biscotto col colore del vincitore nel riepilogo, solo con un
   eletto, senza cambiare l'altezza del riepilogo.

## Criteri di accettazione

- `flutter analyze` pulito, `flutter test` verde.
- `home_stable_layout_test.dart` verde: + e nomi non si spostano mai.
- `accessibility_test.dart` verde (testo al 200%), `design_tokens_test.dart`
  verde (niente letterali di stile nei widget).
- `identity_test.dart`: stanghette di altezza fissa con 0 e 300 voti, solo
  ridisegno se cambiano i voti; contrasti ≥ 4,5:1 di primario, testo
  secondario ed esito; bollino assente senza eletto e presente con un eletto.
- `candidate_palette_test.dart` verde: candidati ≥ 3:1 sulle nuove superfici.
- Golden della Home rigenerati e guardati.
