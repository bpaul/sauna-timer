// ABOUTME: Unit tests for TimeText, which shows seconds left as minutes and seconds.
// ABOUTME: Phases can last up to 60 minutes, so minutes are never rolled into hours.

import Toybox.Lang;
import Toybox.Test;

(:test)
function wholeMinutesShowZeroSeconds(logger as Logger) as Boolean {
    Test.assertEqual(TimeText.minutesSeconds(900), "15:00");
    return true;
}

(:test)
function secondsArePaddedToTwoDigits(logger as Logger) as Boolean {
    Test.assertEqual(TimeText.minutesSeconds(65), "1:05");
    Test.assertEqual(TimeText.minutesSeconds(59), "0:59");
    return true;
}

(:test)
function anHourShowsAsSixtyMinutes(logger as Logger) as Boolean {
    Test.assertEqual(TimeText.minutesSeconds(3600), "60:00");
    return true;
}
