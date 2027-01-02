package io.github.rafa11512.horarioescolar

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.widget.RemoteViews
import org.json.JSONObject
import java.util.Calendar

/**
 * Widget nativo de pantalla de inicio para consultar el calendario diario del alumno.
 */
class ScheduleWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
            appWidgetManager.notifyAppWidgetViewDataChanged(appWidgetId, R.id.widget_class_list)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val action = intent.action ?: return
        if (action == ACTION_PREV_DAY || action == ACTION_NEXT_DAY || action == ACTION_TODAY) {
            val appWidgetId = intent.getIntExtra(
                AppWidgetManager.EXTRA_APPWIDGET_ID,
                AppWidgetManager.INVALID_APPWIDGET_ID
            )
            if (appWidgetId == AppWidgetManager.INVALID_APPWIDGET_ID) return

            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            if (action == ACTION_TODAY) {
                prefs.edit()
                    .remove("$KEY_DAY_PREFIX$appWidgetId")
                    .remove("$KEY_DAY_DATE_PREFIX$appWidgetId")
                    .commit()
            } else {
                val days = readActiveDays(prefs)
                val currentDay = resolveSelectedDay(prefs, appWidgetId, days)
                val currentIndex = days.indexOf(currentDay).coerceAtLeast(0)
                val step = if (action == ACTION_NEXT_DAY) 1 else -1
                val nextIndex = (currentIndex + step + days.size) % days.size
                prefs.edit()
                    .putString("$KEY_DAY_PREFIX$appWidgetId", days[nextIndex])
                    .putString("$KEY_DAY_DATE_PREFIX$appWidgetId", currentDateStamp())
                    .commit()
            }

            val manager = AppWidgetManager.getInstance(context)
            updateAppWidget(context, manager, appWidgetId)
            manager.notifyAppWidgetViewDataChanged(appWidgetId, R.id.widget_class_list)
        } else if (action == ACTION_REFRESH_WIDGET) {
            refreshAllWidgets(context)
        }
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE).edit()
        for (id in appWidgetIds) {
            prefs.remove("$KEY_DAY_PREFIX$id")
            prefs.remove("$KEY_DAY_DATE_PREFIX$id")
        }
        prefs.apply()
    }

    companion object {
        const val PREFS_NAME = "horario_widget_prefs"
        const val KEY_PAYLOAD = "schedule_payload"
        const val KEY_DAY_PREFIX = "selected_day_"
        const val KEY_DAY_DATE_PREFIX = "selected_day_date_"
        const val ACTION_PREV_DAY = "io.github.rafa11512.horarioescolar.WIDGET_PREV_DAY"
        const val ACTION_NEXT_DAY = "io.github.rafa11512.horarioescolar.WIDGET_NEXT_DAY"
        const val ACTION_TODAY = "io.github.rafa11512.horarioescolar.WIDGET_TODAY"
        const val ACTION_REFRESH_WIDGET = "io.github.rafa11512.horarioescolar.WIDGET_REFRESH"

        private val DEFAULT_DAYS = listOf("Lun", "Mar", "Mie", "Jue", "Vie")
        private val ALL_DAYS = listOf("Lun", "Mar", "Mie", "Jue", "Vie", "Sab", "Dom")

        fun refreshAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, ScheduleWidgetProvider::class.java)
            )
            if (ids.isEmpty()) return
            for (id in ids) {
                updateAppWidget(context, manager, id)
                manager.notifyAppWidgetViewDataChanged(id, R.id.widget_class_list)
            }
        }

        fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val rawPayload = prefs.getString(KEY_PAYLOAD, null)
            val payload = parseJsonSafe(rawPayload)
            val activeDays = readActiveDays(prefs)
            val selectedDay = resolveSelectedDay(prefs, appWidgetId, activeDays)
            val todayCode = currentTodayDayCode()

            val draftName = payload?.optString("draftName", "").orEmpty()
            val term = payload?.optString("term", "").orEmpty()
            val summaryText = payload?.optString("summaryText", "").orEmpty()
            val hasCollisions = payload?.optBoolean("hasCollisions", false) ?: false

            val views = RemoteViews(context.packageName, R.layout.schedule_widget_layout)
            views.setTextViewText(
                R.id.widget_title,
                if (draftName.isNotEmpty()) draftName else "Horario Escolar"
            )
            views.setTextViewText(
                R.id.widget_subtitle,
                if (term.isNotEmpty()) term else "Toca para abrir HorarioEscolar"
            )
            views.setTextViewText(
                R.id.widget_day_label,
                if (selectedDay == todayCode) "Hoy · $selectedDay" else selectedDay
            )
            views.setTextViewText(
                R.id.widget_footer_summary,
                if (summaryText.isNotEmpty()) summaryText else "Sin clases sincronizadas"
            )
            views.setTextViewText(
                R.id.widget_status_badge,
                if (hasCollisions) "Con empalmes" else "Sin empalmes"
            )
            views.setTextColor(
                R.id.widget_status_badge,
                if (hasCollisions) 0xFFD65A5A.toInt() else 0xFF3D9970.toInt()
            )

            // Intent para abrir la app al tocar cabecera o pie
            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val openAppPending = PendingIntent.getActivity(
                context,
                appWidgetId,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_header_open_app, openAppPending)
            views.setOnClickPendingIntent(R.id.widget_footer, openAppPending)
            views.setOnClickPendingIntent(R.id.widget_empty_text, openAppPending)

            // Botones <, etiqueta de dia (volver a Hoy) y > para navegar entre dias en el widget
            views.setOnClickPendingIntent(
                R.id.widget_btn_prev_day,
                buildDayStepPendingIntent(context, appWidgetId, ACTION_PREV_DAY, 1000 + appWidgetId)
            )
            views.setOnClickPendingIntent(
                R.id.widget_day_label,
                buildDayStepPendingIntent(context, appWidgetId, ACTION_TODAY, 3000 + appWidgetId)
            )
            views.setOnClickPendingIntent(
                R.id.widget_btn_next_day,
                buildDayStepPendingIntent(context, appWidgetId, ACTION_NEXT_DAY, 2000 + appWidgetId)
            )

            val serviceIntent = Intent(context, ScheduleWidgetService::class.java).apply {
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
                putExtra("selected_day", selectedDay)
                data = Uri.parse(toUri(Intent.URI_INTENT_SCHEME))
            }
            views.setRemoteAdapter(R.id.widget_class_list, serviceIntent)
            views.setEmptyView(R.id.widget_class_list, R.id.widget_empty_text)
            val listTemplateFlags = PendingIntent.FLAG_UPDATE_CURRENT or
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    PendingIntent.FLAG_MUTABLE
                } else {
                    0
                }
            val listTemplatePending = PendingIntent.getActivity(
                context,
                4000 + appWidgetId,
                launchIntent,
                listTemplateFlags
            )
            views.setPendingIntentTemplate(R.id.widget_class_list, listTemplatePending)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }

        private fun buildDayStepPendingIntent(
            context: Context,
            appWidgetId: Int,
            action: String,
            requestCode: Int
        ): PendingIntent {
            val intent = Intent(context, ScheduleWidgetProvider::class.java).apply {
                this.action = action
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
            }
            return PendingIntent.getBroadcast(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }

        fun readActiveDays(prefs: android.content.SharedPreferences): List<String> {
            val payload = parseJsonSafe(prefs.getString(KEY_PAYLOAD, null)) ?: return DEFAULT_DAYS
            val arr = payload.optJSONArray("activeDays") ?: return DEFAULT_DAYS
            val result = mutableListOf<String>()
            for (i in 0 until arr.length()) {
                val day = arr.optString(i, "").trim()
                if (ALL_DAYS.contains(day) && !result.contains(day)) {
                    result.add(day)
                }
            }
            return if (result.isEmpty()) DEFAULT_DAYS else result
        }

        fun resolveSelectedDay(
            prefs: android.content.SharedPreferences,
            appWidgetId: Int,
            activeDays: List<String>
        ): String {
            val savedDate = prefs.getString("$KEY_DAY_DATE_PREFIX$appWidgetId", null)
            val saved = prefs.getString("$KEY_DAY_PREFIX$appWidgetId", null)
            if (savedDate == currentDateStamp() && saved != null && activeDays.contains(saved)) {
                return saved
            }
            val today = currentTodayDayCode()
            return if (activeDays.contains(today)) today else activeDays.first()
        }

        private fun currentDateStamp(): String {
            val cal = Calendar.getInstance()
            val year = cal.get(Calendar.YEAR)
            val month = cal.get(Calendar.MONTH) + 1
            val day = cal.get(Calendar.DAY_OF_MONTH)
            return "$year-$month-$day"
        }

        private fun currentTodayDayCode(): String {
            return when (Calendar.getInstance().get(Calendar.DAY_OF_WEEK)) {
                Calendar.MONDAY -> "Lun"
                Calendar.TUESDAY -> "Mar"
                Calendar.WEDNESDAY -> "Mie"
                Calendar.THURSDAY -> "Jue"
                Calendar.FRIDAY -> "Vie"
                Calendar.SATURDAY -> "Sab"
                Calendar.SUNDAY -> "Dom"
                else -> "Lun"
            }
        }

        fun parseJsonSafe(raw: String?): JSONObject? {
            if (raw.isNullOrBlank()) return null
            return try {
                JSONObject(raw)
            } catch (_: Exception) {
                null
            }
        }
    }
}
