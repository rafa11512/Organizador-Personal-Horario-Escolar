package io.github.rafa11512.horarioescolar

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import org.json.JSONArray

/**
 * Servicio proveedor de filas dinamicas para la lista de clases del widget.
 */
class ScheduleWidgetService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory {
        return ScheduleWidgetFactory(applicationContext, intent)
    }
}

private data class WidgetSlotItem(
    val subject: String,
    val start: String,
    val end: String,
    val meta: String,
    val colorInt: Int
)

private class ScheduleWidgetFactory(
    private val context: Context,
    intent: Intent
) : RemoteViewsService.RemoteViewsFactory {

    private val appWidgetId: Int = intent.getIntExtra(
        AppWidgetManager.EXTRA_APPWIDGET_ID,
        AppWidgetManager.INVALID_APPWIDGET_ID
    )
    private var items: List<WidgetSlotItem> = emptyList()

    override fun onCreate() {
        loadItems()
    }

    override fun onDataSetChanged() {
        loadItems()
    }

    override fun onDestroy() {
        items = emptyList()
    }

    override fun getCount(): Int = items.size

    override fun getViewAt(position: Int): RemoteViews {
        if (position < 0 || position >= items.size) {
            return RemoteViews(context.packageName, R.layout.schedule_widget_item)
        }
        val item = items[position]
        val views = RemoteViews(context.packageName, R.layout.schedule_widget_item)
        views.setTextViewText(R.id.widget_item_subject, item.subject)
        views.setTextViewText(R.id.widget_item_start, item.start)
        views.setTextViewText(R.id.widget_item_end, item.end)
        views.setTextViewText(R.id.widget_item_meta, item.meta)
        views.setInt(R.id.widget_item_color_bar, "setBackgroundColor", item.colorInt)
        views.setOnClickFillInIntent(R.id.widget_item_root, Intent())
        return views
    }

    override fun getLoadingView(): RemoteViews? = null

    override fun getViewTypeCount(): Int = 1

    override fun getItemId(position: Int): Long = position.toLong()

    override fun hasStableIds(): Boolean = false

    private fun loadItems() {
        val prefs = context.getSharedPreferences(
            ScheduleWidgetProvider.PREFS_NAME,
            Context.MODE_PRIVATE
        )
        val payload = ScheduleWidgetProvider.parseJsonSafe(
            prefs.getString(ScheduleWidgetProvider.KEY_PAYLOAD, null)
        )
        if (payload == null) {
            items = emptyList()
            return
        }

        val activeDays = ScheduleWidgetProvider.readActiveDays(prefs)
        val selectedDay = ScheduleWidgetProvider.resolveSelectedDay(
            prefs,
            appWidgetId,
            activeDays
        )
        val daysObj = payload.optJSONObject("days")
        val daySlots = daysObj?.optJSONArray(selectedDay) ?: JSONArray()

        val loaded = mutableListOf<WidgetSlotItem>()
        for (i in 0 until daySlots.length()) {
            val obj = daySlots.optJSONObject(i) ?: continue
            val subject = obj.optString("subject", "Materia")
            val start = obj.optString("start", "--:--")
            val end = obj.optString("end", "--:--")
            val group = obj.optString("group", "")
            val classroom = obj.optString("classroom", "")
            val colorHex = obj.optString("color", "#2F6FA8")
            val meta = buildString {
                if (group.isNotEmpty()) append("Gpo $group")
                if (classroom.isNotEmpty()) {
                    if (isNotEmpty()) append(" · ")
                    append(classroom)
                }
            }.ifEmpty { "Sin aula" }

            loaded.add(
                WidgetSlotItem(
                    subject = subject,
                    start = start,
                    end = end,
                    meta = meta,
                    colorInt = parseSafeColor(colorHex)
                )
            )
        }
        items = loaded
    }

    private fun parseSafeColor(hex: String): Int {
        return try {
            Color.parseColor(hex)
        } catch (_: Exception) {
            0xFF2F6FA8.toInt()
        }
    }
}
