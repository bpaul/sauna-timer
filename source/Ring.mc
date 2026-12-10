// ABOUTME: Draws progress rings like the Apple Watch's: a dim track and a bright arc with round ends.
// ABOUTME: Rings start at 12 o'clock and fill clockwise; angles follow Connect IQ, counterclockwise from 3 o'clock.

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

module Ring {

    //! The angle, in degrees, where an arc filled to progress (0 to 1) ends.
    function endDegrees(progress as Float) as Float {
        return 90.0f - progress * 360.0f;
    }

    //! The screen point at an angle on a circle; screen y grows downward.
    function pointAt(centerX as Number, centerY as Number, radius as Number, degrees as Float) as [Number, Number] {
        var radians = Math.toRadians(degrees);
        return [
            Math.round(centerX + radius * Math.cos(radians)).toNumber(),
            Math.round(centerY - radius * Math.sin(radians)).toNumber()
        ];
    }

    //! Draw one ring: the full track, then the progress arc over it with a dot at each end.
    function draw(dc as Dc, centerX as Number, centerY as Number, radius as Number, width as Number,
            color as ColorType, trackColor as ColorType, progress as Float) as Void {
        dc.setPenWidth(width);
        dc.setColor(trackColor, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(centerX, centerY, radius);
        if (progress <= 0.0f) {
            return;
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        if (progress >= 1.0f) {
            dc.drawCircle(centerX, centerY, radius);
            return;
        }
        var end = endDegrees(progress);
        if (end < 90.0f - 1.0f) {
            dc.drawArc(centerX, centerY, radius, Graphics.ARC_CLOCKWISE, 90, end);
        }
        var capRadius = width / 2;
        var start = pointAt(centerX, centerY, radius, 90.0f);
        dc.fillCircle(start[0], start[1], capRadius);
        var tip = pointAt(centerX, centerY, radius, end);
        dc.fillCircle(tip[0], tip[1], capRadius);
    }
}
