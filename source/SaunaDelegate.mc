// ABOUTME: The timer screen's buttons: START pauses and resumes; BACK while paused opens Save or Discard.
// ABOUTME: DOWN cycles the bottom reading, or skips while paused; BACK leaves once finished; taps are ignored.

import Toybox.Lang;
import Toybox.WatchUi;

class SaunaDelegate extends WatchUi.BehaviorDelegate {

    private var _controller as SaunaController;

    public function initialize(controller as SaunaController) {
        BehaviorDelegate.initialize();
        _controller = controller;
    }

    public function onSelect() as Boolean {
        _controller.toggle();
        return true;
    }

    //! Swallow taps on touchscreen watches, which would otherwise count as START, so sweat can't pause the session.
    public function onTap(clickEvent as WatchUi.ClickEvent) as Boolean {
        return true;
    }

    public function onNextPage() as Boolean {
        if (_controller.session().state() == SaunaSession.STATE_PAUSED) {
            _controller.skip();
        } else {
            _controller.nextMetric();
        }
        return true;
    }

    public function onBack() as Boolean {
        var state = _controller.session().state();
        if (state == SaunaSession.STATE_PAUSED) {
            var menu = new PauseMenu();
            WatchUi.pushView(menu, new PauseMenuDelegate(_controller), WatchUi.SLIDE_UP);
            return true;
        }
        return state == SaunaSession.STATE_RUNNING;
    }
}
