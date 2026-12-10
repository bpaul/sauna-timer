// ABOUTME: Turns seconds into the countdown text shown in the middle of the rings.
// ABOUTME: Minutes are never rolled into hours, since phases last at most 60 minutes.

import Toybox.Lang;

module TimeText {

    //! Seconds as minutes:seconds, such as 15:00 or 0:59.
    function minutesSeconds(seconds as Number) as String {
        return (seconds / 60).format("%d") + ":" + (seconds % 60).format("%02d");
    }
}
