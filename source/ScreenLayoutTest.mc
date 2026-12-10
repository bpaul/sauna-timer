// ABOUTME: Unit tests for the timer screen's layout on the watch the tests run on.
// ABOUTME: Every text the screen can show, at its widest, must fit inside the innermost ring at its line's height.

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Test;

(:test)
function everyStateAndPhaseLabelFitsInsideTheRings(logger as Logger) as Boolean {
    var dc = TestScreen.dc();
    var layout = new ScreenLayout(dc);
    var labels = [
        TestScreen.text(Rez.Strings.Ready), TestScreen.text(Rez.Strings.Paused), TestScreen.text(Rez.Strings.Sauna),
        TestScreen.text(Rez.Strings.CoolDown), TestScreen.text(Rez.Strings.Done)];
    Test.assert(TestScreen.fitsInside(dc, layout, labels, layout.labelFont, layout.labelY));
    return true;
}

(:test)
function theLongestCountdownFitsInsideTheRings(logger as Logger) as Boolean {
    var dc = TestScreen.dc();
    var layout = new ScreenLayout(dc);
    Test.assert(TestScreen.fitsInside(dc, layout, [TimeText.minutesSeconds(60 * 60)], layout.countFont, layout.centerY));
    return true;
}

(:test)
function theSavedMessageFitsInsideTheRings(logger as Logger) as Boolean {
    var dc = TestScreen.dc();
    var layout = new ScreenLayout(dc);
    Test.assert(TestScreen.fitsInside(dc, layout, [TestScreen.text(Rez.Strings.Saved)], layout.savedFont, layout.centerY));
    return true;
}

(:test)
function theMostRoundsFitInsideTheRings(logger as Logger) as Boolean {
    var dc = TestScreen.dc();
    var layout = new ScreenLayout(dc);
    var most = Settings.maximum(Settings.ROUNDS);
    var text = TestScreen.text(Rez.Strings.Round) + " " + most + "/" + most;
    Test.assert(TestScreen.fitsInside(dc, layout, [text], layout.roundFont, layout.roundY));
    return true;
}

(:test)
function everyReadingFitsInsideTheRings(logger as Logger) as Boolean {
    var dc = TestScreen.dc();
    var layout = new ScreenLayout(dc);
    var readings = [
        Metric.valueText(Metric.METRIC_HEART_RATE, 220, false) + " " + TestScreen.text(Rez.Strings.Bpm),
        Metric.valueText(Metric.METRIC_STRESS, 100, false) + " " + TestScreen.text(Rez.Strings.Stress),
        Metric.valueText(Metric.METRIC_TEMPERATURE, 60, true) + " " + TestScreen.text(Rez.Strings.Fahrenheit),
        Metric.valueText(Metric.METRIC_TEMPERATURE, 100, false) + " " + TestScreen.text(Rez.Strings.Celsius)];
    Test.assert(TestScreen.fitsInside(dc, layout, readings, layout.metricFont, layout.metricY));
    return true;
}

(:test)
function linesRunTopToBottomInsideTheRings(logger as Logger) as Boolean {
    var layout = new ScreenLayout(TestScreen.dc());
    Test.assert(layout.centerY - layout.innerRadius < layout.labelY);
    Test.assert(layout.labelY < layout.centerY);
    Test.assert(layout.centerY < layout.roundY);
    Test.assert(layout.roundY < layout.metricY);
    Test.assert(layout.metricY < layout.centerY + layout.innerRadius);
    return true;
}
