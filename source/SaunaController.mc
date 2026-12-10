// ABOUTME: Runs a sauna session on the watch: the once-a-second timer, readings, chimes and activity recording.
// ABOUTME: The screen and buttons go through it; the timing rules themselves live in SaunaSession and SaunaClock.

import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.ActivityRecording;
import Toybox.Lang;
import Toybox.Sensor;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

class SaunaController {

    private var _session as SaunaSession;
    private var _recording as ActivityRecording.Session?;
    private var _heartRate as Number?;
    private var _temperature as Float?;
    private var _metric as Metric.Kind = Metric.METRIC_HEART_RATE;
    private var _timer as Timer.Timer;
    private var _lastTickMs as Number;

    public function initialize() {
        _session = new SaunaSession(Settings.clock());
        _lastTickMs = System.getTimer();
        _timer = new Timer.Timer();
        _timer.start(method(:onTimer), 1000, true);
        Sensor.setEnabledSensors([Sensor.SENSOR_HEARTRATE]);
        Sensor.enableSensorEvents(method(:onSensor));
    }

    public function session() as SaunaSession {
        return _session;
    }

    //! Which reading the bottom line shows.
    public function metric() as Metric.Kind {
        return _metric;
    }

    //! The DOWN button: show the next reading.
    public function nextMetric() as Void {
        _metric = Metric.next(_metric);
        WatchUi.requestUpdate();
    }

    //! The shown reading: beats per minute, stress score or degrees Celsius; null when the watch has none.
    public function metricValue() as Numeric? {
        if (_metric == Metric.METRIC_HEART_RATE) {
            return _heartRate;
        }
        if (_metric == Metric.METRIC_TEMPERATURE) {
            return _temperature;
        }
        var activity = ActivityMonitor.getInfo();
        return (activity has :stressScore) ? activity.stressScore : null;
    }

    //! The START button: start recording, pause it or resume it.
    public function toggle() as Void {
        catchUp();
        var wasReady = _session.state() == SaunaSession.STATE_READY;
        _session.toggle();
        if (wasReady) {
            _recording = ActivityRecording.createSession({:name=>"Sauna", :sport=>Activity.SPORT_GENERIC});
            Chime.playStart();
        }
        var recording = _recording;
        if (recording != null) {
            if (_session.state() == SaunaSession.STATE_RUNNING) {
                recording.start();
            } else {
                recording.stop();
            }
        }
        WatchUi.requestUpdate();
    }

    //! DOWN while paused: end the current phase now.
    public function skip() as Void {
        onPhasesEnded(_session.skip());
        WatchUi.requestUpdate();
    }

    //! End the session before the clock runs out and save what was recorded.
    public function saveEarly() as Void {
        _session.finish();
        save();
        WatchUi.requestUpdate();
    }

    //! Throw the recording away and leave the app.
    public function discard() as Void {
        var recording = _recording;
        if (recording != null) {
            if (recording.isRecording()) {
                recording.stop();
            }
            recording.discard();
            _recording = null;
        }
        System.exit();
    }

    //! Pick up changed settings, unless a session has already started.
    public function reloadSettings() as Void {
        if (_session.state() == SaunaSession.STATE_READY) {
            _session = new SaunaSession(Settings.clock());
            WatchUi.requestUpdate();
        }
    }

    //! The app is closing: keep whatever was recorded.
    public function shutdown() as Void {
        _timer.stop();
        Sensor.enableSensorEvents(null);
        save();
    }

    public function onTimer() as Void {
        catchUp();
        WatchUi.requestUpdate();
    }

    public function onSensor(info as Sensor.Info) as Void {
        _heartRate = info.heartRate;
        _temperature = info.temperature;
    }

    //! Count the running time since the last tick and react to phases that ended.
    private function catchUp() as Void {
        var now = System.getTimer();
        var ended = _session.tick(now - _lastTickMs);
        _lastTickMs = now;
        onPhasesEnded(ended);
    }

    //! Chime and mark a lap when a phase ends; save when the last one has.
    private function onPhasesEnded(ended as Number) as Void {
        if (ended == 0) {
            return;
        }
        if (_session.state() == SaunaSession.STATE_FINISHED) {
            save();
            Chime.playSessionEnd();
        } else {
            var recording = _recording;
            if (recording != null) {
                recording.addLap();
            }
            Chime.playPhaseEnd();
        }
    }

    private function save() as Void {
        var recording = _recording;
        if (recording == null) {
            return;
        }
        if (recording.isRecording()) {
            recording.stop();
        }
        recording.save();
        _recording = null;
    }
}
