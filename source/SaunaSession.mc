// ABOUTME: A sauna session as the watch buttons drive it: ready, running, paused or finished.
// ABOUTME: Its clock moves while running or when a phase is skipped while paused; it finishes when the clock runs out or it is saved early.

import Toybox.Lang;

class SaunaSession {

    enum State {
        STATE_READY,
        STATE_RUNNING,
        STATE_PAUSED,
        STATE_FINISHED
    }

    private var _clock as SaunaClock;
    private var _state as State = STATE_READY;

    public function initialize(clock as SaunaClock) {
        _clock = clock;
    }

    public function clock() as SaunaClock {
        return _clock;
    }

    public function state() as State {
        return _state;
    }

    //! The START button: start when ready, pause when running, resume when paused.
    public function toggle() as Void {
        if (_state == STATE_RUNNING) {
            _state = STATE_PAUSED;
        } else if (_state != STATE_FINISHED) {
            _state = STATE_RUNNING;
        }
    }

    //! Let running time pass.
    //! @return How many phases ended, finishing included
    public function tick(milliseconds as Number) as Number {
        if (_state != STATE_RUNNING) {
            return 0;
        }
        var ended = _clock.advance(milliseconds);
        if (_clock.isFinished()) {
            _state = STATE_FINISHED;
        }
        return ended;
    }

    //! While paused, jump to the end of the current phase and stay paused.
    //! @return How many phases ended: 1, or 0 when not paused
    public function skip() as Number {
        if (_state != STATE_PAUSED) {
            return 0;
        }
        var ended = _clock.skipPhase();
        if (_clock.isFinished()) {
            _state = STATE_FINISHED;
        }
        return ended;
    }

    //! End the session before the clock runs out.
    public function finish() as Void {
        _state = STATE_FINISHED;
    }
}
