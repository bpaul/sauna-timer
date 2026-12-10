// ABOUTME: Runs a sauna session on the watch: the once-a-second timer, heart rate, alerts and activity recording.
// ABOUTME: The screen and buttons go through it; the timing rules themselves live in SaunaSession and SaunaClock.

import Toybox.Activity;
import Toybox.ActivityRecording;
import Toybox.Attention;
import Toybox.Lang;
import Toybox.Sensor;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

class SaunaController {

    private var _session as SaunaSession;
    private var _recording as ActivityRecording.Session?;
    private var _heartRate as Number?;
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

    //! Beats per minute, or null before the first reading.
    public function heartRate() as Number? {
        return _heartRate;
    }

    //! The START button: start recording, pause it or resume it.
    public function toggle() as Void {
        catchUp();
        var wasReady = _session.state() == SaunaSession.STATE_READY;
        _session.toggle();
        if (wasReady) {
            _recording = ActivityRecording.createSession({:name=>"Sauna", :sport=>Activity.SPORT_GENERIC});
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
    }

    //! Count the running time since the last tick and react to phases that ended.
    private function catchUp() as Void {
        var now = System.getTimer();
        var ended = _session.tick(now - _lastTickMs);
        _lastTickMs = now;
        if (ended == 0) {
            return;
        }
        if (_session.state() == SaunaSession.STATE_FINISHED) {
            save();
            alert(Attention.TONE_SUCCESS, 3);
        } else {
            var recording = _recording;
            if (recording != null) {
                recording.addLap();
            }
            alert(Attention.TONE_INTERVAL_ALERT, 2);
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

    //! Beep once and buzz a number of times.
    private function alert(tone as Attention.Tone, buzzes as Number) as Void {
        if (Attention has :playTone) {
            Attention.playTone(tone);
        }
        if (Attention has :vibrate) {
            var pattern = [] as Array<Attention.VibeProfile>;
            for (var i = 0; i < buzzes; i++) {
                if (i > 0) {
                    pattern.add(new Attention.VibeProfile(0, 200));
                }
                pattern.add(new Attention.VibeProfile(100, 400));
            }
            Attention.vibrate(pattern);
        }
    }
}
