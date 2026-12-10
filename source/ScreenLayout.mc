// ABOUTME: Where the timer screen draws its rings and lines of text, and in which fonts, for one screen size.
// ABOUTME: Ring sizes scale with the screen; the text sits inside the innermost ring.

import Toybox.Graphics;
import Toybox.Lang;

class ScreenLayout {

    public var centerX as Number;
    public var centerY as Number;
    public var ringWidth as Number;
    public var ringGap as Number;
    //! The radius of the outermost ring's centre line.
    public var outerRadius as Number;
    //! The inside edge of the innermost ring, when all three rings are shown.
    public var innerRadius as Number;

    public var labelY as Number;
    public var roundY as Number;
    public var metricY as Number;

    public var labelFont as FontType = Graphics.FONT_SMALL;
    public var countFont as FontType = Graphics.FONT_NUMBER_MEDIUM;
    public var savedFont as FontType = Graphics.FONT_MEDIUM;
    public var roundFont as FontType = Graphics.FONT_TINY;
    public var metricFont as FontType = Graphics.FONT_TINY;

    public function initialize(dc as Dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();
        centerX = width / 2;
        centerY = height / 2;
        ringWidth = width * 26 / 416;
        ringGap = width * 6 / 416;
        outerRadius = centerX - ringGap - ringWidth / 2;
        innerRadius = outerRadius - 2 * (ringWidth + ringGap) - ringWidth / 2;

        labelY = centerY - height / 7;
        roundY = centerY + height / 8;
        metricY = centerY + height / 5;
    }
}
