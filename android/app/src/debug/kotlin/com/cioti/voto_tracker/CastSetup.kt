package com.cioti.voto_tracker

import android.app.Activity
import android.content.Context
import androidx.mediarouter.media.MediaRouter
import com.google.android.gms.cast.framework.CastContext
import com.google.android.gms.cast.framework.CastSession
import com.google.android.gms.cast.framework.SessionManagerListener
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/**
 * Ponte Chromecast della build di prova (FEAT-013, passo C0).
 *
 * Canale `com.cioti.voto_tracker/cast`. Da Flutter: init, setReceiverId,
 * startScan, stopScan, select, stop, send. Verso Flutter: routes (lista dei
 * dispositivi), session (stato della trasmissione).
 */
object CastSetup {
    private const val CHANNEL = "com.cioti.voto_tracker/cast"
    private const val NAMESPACE = "urn:x-cast:com.cioti.voto_tracker"
    private const val PREFS = "cast_prova"
    private const val KEY_ID = "receiver_id"

    /** Default Media Receiver: basta per vedere i dispositivi, non la nostra pagina. */
    const val DEFAULT_RECEIVER = "CC1AD845"

    fun receiverId(context: Context): String =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_ID, null) ?: DEFAULT_RECEIVER

    fun register(activity: Activity, engine: FlutterEngine) {
        val app = activity.applicationContext
        val channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
        var cast: CastContext? = null
        val router = MediaRouter.getInstance(app)

        fun send(method: String, args: Any?) =
            activity.runOnUiThread { channel.invokeMethod(method, args) }

        fun sessionState(state: String, device: String? = null, code: Int? = null) =
            send("session", mapOf("state" to state, "device" to device, "code" to code))

        val listener = object : SessionManagerListener<CastSession> {
            override fun onSessionStarting(s: CastSession) = sessionState("connecting")
            override fun onSessionStarted(s: CastSession, id: String) =
                sessionState("connected", s.castDevice?.friendlyName)
            override fun onSessionStartFailed(s: CastSession, error: Int) =
                sessionState("error", code = error)
            override fun onSessionEnding(s: CastSession) {}
            override fun onSessionEnded(s: CastSession, error: Int) = sessionState("idle")
            override fun onSessionResuming(s: CastSession, id: String) = sessionState("connecting")
            override fun onSessionResumed(s: CastSession, suspended: Boolean) =
                sessionState("connected", s.castDevice?.friendlyName)
            override fun onSessionResumeFailed(s: CastSession, error: Int) =
                sessionState("error", code = error)
            override fun onSessionSuspended(s: CastSession, reason: Int) =
                sessionState("connecting")
        }

        val routerCallback = object : MediaRouter.Callback() {
            fun publish(r: MediaRouter) {
                val selector = cast?.mergedSelector ?: return
                val list = r.routes
                    .filter { !it.isDefault && it.isEnabled && it.matchesSelector(selector) }
                    .map { mapOf("id" to it.id, "name" to it.name, "desc" to it.description) }
                send("routes", list)
            }
            override fun onRouteAdded(r: MediaRouter, route: MediaRouter.RouteInfo) = publish(r)
            override fun onRouteRemoved(r: MediaRouter, route: MediaRouter.RouteInfo) = publish(r)
            override fun onRouteChanged(r: MediaRouter, route: MediaRouter.RouteInfo) = publish(r)
        }

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "init" -> {
                    if (cast != null) {
                        result.success(mapOf("available" to true, "receiverId" to receiverId(app)))
                        return@setMethodCallHandler
                    }
                    CastContext.getSharedInstance(app, Executors.newSingleThreadExecutor())
                        .addOnSuccessListener(activity) { ctx ->
                            cast = ctx
                            ctx.sessionManager.addSessionManagerListener(listener, CastSession::class.java)
                            val current = ctx.sessionManager.currentCastSession
                            if (current?.isConnected == true) {
                                sessionState("connected", current.castDevice?.friendlyName)
                            }
                            result.success(mapOf("available" to true, "receiverId" to receiverId(app)))
                        }
                        .addOnFailureListener(activity) { e ->
                            // Es. Google Play Services assenti: niente Cast, nessun crash.
                            result.success(mapOf("available" to false, "error" to e.toString()))
                        }
                }
                "setReceiverId" -> {
                    val id = (call.arguments as? String)?.trim()?.uppercase().orEmpty()
                    val prefs = app.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
                    if (id.isEmpty()) prefs.remove(KEY_ID) else prefs.putString(KEY_ID, id)
                    prefs.apply()
                    cast?.setReceiverApplicationId(receiverId(app))
                    result.success(receiverId(app))
                }
                "startScan" -> {
                    val selector = cast?.mergedSelector
                    if (selector == null) {
                        result.success(false)
                    } else {
                        router.addCallback(selector, routerCallback, MediaRouter.CALLBACK_FLAG_REQUEST_DISCOVERY)
                        routerCallback.publish(router)
                        result.success(true)
                    }
                }
                "stopScan" -> {
                    router.removeCallback(routerCallback)
                    result.success(null)
                }
                "select" -> {
                    val route = router.routes.firstOrNull { it.id == call.arguments }
                    route?.select()
                    result.success(route != null)
                }
                "stop" -> {
                    cast?.sessionManager?.endCurrentSession(true)
                    result.success(null)
                }
                "send" -> {
                    val session = cast?.sessionManager?.currentCastSession
                    if (session == null || !session.isConnected) {
                        result.success(false)
                    } else {
                        session.sendMessage(NAMESPACE, call.arguments as String)
                            .setResultCallback { status ->
                                if (!status.isSuccess) {
                                    send("sendFailed", status.statusCode)
                                }
                            }
                        result.success(true)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
