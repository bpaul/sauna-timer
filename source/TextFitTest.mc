// ABOUTME: Unit tests for fitting text inside a circle: the room across it at a height, and the font that fits.
// ABOUTME: Fonts are measured on the watch the tests run on; some watches share one font between sizes, so the cases use sizes that differ everywhere.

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
    var fonts = [Graphics.FONT_LARGE, Graphics.FONT_XTINY, Graphics.FONT_TINY];
    var texts = ["COOL DOWN"];
    Test.assertEqual(TextFit.font(dc, texts, fonts, 1000.0f), Graphics.FONT_LARGE);
    var xtinyHalfWidth = dc.getTextWidthInPixels("COOL DOWN", Graphics.FONT_XTINY) / 2.0f;
    Test.assertEqual(TextFit.font(dc, texts, fonts, xtinyHalfWidth), Graphics.FONT_XTINY);
    return true;
}

(:test)
function everyTextMustFitInTheChosenFont(logger as Logger) as Boolean {
    var dc = TestScreen.dc();
    var fonts = [Graphics.FONT_LARGE, Graphics.FONT_XTINY, Graphics.FONT_TINY];
    var saunaLarge = dc.getTextWidthInPixels("SAUNA", Graphics.FONT_LARGE);
    var coolDownXTiny = dc.getTextWidthInPixels("COOL DOWN", Graphics.FONT_XTINY);
    var halfWidth = (saunaLarge > coolDownXTiny ? saunaLarge : coolDownXTiny) / 2.0f;
    Test.assertEqual(TextFit.font(dc, ["SAUNA"], fonts, halfWidth), Graphics.FONT_LARGE);
    Test.assertEqual(TextFit.font(dc, ["SAUNA", "COOL DOWN"], fonts, halfWidth), Graphics.FONT_XTINY);
    return true;
}

(:test)
function theSmallestFontIsUsedWhenNoneFits(logger as Logger) as Boolean {
    var fonts = [Graphics.FONT_SMALL, Graphics.FONT_TINY];
    Test.assertEqual(TextFit.font(TestScreen.dc(), ["COOL DOWN"], fonts, 0.0f), Graphics.FONT_TINY);
    return true;
}
