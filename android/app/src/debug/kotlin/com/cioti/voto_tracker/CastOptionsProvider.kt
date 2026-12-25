package com.cioti.voto_tracker

import android.content.Context
import com.google.android.gms.cast.framework.CastOptions
import com.google.android.gms.cast.framework.OptionsProvider
import com.google.android.gms.cast.framework.SessionProvider

/** Opzioni Cast della build di prova: l'ID del receiver lo inserisce l'utente. */
class CastOptionsProvider : OptionsProvider {
    override fun getCastOptions(context: Context): CastOptions =
        CastOptions.Builder()
            .setReceiverApplicationId(CastSetup.receiverId(context))
            .build()

    override fun getAdditionalSessionProviders(context: Context): List<SessionProvider>? = null
}
