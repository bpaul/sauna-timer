// ABOUTME: Unit tests for SaunaClock, run in the simulator with `monkeydo <prg> <device> -t`.
// ABOUTME: They cover phases, rounds, remaining time, no cool-down, skipping a phase, finishing and ring progress.

import Toybox.Lang;
import Toybox.Test;

(:test)
function startsInTheFirstSaunaWithTheWholePhaseLeft(logger as Logger) as Boolean {
    var clock = new SaunaClock(15 * 60, 5 * 60, 3);
    Test.assertEqual(clock.phase(), SaunaClock.PHASE_SAUNA);
    Test.assertEqual(clock.round(), 1);
    Test.assertEqual(clock.remainingSeconds(), 900);
    Test.assertEqual(clock.isFinished(), false);
    return true;
}

(:test)
function remainingSecondsRoundUpPartSeconds(logger as Logger) as Boolean {
    var clock = new SaunaClock(15 * 60, 5 * 60, 3);
    Test.assertEqual(clock.advance(1500), 0);
    Test.assertEqual(clock.remainingSeconds(), 899);
    clock.advance(500);
    Test.assertEqual(clock.remainingSeconds(), 898);
    return true;
}

(:test)
function saunaEndsInCoolDownOfTheSameRound(logger as Logger) as Boolean {
    var clock = new SaunaClock(15 * 60, 5 * 60, 3);
    clock.advance(899 * 1000);
    Test.assertEqual(clock.advance(1000), 1);
    Test.assertEqual(clock.phase(), SaunaClock.PHASE_COOL);
    Test.assertEqual(clock.round(), 1);
    Test.assertEqual(clock.remainingSeconds(), 300);
    return true;
}

(:test)
function coolDownEndsInTheNextRoundsSauna(logger as Logger) as Boolean {
    var clock = new SaunaClock(15 * 60, 5 * 60, 3);
    clock.advance(1199 * 1000);
    Test.assertEqual(clock.advance(1000), 1);
    Test.assertEqual(clock.phase(), SaunaClock.PHASE_SAUNA);
    Test.assertEqual(clock.round(), 2);
    Test.assertEqual(clock.remainingSeconds(), 900);
    return true;
}

(:test)
function noCoolDownGoesStraightToTheNextSauna(logger as Logger) as Boolean {
    var clock = new SaunaClock(10 * 60, 0, 2);
    Test.assertEqual(clock.advance(600 * 1000), 1);
    Test.assertEqual(clock.phase(), SaunaClock.PHASE_SAUNA);
    Test.assertEqual(clock.round(), 2);
    Test.assertEqual(clock.remainingSeconds(), 600);
    return true;
}

(:test)
function finishesAfterTheLastRoundsCoolDown(logger as Logger) as Boolean {
    var clock = new SaunaClock(15 * 60, 5 * 60, 3);
    clock.advance(3599 * 1000);
    Test.assertEqual(clock.phase(), SaunaClock.PHASE_COOL);
    Test.assertEqual(clock.round(), 3);
    Test.assertEqual(clock.advance(1000), 1);
    Test.assertEqual(clock.isFinished(), true);
    Test.assertEqual(clock.phase(), SaunaClock.PHASE_DONE);
    Test.assertEqual(clock.round(), 3);
    Test.assertEqual(clock.remainingSeconds(), 0);
    return true;
}

(:test)
function oneRoundWithoutCoolDownIsAPlainCountdown(logger as Logger) as Boolean {
    var clock = new SaunaClock(5 * 60, 0, 1);
    Test.assertEqual(clock.advance(300 * 1000), 1);
    Test.assertEqual(clock.isFinished(), true);
    return true;
}

(:test)
function oneLongStepCountsEveryPhaseItCrosses(logger as Logger) as Boolean {
    var clock = new SaunaClock(15 * 60, 5 * 60, 3);
    Test.assertEqual(clock.advance(1300 * 1000), 2);
    Test.assertEqual(clock.phase(), SaunaClock.PHASE_SAUNA);
    Test.assertEqual(clock.round(), 2);
    Test.assertEqual(clock.remainingSeconds(), 800);
    return true;
}

(:test)
function advancingAfterFinishingChangesNothing(logger as Logger) as Boolean {
    var clock = new SaunaClock(60, 0, 1);
    clock.advance(60 * 1000);
    Test.assertEqual(clock.advance(5000), 0);
    Test.assertEqual(clock.isFinished(), true);
    Test.assertEqual(clock.remainingSeconds(), 0);
    return true;
}

(:test)
function saunaRingFillsDuringTheSaunaAndStaysFullThroughCoolDown(logger as Logger) as Boolean {
    var clock = new SaunaClock(16 * 60, 4 * 60, 2);
    Test.assertEqual(clock.saunaProgress(), 0.0f);
    clock.advance(4 * 60 * 1000);
    Test.assertEqual(clock.saunaProgress(), 0.25f);
    clock.advance(12 * 60 * 1000);
    Test.assertEqual(clock.saunaProgress(), 1.0f);
    clock.advance(2 * 60 * 1000);
    Test.assertEqual(clock.saunaProgress(), 1.0f);
    return true;
}

(:test)
function coolRingIsEmptyDuringTheSaunaThenFillsDuringCoolDown(logger as Logger) as Boolean {
    var clock = new SaunaClock(16 * 60, 4 * 60, 2);
    clock.advance(10 * 60 * 1000);
    Test.assertEqual(clock.coolProgress(), 0.0f);
    clock.advance(8 * 60 * 1000);
    Test.assertEqual(clock.coolProgress(), 0.5f);
    return true;
}

(:test)
function bothPhaseRingsEmptyWhenTheNextRoundStarts(logger as Logger) as Boolean {
    var clock = new SaunaClock(16 * 60, 4 * 60, 2);
    clock.advance(20 * 60 * 1000);
    Test.assertEqual(clock.round(), 2);
    Test.assertEqual(clock.saunaProgress(), 0.0f);
    Test.assertEqual(clock.coolProgress(), 0.0f);
    return true;
}

(:test)
function roundsRingGrowsWithTheWholeSession(logger as Logger) as Boolean {
    var clock = new SaunaClock(16 * 60, 4 * 60, 2);
    Test.assertEqual(clock.sessionProgress(), 0.0f);
    clock.advance(10 * 60 * 1000);
    Test.assertEqual(clock.sessionProgress(), 0.25f);
    clock.advance(10 * 60 * 1000);
    Test.assertEqual(clock.sessionProgress(), 0.5f);
    return true;
}

(:test)
function everyRingIsFullWhenFinished(logger as Logger) as Boolean {
    var clock = new SaunaClock(16 * 60, 4 * 60, 2);
    clock.advance(40 * 60 * 1000);
    Test.assertEqual(clock.isFinished(), true);
    Test.assertEqual(clock.saunaProgress(), 1.0f);
    Test.assertEqual(clock.coolProgress(), 1.0f);
    Test.assertEqual(clock.sessionProgress(), 1.0f);
    return true;
}

(:test)
function coolDownCanBeSkipped(logger as Logger) as Boolean {
    Test.assertEqual(new SaunaClock(10 * 60, 0, 2).hasCoolDown(), false);
    Test.assertEqual(new SaunaClock(10 * 60, 5 * 60, 2).hasCoolDown(), true);
    return true;
}

(:test)
function skippingTheSaunaStartsTheCoolDown(logger as Logger) as Boolean {
    var clock = new SaunaClock(15 * 60, 5 * 60, 3);
    clock.advance(100 * 1000);
    Test.assertEqual(clock.skipPhase(), 1);
    Test.assertEqual(clock.phase(), SaunaClock.PHASE_COOL);
    Test.assertEqual(clock.round(), 1);
    Test.assertEqual(clock.remainingSeconds(), 300);
    return true;
}

(:test)
function skippingTheCoolDownStartsTheNextRound(logger as Logger) as Boolean {
    var clock = new SaunaClock(15 * 60, 5 * 60, 3);
    clock.advance(1000 * 1000);
    Test.assertEqual(clock.skipPhase(), 1);
    Test.assertEqual(clock.phase(), SaunaClock.PHASE_SAUNA);
    Test.assertEqual(clock.round(), 2);
    Test.assertEqual(clock.remainingSeconds(), 900);
    return true;
}

(:test)
function skippingTheLastPhaseFinishes(logger as Logger) as Boolean {
    var clock = new SaunaClock(60, 0, 1);
    Test.assertEqual(clock.skipPhase(), 1);
    Test.assertEqual(clock.isFinished(), true);
    Test.assertEqual(clock.skipPhase(), 0);
    return true;
}
