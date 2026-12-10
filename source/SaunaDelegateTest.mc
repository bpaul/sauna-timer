// ABOUTME: Unit tests for the timer screen's input: taps on a touchscreen are swallowed,
// ABOUTME: so a drip of sweat can't start, pause or resume the session.

import Toybox.Lang;
import Toybox.Test;
import Toybox.WatchUi;

(:test)
function tapsOnTheTimerScreenAreIgnored(logger as Logger) as Boolean {
    var controller = new SaunaController();
    var delegate = new SaunaDelegate(controller);
    Test.assert(delegate.onTap(null as WatchUi.ClickEvent));
    Test.assertEqual(controller.session().state(), SaunaSession.STATE_READY);
    return true;
}
