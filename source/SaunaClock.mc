// ABOUTME: The sauna session's timing: rounds of a sauna period followed by an optional cool-down.
// ABOUTME: It knows only elapsed running time, so pausing is simply not advancing it.

import Toybox.Lang;

class SaunaClock {

    enum Phase {
        PHASE_SAUNA,
        PHASE_COOL,
        PHASE_DONE
    }

    private var _saunaMs as Number;
    private var _coolMs as Number;
    private var _rounds as Number;
    private var _roundMs as Number;
    private var _totalMs as Number;
    private var _elapsedMs as Number = 0;

    //! @param saunaSeconds Length of each sauna period
    //! @param coolSeconds Length of each cool-down; 0 skips cool-downs
    //! @param rounds Number of rounds, each a sauna period then a cool-down
    public function initialize(saunaSeconds as Number, coolSeconds as Number, rounds as Number) {
        _saunaMs = saunaSeconds * 1000;
        _coolMs = coolSeconds * 1000;
        _rounds = rounds;
        _roundMs = _saunaMs + _coolMs;
        _totalMs = _roundMs * _rounds;
    }

    //! Move the clock forward by running time.
    //! @return How many phases ended during this step, finishing included
    public function advance(milliseconds as Number) as Number {
        var before = phasesEnded(_elapsedMs);
        _elapsedMs += milliseconds;
        if (_elapsedMs > _totalMs) {
            _elapsedMs = _totalMs;
        }
        return phasesEnded(_elapsedMs) - before;
    }

    //! Jump to the end of the current phase.
    //! @return How many phases ended: 1, or 0 once finished
    public function skipPhase() as Number {
        if (isFinished()) {
            return 0;
        }
        var phaseEndMs = inSauna() ? _saunaMs : _roundMs;
        return advance(phaseEndMs - withinRoundMs());
    }

    public function isFinished() as Boolean {
        return _elapsedMs >= _totalMs;
    }

    public function hasCoolDown() as Boolean {
        return _coolMs > 0;
    }

    public function phase() as Phase {
        if (isFinished()) {
            return PHASE_DONE;
        }
        return inSauna() ? PHASE_SAUNA : PHASE_COOL;
    }

    //! The current round, counted from 1; the last round once finished.
    public function round() as Number {
        if (isFinished()) {
            return _rounds;
        }
        return _elapsedMs / _roundMs + 1;
    }

    public function rounds() as Number {
        return _rounds;
    }

    //! Whole seconds left in the current phase, a started second counting as a whole one.
    public function remainingSeconds() as Number {
        if (isFinished()) {
            return 0;
        }
        var phaseEndMs = inSauna() ? _saunaMs : _roundMs;
        return (phaseEndMs - withinRoundMs() + 999) / 1000;
    }

    //! How full the sauna ring is: the current sauna period, full through the cool-down after it.
    public function saunaProgress() as Float {
        if (isFinished() || !inSauna()) {
            return 1.0f;
        }
        return withinRoundMs().toFloat() / _saunaMs;
    }

    //! How full the cool-down ring is: empty during the sauna, then the current cool-down.
    public function coolProgress() as Float {
        if (isFinished()) {
            return 1.0f;
        }
        if (inSauna()) {
            return 0.0f;
        }
        return (withinRoundMs() - _saunaMs).toFloat() / _coolMs;
    }

    //! How full the rounds ring is: the whole session.
    public function sessionProgress() as Float {
        return _elapsedMs.toFloat() / _totalMs;
    }

    private function withinRoundMs() as Number {
        return _elapsedMs % _roundMs;
    }

    private function inSauna() as Boolean {
        return withinRoundMs() < _saunaMs;
    }

    //! How many phases have ended by elapsedMs.
    private function phasesEnded(elapsedMs as Number) as Number {
        var completedRounds = elapsedMs / _roundMs;
        if (_coolMs == 0) {
            return completedRounds;
        }
        var ended = completedRounds * 2;
        if (elapsedMs % _roundMs >= _saunaMs) {
            ended += 1;
        }
        return ended;
    }
}
