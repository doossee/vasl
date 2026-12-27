package uz.vasl.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ApplicationInfo
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var compass: QiblaCompass? = null
    private var compassChannel: EventChannel? = null
    private lateinit var journalProtectionChannel: MethodChannel
    private lateinit var reminderChannel: MethodChannel
    private lateinit var widgetSnapshotChannel: MethodChannel
    private lateinit var widgetLaunchChannel: MethodChannel
    private var widgetTestChannel: MethodChannel? = null
    private var countdownTestChannel: MethodChannel? = null
    private var prayerCountdownChannel: MethodChannel? = null
    private var pendingWidgetDestination: String? = null

    private val clockChanges = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            reminderChannel.invokeMethod("changed", null)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val compassHandler = QiblaCompass(this)
        compass = compassHandler
        compassChannel = EventChannel(flutterEngine.dartExecutor.binaryMessenger, "uz.vasl.app/compass")
        compassChannel?.setStreamHandler(compassHandler)
        journalProtectionChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "uz.vasl.app/prayer_journal_protection",
        )
        journalProtectionChannel.setMethodCallHandler(PrayerJournalProtection()::handle)
        val widgetStore = PrayerWidgetSnapshotStore(applicationContext)
        widgetSnapshotChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "uz.vasl.app/prayer_widget_snapshot",
        )
        widgetSnapshotChannel.setMethodCallHandler(widgetStore::handle)
        pendingWidgetDestination = WidgetNavigation.destination(intent)
        widgetLaunchChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "uz.vasl.app/prayer_widget_launch",
        )
        widgetLaunchChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "takeInitial" -> {
                    val destination = pendingWidgetDestination
                    pendingWidgetDestination = null
                    if (destination != null) WidgetNavigation.clear(intent)
                    result.success(destination)
                }
                else -> result.notImplemented()
            }
        }
        if ((applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0) {
            val bridge = WidgetTestBridge(this)
            widgetTestChannel = MethodChannel(
                flutterEngine.dartExecutor.binaryMessenger,
                "uz.vasl.app/prayer_widget_test",
            ).also { it.setMethodCallHandler(bridge::handle) }
            val countdownBridge = PrayerCountdownTestBridge(this)
            countdownTestChannel = MethodChannel(
                flutterEngine.dartExecutor.binaryMessenger,
                "uz.vasl.app/prayer_countdown_test",
            ).also { it.setMethodCallHandler(countdownBridge::handle) }
        }
        prayerCountdownChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "uz.vasl.app/prayer_countdown",
        ).also { channel ->
            channel.setMethodCallHandler { call, result ->
                if (call.method == "refresh") {
                    PrayerCountdownNotifier.update(this)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        }
        val alarms = PrayerReminderAlarms(this)
        reminderChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "uz.vasl.app/prayer_reminders")
        PrayerReminderReceiver.onFajrAlarmDelivered = {
            reminderChannel.invokeMethod("fajrAlarmDelivered", null)
        }
        reminderChannel.setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "status" -> result.success(alarms.status())
                    "pending" -> result.success(alarms.pending())
                    "schedule" -> {
                        alarms.schedule(
                            requireNotNull(call.argument<String>("id")),
                            requireNotNull(call.argument<Number>("at")).toLong(),
                            requireNotNull(call.argument<String>("mode")),
                            requireNotNull(call.argument<String>("title")),
                            requireNotNull(call.argument<String>("channel")),
                        )
                        result.success(null)
                    }
                    "cancel" -> {
                        alarms.cancel(requireNotNull(call.argument<String>("id")))
                        result.success(null)
                    }
                    "openSettings" -> {
                        alarms.openSettings(requireNotNull(call.argument<String>("recovery")))
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (error: RuntimeException) {
                result.error("prayer_reminders", error.message, null)
            }
        }
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_TIMEZONE_CHANGED)
            addAction(Intent.ACTION_TIME_CHANGED)
            if (Build.VERSION.SDK_INT >= 31) {
                addAction(android.app.AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED)
            }
        }
        if (Build.VERSION.SDK_INT >= 33) {
            registerReceiver(clockChanges, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(clockChanges, filter)
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        compass?.onCancel(null)
        compassChannel?.setStreamHandler(null)
        compassChannel = null
        compass = null
        unregisterReceiver(clockChanges)
        PrayerReminderReceiver.onFajrAlarmDelivered = null
        journalProtectionChannel.setMethodCallHandler(null)
        reminderChannel.setMethodCallHandler(null)
        widgetSnapshotChannel.setMethodCallHandler(null)
        widgetLaunchChannel.setMethodCallHandler(null)
        widgetTestChannel?.setMethodCallHandler(null)
        widgetTestChannel = null
        countdownTestChannel?.setMethodCallHandler(null)
        countdownTestChannel = null
        prayerCountdownChannel?.setMethodCallHandler(null)
        prayerCountdownChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val destination = WidgetNavigation.destination(intent) ?: return
        WidgetNavigation.clear(intent)
        if (::widgetLaunchChannel.isInitialized) {
            widgetLaunchChannel.invokeMethod("open", destination)
        } else {
            pendingWidgetDestination = destination
        }
    }

    override fun onResume() {
        super.onResume()
        compass?.resume()
        PrayerCountdownNotifier.update(this)
    }

    override fun onPause() {
        compass?.pause()
        super.onPause()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == reminderRequestCode) reminderChannel.invokeMethod("changed", null)
    }
}
