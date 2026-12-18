package pa.ac.utp.utp_hub

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class UtpAppWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.utp_appwidget_layout).apply {
                val classTitle = widgetData.getString("widget_class_title", "Sin clases registradas")
                val classRoom = widgetData.getString("widget_class_room", "")
                val taskText = widgetData.getString("widget_task_text", "Conecta tus cuentas en UTP Hub")

                setTextViewText(R.id.widget_class_title, classTitle)
                setTextViewText(R.id.widget_class_room, classRoom)
                setTextViewText(R.id.widget_task_text, taskText)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
