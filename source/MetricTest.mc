// ABOUTME: Unit tests for Metric: DOWN cycles heart rate, stress and temperature, and how each reading shows.
// ABOUTME: Missing readings show "--"; temperature follows the watch's Celsius or Fahrenheit setting.

import Toybox.Lang;
import Toybox.Test;

(:test)
function metricsCycleBackToHeartRate(logger as Logger) as Boolean {
    Test.assertEqual(Metric.next(Metric.METRIC_HEART_RATE), Metric.METRIC_STRESS);
    Test.assertEqual(Metric.next(Metric.METRIC_STRESS), Metric.METRIC_TEMPERATURE);
    Test.assertEqual(Metric.next(Metric.METRIC_TEMPERATURE), Metric.METRIC_HEART_RATE);
    return true;
}

(:test)
function missingReadingsShowDashes(logger as Logger) as Boolean {
    Test.assertEqual(Metric.valueText(Metric.METRIC_HEART_RATE, null, false), "--");
    Test.assertEqual(Metric.valueText(Metric.METRIC_STRESS, null, false), "--");
    Test.assertEqual(Metric.valueText(Metric.METRIC_TEMPERATURE, null, true), "--");
    return true;
}

(:test)
function heartRateAndStressShowWholeNumbers(logger as Logger) as Boolean {
    Test.assertEqual(Metric.valueText(Metric.METRIC_HEART_RATE, 92, false), "92");
    Test.assertEqual(Metric.valueText(Metric.METRIC_STRESS, 35, false), "35");
    return true;
}

(:test)
function temperatureRoundsToWholeDegrees(logger as Logger) as Boolean {
    Test.assertEqual(Metric.valueText(Metric.METRIC_TEMPERATURE, 37.6f, false), "38");
    return true;
}

(:test)
function temperatureConvertsToFahrenheit(logger as Logger) as Boolean {
    Test.assertEqual(Metric.valueText(Metric.METRIC_TEMPERATURE, 37.6f, true), "100");
    Test.assertEqual(Metric.valueText(Metric.METRIC_TEMPERATURE, 0.0f, true), "32");
    return true;
}
