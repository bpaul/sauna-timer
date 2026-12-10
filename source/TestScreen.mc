// ABOUTME: A drawing context the size of the watch the tests run on, for tests that measure text.
// ABOUTME: Test builds only.

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;

(:test)
module TestScreen {

    function dc() as Dc {
        var settings = System.getDeviceSettings();
        var bitmap = Graphics.createBufferedBitmap({:width => settings.screenWidth, :height => settings.screenHeight});
        return bitmap.get().getDc();
    }
}
