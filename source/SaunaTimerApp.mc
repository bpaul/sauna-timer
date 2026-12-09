// ABOUTME: The sauna timer app's entry point, named in manifest.xml.
// ABOUTME: It creates the first screen and its input handler.

import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class SaunaTimerApp extends Application.AppBase {

    public function initialize() {
        AppBase.initialize();
    }

    public function getInitialView() as [Views] or [Views, InputDelegates] {
        return [new WatchUi.View()];
    }
}
