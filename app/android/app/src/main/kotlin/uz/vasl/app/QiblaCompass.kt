package uz.vasl.app

import android.app.Activity
import android.content.Context
import android.hardware.GeomagneticField
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.view.Surface
import io.flutter.plugin.common.EventChannel

internal class QiblaCompass(private val activity: Activity) :
    EventChannel.StreamHandler, SensorEventListener {
    private val manager = activity.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private val sensor = manager.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
        ?: manager.getDefaultSensor(Sensor.TYPE_GEOMAGNETIC_ROTATION_VECTOR)
    private val deviceMatrix = FloatArray(9)
    private val screenMatrix = FloatArray(9)
    private val orientation = FloatArray(3)
    private var sink: EventChannel.EventSink? = null
    private var declination = 0f
    private var foreground = false

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        val origin = arguments as? Map<*, *>
        val latitude = origin?.get("latitude") as? Number
        val longitude = origin?.get("longitude") as? Number
        val at = origin?.get("at") as? Number
        if (latitude == null || longitude == null || at == null) {
            events.error("compass", "Missing compass origin or time", null)
            return
        }
        declination = GeomagneticField(
            latitude.toFloat(), longitude.toFloat(), 0f, at.toLong(),
        ).declination
        sink = events
        start()
    }

    override fun onCancel(arguments: Any?) {
        manager.unregisterListener(this)
        sink = null
    }

    fun resume() {
        foreground = true
        start()
    }

    fun pause() {
        foreground = false
        manager.unregisterListener(this)
        sink?.success(emptyMap<String, Any>())
    }

    private fun start() {
        val events = sink ?: return
        if (!foreground) return
        if (sensor == null || !manager.registerListener(this, sensor, SensorManager.SENSOR_DELAY_UI)) {
            events.success(emptyMap<String, Any>())
        }
    }

    override fun onSensorChanged(event: SensorEvent) {
        if (!foreground) return
        if (event.accuracy <= SensorManager.SENSOR_STATUS_UNRELIABLE) {
            sink?.success(mapOf("needsCalibration" to true))
            return
        }
        val axes = when (activity.window.decorView.display?.rotation) {
            Surface.ROTATION_90 -> SensorManager.AXIS_Y to SensorManager.AXIS_MINUS_X
            Surface.ROTATION_180 -> SensorManager.AXIS_MINUS_X to SensorManager.AXIS_MINUS_Y
            Surface.ROTATION_270 -> SensorManager.AXIS_MINUS_Y to SensorManager.AXIS_X
            else -> SensorManager.AXIS_X to SensorManager.AXIS_Y
        }
        SensorManager.getRotationMatrixFromVector(deviceMatrix, event.values)
        SensorManager.remapCoordinateSystem(deviceMatrix, axes.first, axes.second, screenMatrix)
        val magnetic = Math.toDegrees(SensorManager.getOrientation(screenMatrix, orientation)[0].toDouble())
        sink?.success(mapOf("heading" to magnetic + declination))
    }

    override fun onAccuracyChanged(sensor: Sensor, accuracy: Int) {
        if (foreground && accuracy <= SensorManager.SENSOR_STATUS_UNRELIABLE) {
            sink?.success(mapOf("needsCalibration" to true))
        }
    }
}
