// ABOUTME: The menu shown on BACK while paused: resume, save the session, or discard it.
// ABOUTME: Discarding asks for confirmation first, since it cannot be undone.

import Toybox.Lang;
import Toybox.WatchUi;

class PauseMenu extends WatchUi.Menu2 {

    public function initialize() {
        Menu2.initialize({:title=>Rez.Strings.PausedTitle});
        addItem(new WatchUi.MenuItem(Rez.Strings.Resume, null, :resume, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.Save, null, :save, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.Discard, null, :discard, null));
    }
}

class PauseMenuDelegate extends WatchUi.Menu2InputDelegate {

    private var _controller as SaunaController;

    public function initialize(controller as SaunaController) {
        Menu2InputDelegate.initialize();
        _controller = controller;
    }

    public function onSelect(item as MenuItem) as Void {
        var id = item.getId();
        if (id == :resume) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            _controller.toggle();
        } else if (id == :save) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
            _controller.saveEarly();
        } else if (id == :discard) {
            var question = WatchUi.loadResource(Rez.Strings.DiscardQuestion) as String;
            WatchUi.pushView(new WatchUi.Confirmation(question), new DiscardConfirmationDelegate(_controller),
                WatchUi.SLIDE_IMMEDIATE);
        }
    }

    public function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}

class DiscardConfirmationDelegate extends WatchUi.ConfirmationDelegate {

    private var _controller as SaunaController;

    public function initialize(controller as SaunaController) {
        ConfirmationDelegate.initialize();
        _controller = controller;
    }

    public function onResponse(response as Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            _controller.discard();
        }
        return true;
    }
}
