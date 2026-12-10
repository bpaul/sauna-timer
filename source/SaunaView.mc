// ABOUTME: The timer screen: whole-session, sauna and cool-down rings, outside to inside, around the countdown.
// ABOUTME: The middle shows the phase or state, time left, round, and heart rate, stress or temperature.

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class SaunaView extends WatchUi.View {

    private const SAUNA_COLOR = 0xFF5A1F;
    private const SAUNA_TRACK = 0x3A1608;
    private const COOL_COLOR = 0x4FC3F7;
    private const COOL_TRACK = 0x0F2B38;
    private const ROUNDS_COLOR = 0x5BE36B;
    private const ROUNDS_TRACK = 0x133318;
    private const HEART_COLOR = 0xFF3B4E;
    private const STRESS_COLOR = 0xB39DDB;
    private const TEMPERATURE_COLOR = 0xFFB74D;

    private var _controller as SaunaController;
    private var _layout as ScreenLayout?;

    public function initialize(controller as SaunaController) {
        View.initialize();
        _controller = controller;
    }

    public function onLayout(dc as Dc) as Void {
        _layout = new ScreenLayout(dc);
    }

    public function onUpdate(dc as Dc) as Void {
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var layout = _layout as ScreenLayout;
        var session = _controller.session();
        var clock = session.clock();
        var centerX = layout.centerX;
        drawRings(dc, layout, clock);

        var label = stateLabel(session);
        dc.setColor(labelColor(session), Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, layout.labelY, layout.labelFont, label,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        if (session.state() == SaunaSession.STATE_FINISHED) {
            dc.drawText(centerX, layout.centerY, layout.savedFont, text(Rez.Strings.Saved),
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        } else {
            dc.drawText(centerX, layout.centerY, layout.countFont, TimeText.minutesSeconds(clock.remainingSeconds()),
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }

        dc.setColor(ROUNDS_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, layout.roundY, layout.roundFont,
            text(Rez.Strings.Round) + " " + clock.round() + "/" + clock.rounds(),
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        drawMetric(dc, layout);
    }

    //! The bottom line: the reading DOWN selects, in its own colour.
    private function drawMetric(dc as Dc, layout as ScreenLayout) as Void {
        var metric = _controller.metric();
        var fahrenheit = System.getDeviceSettings().temperatureUnits == System.UNIT_STATUTE;
        var color = HEART_COLOR;
        var unit = text(Rez.Strings.Bpm);
        if (metric == Metric.METRIC_STRESS) {
            color = STRESS_COLOR;
            unit = text(Rez.Strings.Stress);
        } else if (metric == Metric.METRIC_TEMPERATURE) {
            color = TEMPERATURE_COLOR;
            unit = fahrenheit ? text(Rez.Strings.Fahrenheit) : text(Rez.Strings.Celsius);
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(layout.centerX, layout.metricY, layout.metricFont,
            Metric.valueText(metric, _controller.metricValue(), fahrenheit) + " " + unit,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    //! Rounds (the whole session) outermost, then sauna, then cool-down innermost, left out when there is none.
    private function drawRings(dc as Dc, layout as ScreenLayout, clock as SaunaClock) as Void {
        var centerX = layout.centerX;
        var centerY = layout.centerY;
        var width = layout.ringWidth;
        var radius = layout.outerRadius;
        Ring.draw(dc, centerX, centerY, radius, width, ROUNDS_COLOR, ROUNDS_TRACK, clock.sessionProgress());
        radius -= width + layout.ringGap;
        Ring.draw(dc, centerX, centerY, radius, width, SAUNA_COLOR, SAUNA_TRACK, clock.saunaProgress());
        if (clock.hasCoolDown()) {
            radius -= width + layout.ringGap;
            Ring.draw(dc, centerX, centerY, radius, width, COOL_COLOR, COOL_TRACK, clock.coolProgress());
        }
    }

    private function stateLabel(session as SaunaSession) as String {
        var state = session.state();
        if (state == SaunaSession.STATE_READY) {
            return text(Rez.Strings.Ready);
        }
        if (state == SaunaSession.STATE_PAUSED) {
            return text(Rez.Strings.Paused);
        }
        if (state == SaunaSession.STATE_FINISHED) {
            return text(Rez.Strings.Done);
        }
        return session.clock().phase() == SaunaClock.PHASE_SAUNA ? text(Rez.Strings.Sauna) : text(Rez.Strings.CoolDown);
    }

    private function labelColor(session as SaunaSession) as ColorType {
        if (session.state() != SaunaSession.STATE_RUNNING) {
            return Graphics.COLOR_LT_GRAY;
        }
        return session.clock().phase() == SaunaClock.PHASE_SAUNA ? SAUNA_COLOR : COOL_COLOR;
    }

    private function text(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }
}
