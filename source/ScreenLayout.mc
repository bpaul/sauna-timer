// ABOUTME: Where the timer screen draws its rings and lines of text, and in which fonts, for one screen size.
// ABOUTME: Ring sizes scale with the screen; each line takes the largest font in which its widest text fits inside the rings.

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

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

    public var labelFont as FontType;
    public var countFont as FontType;
    public var savedFont as FontType;
    public var roundFont as FontType;
    public var metricFont as FontType;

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

        labelFont = fit(dc, labelY, [Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_XTINY], [
            text(Rez.Strings.Ready), text(Rez.Strings.Paused), text(Rez.Strings.Sauna),
            text(Rez.Strings.CoolDown), text(Rez.Strings.Done)]);
        countFont = fit(dc, centerY, [Graphics.FONT_NUMBER_MEDIUM, Graphics.FONT_NUMBER_MILD],
            [TimeText.minutesSeconds(60 * 60)]);
        savedFont = fit(dc, centerY, [Graphics.FONT_MEDIUM, Graphics.FONT_SMALL, Graphics.FONT_TINY],
            [text(Rez.Strings.Saved)]);
        var most = Settings.maximum(Settings.ROUNDS);
        roundFont = fit(dc, roundY, [Graphics.FONT_TINY, Graphics.FONT_XTINY],
            [text(Rez.Strings.Round) + " " + most + "/" + most]);
        metricFont = fit(dc, metricY, [Graphics.FONT_TINY, Graphics.FONT_XTINY], [
            Metric.valueText(Metric.METRIC_HEART_RATE, 220, false) + " " + text(Rez.Strings.Bpm),
            Metric.valueText(Metric.METRIC_STRESS, 100, false) + " " + text(Rez.Strings.Stress),
            Metric.valueText(Metric.METRIC_TEMPERATURE, 60, true) + " " + text(Rez.Strings.Fahrenheit),
            Metric.valueText(Metric.METRIC_TEMPERATURE, 100, false) + " " + text(Rez.Strings.Celsius)]);
    }

    //! The largest of fonts in which every text fits inside the innermost ring on a line at height y.
    private function fit(dc as Dc, y as Number, fonts as Array<FontType>, texts as Array<String>) as FontType {
        return TextFit.font(dc, texts, fonts, TextFit.halfWidthAt(innerRadius, y - centerY));
    }

    private function text(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }
}
