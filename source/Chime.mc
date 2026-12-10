// ABOUTME: The calm alerts: a short rising chime at the start, a falling one when a phase ends, a rising one at the end.
// ABOUTME: Each plays low notes slowly with one long, light vibration, suited to a quiet sauna.

import Toybox.Attention;
import Toybox.Lang;

module Chime {

    //! Vibration strength in percent: light enough to be gentle, strong enough to notice.
    const VIBRATION_STRENGTH = 40;

    //! A3, E4: notes as [frequency in Hz, duration in ms].
    function startNotes() as Array<[Number, Number]> {
        return [[220, 250], [330, 450]];
    }

    //! E4, C4, A3: notes as [frequency in Hz, duration in ms].
    function phaseEndNotes() as Array<[Number, Number]> {
        return [[330, 350], [262, 350], [220, 700]];
    }

    //! A3, C4, E4, A4: notes as [frequency in Hz, duration in ms].
    function sessionEndNotes() as Array<[Number, Number]> {
        return [[220, 350], [262, 350], [330, 350], [440, 900]];
    }

    function playStart() as Void {
        play(startNotes(), 500);
    }

    function playPhaseEnd() as Void {
        play(phaseEndNotes(), 1000);
    }

    function playSessionEnd() as Void {
        play(sessionEndNotes(), 1500);
    }

    //! Play the notes, where the watch can, and vibrate once for vibrationMs.
    function play(notes as Array<[Number, Number]>, vibrationMs as Number) as Void {
        if (Attention has :ToneProfile) {
            var tones = [] as Array<Attention.ToneProfile>;
            for (var i = 0; i < notes.size(); i++) {
                tones.add(new Attention.ToneProfile(notes[i][0], notes[i][1]));
            }
            Attention.playTone({:toneProfile=>tones});
        }
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(VIBRATION_STRENGTH, vibrationMs)]);
        }
    }
}
