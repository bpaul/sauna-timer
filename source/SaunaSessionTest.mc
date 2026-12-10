// ABOUTME: Unit tests for SaunaSession: START starts, pauses and resumes, and time only counts while running.
// ABOUTME: They also cover skipping a phase while paused, and finishing by the clock running out or by saving early.

import Toybox.Lang;
import Toybox.Test;

(:test)
function sessionWaitsForStart(logger as Logger) as Boolean {
    var session = new SaunaSession(new SaunaClock(60, 0, 1));
    Test.assertEqual(session.state(), SaunaSession.STATE_READY);
    Test.assertEqual(session.tick(5000), 0);
    Test.assertEqual(session.clock().remainingSeconds(), 60);
    return true;
}

(:test)
function startRunsTheClock(logger as Logger) as Boolean {
    var session = new SaunaSession(new SaunaClock(60, 0, 1));
    session.toggle();
    Test.assertEqual(session.state(), SaunaSession.STATE_RUNNING);
    session.tick(5000);
    Test.assertEqual(session.clock().remainingSeconds(), 55);
    return true;
}

(:test)
function startAgainPausesAndTimeStops(logger as Logger) as Boolean {
    var session = new SaunaSession(new SaunaClock(60, 0, 1));
    session.toggle();
    session.toggle();
    Test.assertEqual(session.state(), SaunaSession.STATE_PAUSED);
    session.tick(5000);
    Test.assertEqual(session.clock().remainingSeconds(), 60);
    return true;
}

(:test)
function startWhilePausedResumes(logger as Logger) as Boolean {
    var session = new SaunaSession(new SaunaClock(60, 0, 1));
    session.toggle();
    session.toggle();
    session.toggle();
    Test.assertEqual(session.state(), SaunaSession.STATE_RUNNING);
    return true;
}

(:test)
function tickReportsPhasesThatEnded(logger as Logger) as Boolean {
    var session = new SaunaSession(new SaunaClock(60, 30, 2));
    session.toggle();
    Test.assertEqual(session.tick(60 * 1000), 1);
    Test.assertEqual(session.state(), SaunaSession.STATE_RUNNING);
    return true;
}

(:test)
function sessionFinishesWhenTheClockRunsOut(logger as Logger) as Boolean {
    var session = new SaunaSession(new SaunaClock(60, 0, 1));
    session.toggle();
    Test.assertEqual(session.tick(60 * 1000), 1);
    Test.assertEqual(session.state(), SaunaSession.STATE_FINISHED);
    return true;
}

(:test)
function finishEndsTheSessionEarly(logger as Logger) as Boolean {
    var session = new SaunaSession(new SaunaClock(60, 0, 1));
    session.toggle();
    session.toggle();
    session.finish();
    Test.assertEqual(session.state(), SaunaSession.STATE_FINISHED);
    return true;
}

(:test)
function startDoesNothingOnceFinished(logger as Logger) as Boolean {
    var session = new SaunaSession(new SaunaClock(60, 0, 1));
    session.toggle();
    session.tick(60 * 1000);
    session.toggle();
    Test.assertEqual(session.state(), SaunaSession.STATE_FINISHED);
    return true;
}

(:test)
function skipWhilePausedMovesToTheNextPhaseAndStaysPaused(logger as Logger) as Boolean {
    var session = new SaunaSession(new SaunaClock(60, 30, 2));
    session.toggle();
    session.toggle();
    Test.assertEqual(session.skip(), 1);
    Test.assertEqual(session.state(), SaunaSession.STATE_PAUSED);
    Test.assertEqual(session.clock().phase(), SaunaClock.PHASE_COOL);
    return true;
}

(:test)
function skipOnlyWorksWhilePaused(logger as Logger) as Boolean {
    var session = new SaunaSession(new SaunaClock(60, 30, 2));
    Test.assertEqual(session.skip(), 0);
    session.toggle();
    Test.assertEqual(session.skip(), 0);
    Test.assertEqual(session.clock().phase(), SaunaClock.PHASE_SAUNA);
    return true;
}

(:test)
function skippingTheLastPhaseFinishesTheSession(logger as Logger) as Boolean {
    var session = new SaunaSession(new SaunaClock(60, 0, 1));
    session.toggle();
    session.toggle();
    Test.assertEqual(session.skip(), 1);
    Test.assertEqual(session.state(), SaunaSession.STATE_FINISHED);
    return true;
}
