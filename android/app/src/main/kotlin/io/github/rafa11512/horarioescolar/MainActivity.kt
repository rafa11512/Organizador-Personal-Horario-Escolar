package io.github.rafa11512.horarioescolar

import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val WIDGET_CHANNEL = "io.github.rafa11512.horarioescolar/widget"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WIDGET_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "updateScheduleWidget" -> {
                        val payload = call.argument<String>("payload")
                        if (payload != null) {
                            val prefs = applicationContext.getSharedPreferences(
                                ScheduleWidgetProvider.PREFS_NAME,
                                Context.MODE_PRIVATE
                            )
                            prefs.edit()
                                .putString(ScheduleWidgetProvider.KEY_PAYLOAD, payload)
                                .commit()
                            ScheduleWidgetProvider.refreshAllWidgets(applicationContext)
                        }
                        result.success(true)
                    }

                    else -> result.notImplemented()
                }
            }
    }
}
