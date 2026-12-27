package vn.vhs.tuiam

import android.content.Context
import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

object NotifBridge {
    @JvmStatic
    fun register(engine: FlutterEngine, ctx: Context) {
        MethodChannel(engine.dartExecutor.binaryMessenger, "tuiam/notif").setMethodCallHandler { call, result ->
            when (call.method) {
                "openAccessSettings" -> {
                    ctx.startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                    result.success(null)
                }
                "setConfig" -> {
                    NotifStore.setConfig(ctx, call.argument<Boolean>("enabled") == true,
                        (call.argument<List<String>>("pkgs") ?: emptyList()).toSet())
                    result.success(null)
                }
                "drain" -> result.success(NotifStore.drain(ctx))
                else -> result.notImplemented()
            }
        }
    }
}
