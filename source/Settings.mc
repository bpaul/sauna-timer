// ABOUTME: Reads and writes the stored sauna, cool-down and rounds settings.
// ABOUTME: The watch's setup menu and Garmin Connect's app settings share the same stored values.

import Toybox.Application;
import Toybox.Lang;

module Settings {

    const SAUNA_MINUTES = "saunaMinutes";
    const COOL_MINUTES = "coolMinutes";
    const ROUNDS = "rounds";

    function get(key as String) as Number {
        return Properties.getValue(key) as Number;
    }

    //! The lowest value a setting may take, matching the limits in properties.xml.
    function minimum(key as String) as Number {
        return key.equals(COOL_MINUTES) ? 0 : 1;
    }

    //! The highest value a setting may take, matching the limits in properties.xml.
    function maximum(key as String) as Number {
        return key.equals(ROUNDS) ? 10 : 60;
    }

    function set(key as String, value as Number) as Void {
        Properties.setValue(key, value);
    }

    //! A clock for a session with the stored settings.
    function clock() as SaunaClock {
        return new SaunaClock(get(SAUNA_MINUTES) * 60, get(COOL_MINUTES) * 60, get(ROUNDS));
    }
}
