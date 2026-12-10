// ABOUTME: The sauna timer app's entry point, named in manifest.xml.
// ABOUTME: It opens on the setup menu and passes on settings changed in Garmin Connect.

import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class SaunaTimerApp extends Application.AppBase {

    private var _controller as SaunaController?;

    public function initialize() {
        AppBase.initialize();
    }

    public function getInitialView() as [Views] or [Views, InputDelegates] {
        var controller = new SaunaController();
        _controller = controller;
        var menu = new SetupMenu();
        return [menu, new SetupMenuDelegate(controller, menu)];
    }

    public function onSettingsChanged() as Void {
        var controller = _controller;
        if (controller != null) {
            controller.reloadSettings();
        }
    }

    public function onStop(state as Dictionary?) as Void {
        var controller = _controller;
        if (controller != null) {
            controller.shutdown();
        }
    }
}
