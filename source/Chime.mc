// ABOUTME: The calm alerts: a soft falling chime when a phase ends, a rising one when the session ends.
// ABOUTME: Each plays low notes slowly with one long, light vibration, suited to a quiet sauna.

import Toybox.Attention;
import Toybox.Lang;

module Chime {

    //! Vibration strength in percent: light enough to be gentle, strong enough to notice.
    const VIBRATION_STRENGTH = 40;

    //! E5, C5, A4: notes as [frequency in Hz, duration in ms].
    function phaseEndNotes() as Array<[Number, Number]> {
        return [[659, 350], [523, 350], [440, 700]];
    }

    //! A4, C5, E5, A5: notes as [frequency in Hz, duration in ms].
    function sessionEndNotes() as Array<[Number, Number]> {
        return [[440, 350], [523, 350], [659, 350], [880, 900]];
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
