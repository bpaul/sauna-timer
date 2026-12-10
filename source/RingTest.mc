// ABOUTME: Unit tests for the ring geometry: where a ring's arc ends and where points on it lie.
// ABOUTME: Rings start at 12 o'clock and fill clockwise, as on the Apple Watch.

import Toybox.Lang;
import Toybox.Test;

(:test)
function ringsStartAtTwelveOClock(logger as Logger) as Boolean {
    Test.assertEqual(Ring.endDegrees(0.0f), 90.0f);
    return true;
}

(:test)
function ringsFillClockwise(logger as Logger) as Boolean {
    Test.assertEqual(Ring.endDegrees(0.25f), 0.0f);
    Test.assertEqual(Ring.endDegrees(0.5f), -90.0f);
    Test.assertEqual(Ring.endDegrees(0.75f), -180.0f);
    return true;
}

(:test)
function pointsOnARingUseScreenCoordinates(logger as Logger) as Boolean {
    var top = Ring.pointAt(100, 100, 50, 90.0f);
    Test.assertEqual(top[0], 100);
    Test.assertEqual(top[1], 50);
    var right = Ring.pointAt(100, 100, 50, 0.0f);
    Test.assertEqual(right[0], 150);
    Test.assertEqual(right[1], 100);
    var bottom = Ring.pointAt(100, 100, 50, -90.0f);
    Test.assertEqual(bottom[0], 100);
    Test.assertEqual(bottom[1], 150);
    return true;
}
