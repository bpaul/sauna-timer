// ABOUTME: Unit tests for fitting text inside a circle: the room across it at a height, and the font that fits.
// ABOUTME: Fonts are measured on the watch the tests run on, so they hold for every supported screen.

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Test;

(:test)
function theCentreLineIsAsWideAsTheCircle(logger as Logger) as Boolean {
    Test.assertEqual(TextFit.halfWidthAt(100, 0), 100.0f);
    return true;
}

(:test)
function linesAwayFromTheCentreAreNarrower(logger as Logger) as Boolean {
    Test.assertEqual(TextFit.halfWidthAt(100, 60), 80.0f);
    Test.assertEqual(TextFit.halfWidthAt(100, -60), 80.0f);
    return true;
}

(:test)
function thereIsNoRoomOnOrOutsideTheCircle(logger as Logger) as Boolean {
    Test.assertEqual(TextFit.halfWidthAt(100, 100), 0.0f);
    Test.assertEqual(TextFit.halfWidthAt(100, -120), 0.0f);
    return true;
}

(:test)
function theLargestFontThatFitsIsChosen(logger as Logger) as Boolean {
    var dc = TestScreen.dc();
    var fonts = [Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_XTINY];
    var texts = ["COOL DOWN"];
    Test.assertEqual(TextFit.font(dc, texts, fonts, 1000.0f), Graphics.FONT_SMALL);
    var tinyHalfWidth = dc.getTextWidthInPixels("COOL DOWN", Graphics.FONT_TINY) / 2.0f;
    Test.assertEqual(TextFit.font(dc, texts, fonts, tinyHalfWidth), Graphics.FONT_TINY);
    return true;
}

(:test)
function everyTextMustFitInTheChosenFont(logger as Logger) as Boolean {
    var dc = TestScreen.dc();
    var fonts = [Graphics.FONT_SMALL, Graphics.FONT_TINY];
    var tinyHalfWidth = dc.getTextWidthInPixels("COOL DOWN", Graphics.FONT_TINY) / 2.0f;
    Test.assertEqual(TextFit.font(dc, ["SAUNA", "COOL DOWN"], fonts, tinyHalfWidth), Graphics.FONT_TINY);
    return true;
}

(:test)
function theSmallestFontIsUsedWhenNoneFits(logger as Logger) as Boolean {
    var fonts = [Graphics.FONT_SMALL, Graphics.FONT_TINY];
    Test.assertEqual(TextFit.font(TestScreen.dc(), ["COOL DOWN"], fonts, 0.0f), Graphics.FONT_TINY);
    return true;
}
