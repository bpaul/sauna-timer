// ABOUTME: Fits lines of text inside a circle, such as the innermost ring, whatever size the watch's fonts are.
// ABOUTME: Gives the room across the circle at a height, and the largest font in which every given text fits.

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

module TextFit {

    //! Half the width of a circle of this radius, at dy above or below its centre.
    function halfWidthAt(radius as Number, dy as Number) as Float {
        var squared = radius * radius - dy * dy;
        return squared > 0 ? Math.sqrt(squared).toFloat() : 0.0f;
    }

    //! The first of fonts, largest first, in which every text is at most twice halfWidth wide; the last if none is.
    function font(dc as Dc, texts as Array<String>, fonts as Array<FontType>, halfWidth as Float) as FontType {
        for (var i = 0; i < fonts.size() - 1; i++) {
            if (allFit(dc, texts, fonts[i], halfWidth)) {
                return fonts[i];
            }
        }
        return fonts[fonts.size() - 1];
    }

    function allFit(dc as Dc, texts as Array<String>, font as FontType, halfWidth as Float) as Boolean {
        for (var i = 0; i < texts.size(); i++) {
            if (dc.getTextWidthInPixels(texts[i], font) > halfWidth * 2) {
                return false;
            }
        }
        return true;
    }
}
