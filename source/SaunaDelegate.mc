// ABOUTME: The timer screen's buttons: START starts, pauses and resumes; BACK while paused opens Save or Discard.
// ABOUTME: MENU before starting opens setup; BACK leaves the app only before starting or once finished.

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

    public function onBack() as Boolean {
        var state = _controller.session().state();
        if (state == SaunaSession.STATE_PAUSED) {
            var menu = new PauseMenu();
            WatchUi.pushView(menu, new PauseMenuDelegate(_controller), WatchUi.SLIDE_UP);
            return true;
        }
        return state == SaunaSession.STATE_RUNNING;
    }

    public function onMenu() as Boolean {
        if (_controller.session().state() == SaunaSession.STATE_READY) {
            var menu = new SetupMenu();
            WatchUi.pushView(menu, new SetupMenuDelegate(_controller, menu), WatchUi.SLIDE_UP);
        }
        return true;
    }
}
