// ABOUTME: The reading on the timer screen's bottom line, which DOWN cycles: heart rate, stress, temperature.
// ABOUTME: It turns a raw reading into display text, converting Celsius to Fahrenheit when the watch uses it.

import Toybox.Lang;
import Toybox.Math;

module Metric {

    enum Kind {
        METRIC_HEART_RATE,
        METRIC_STRESS,
        METRIC_TEMPERATURE
    }

    //! The reading shown after this one; temperature wraps back to heart rate.
    function next(kind as Kind) as Kind {
        if (kind == METRIC_HEART_RATE) {
            return METRIC_STRESS;
        }
        if (kind == METRIC_STRESS) {
            return METRIC_TEMPERATURE;
        }
        return METRIC_HEART_RATE;
    }

    //! A reading as whole-number text, or "--" when there is none.
    //! @param value Beats per minute, a stress score, or degrees Celsius
    //! @param fahrenheit Whether to show temperatures in Fahrenheit
    function valueText(kind as Kind, value as Numeric?, fahrenheit as Boolean) as String {
        if (value == null) {
            return "--";
        }
        if (kind == METRIC_TEMPERATURE) {
            var degrees = fahrenheit ? value.toFloat() * 9 / 5 + 32 : value.toFloat();
            return Math.round(degrees).toNumber().toString();
        }
        return value.toNumber().toString();
    }
}
