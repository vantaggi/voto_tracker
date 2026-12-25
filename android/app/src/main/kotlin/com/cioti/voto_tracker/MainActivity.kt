package com.cioti.voto_tracker

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Chromecast: vero solo nella build di prova (src/debug), vuoto in
        // release e profile, così la build del Play Store non contiene il
        // Cast SDK (FEAT-013, passo C0).
        CastSetup.register(this, flutterEngine)
    }
}
