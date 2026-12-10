// ABOUTME: Helpers for tests that measure the screen of the watch they run on: a drawing context its size,
// ABOUTME: whether texts fit inside the timer's rings, and loading strings. Test builds only.

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

(:test)
module TestScreen {

    function dc() as Dc {
        var settings = System.getDeviceSettings();
        var bitmap = Graphics.createBufferedBitmap({:width => settings.screenWidth, :height => settings.screenHeight});
        return bitmap.get().getDc();
    }

    //! Whether every text, in font, fits inside the layout's innermost ring on a line at height y.
    function fitsInside(dc as Dc, layout as ScreenLayout, texts as Array<String>, font as FontType, y as Number) as Boolean {
        var halfWidth = TextFit.halfWidthAt(layout.innerRadius, y - layout.centerY);
        for (var i = 0; i < texts.size(); i++) {
            if (dc.getTextWidthInPixels(texts[i], font) > halfWidth * 2) {
                return false;
            }
        }
        return true;
    }

    function text(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }
}
