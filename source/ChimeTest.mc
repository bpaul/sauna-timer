// ABOUTME: Unit tests for the chimes: rising at the start, falling when a phase ends, rising when the session ends.
// ABOUTME: Every note stays low and unhurried so the alerts are calm in a quiet sauna.

import Toybox.Lang;
import Toybox.Test;

(:test)
function startChimeRises(logger as Logger) as Boolean {
    var notes = Chime.startNotes();
    Test.assert(notes.size() >= 2);
    for (var i = 1; i < notes.size(); i++) {
        Test.assert(notes[i][0] > notes[i - 1][0]);
    }
    return true;
}

(:test)
function phaseEndChimeFalls(logger as Logger) as Boolean {
    var notes = Chime.phaseEndNotes();
    Test.assert(notes.size() >= 2);
    for (var i = 1; i < notes.size(); i++) {
        Test.assert(notes[i][0] < notes[i - 1][0]);
    }
    return true;
}

(:test)
function sessionEndChimeRises(logger as Logger) as Boolean {
    var notes = Chime.sessionEndNotes();
    Test.assert(notes.size() >= 2);
    for (var i = 1; i < notes.size(); i++) {
        Test.assert(notes[i][0] > notes[i - 1][0]);
    }
    return true;
}

(:test)
function chimeNotesAreLowAndUnhurried(logger as Logger) as Boolean {
    var chimes = [Chime.startNotes(), Chime.phaseEndNotes(), Chime.sessionEndNotes()];
    for (var c = 0; c < chimes.size(); c++) {
        var notes = chimes[c];
        for (var i = 0; i < notes.size(); i++) {
            Test.assert(notes[i][0] <= 450);
            Test.assert(notes[i][1] >= 200);
        }
    }
    return true;
}
