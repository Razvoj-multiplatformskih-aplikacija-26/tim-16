package rs.svezko.pickup_calendar

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.provider.CalendarContract
import io.flutter.embedding.engine.plugins.FlutterPlugin

class PickupCalendarPlugin : FlutterPlugin,CalendarApi {
    private lateinit var context:Context

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding)
    {
        context = binding.applicationContext
        CalendarApi.setUp(binding.binaryMessenger, this)
    }
    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        CalendarApi.setUp(binding.binaryMessenger, null)
    }

    override fun addEvent(event: CalendarEventMessage):AddEventResult {
        val intent= Intent(Intent.ACTION_INSERT)
            .setData(CalendarContract.Events.CONTENT_URI)
            .putExtra(CalendarContract.Events.TITLE, event.title)
            .putExtra(CalendarContract.Events.DESCRIPTION, event.description)
            .putExtra(CalendarContract.Events.EVENT_LOCATION, event.location)
            .putExtra(CalendarContract.EXTRA_EVENT_BEGIN_TIME, event.beginMillis)
            .putExtra(CalendarContract.EXTRA_EVENT_END_TIME, event.endMillis)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        return try {
            context.startActivity(intent)
            AddEventResult.OPENED
        }catch (e: ActivityNotFoundException)
        {
            AddEventResult.NO_CALENDAR_APP
        }
    }
}