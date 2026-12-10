# sauna-timer

A calm sauna timer for the Garmin epix (Gen 2), written in Monkey C for [Connect IQ](https://developer.garmin.com/connect-iq/). It times rounds of sauna and cool-down, shows your progress as three rings, chimes softly when each phase ends, and records the session as an activity that syncs to Garmin Connect.

<p align="center"><img src="docs/screenshot.png" alt="The timer screen during a cool-down: three rings around a countdown, with the phase, round and temperature" width="360"></p>

- **Three rings, outside to inside.** Green fills over the whole session, orange over each sauna period, and blue over each cool-down. The blue ring is left out when cool-down is set to 0.
- **Calm alerts.** Low, slow chimes with a single light vibration: two rising notes at the start, three falling notes when a phase ends, four rising notes when the session is over.
- **Readings.** The bottom line shows heart rate, Garmin's stress score or the watch's temperature, in °C or °F to match the watch.
- **Recorded.** Each session saves as a "Sauna" activity, with one lap per sauna and cool-down period.

## Using it

The app opens on setup: **Start** at the top, then **Sauna** (1–60 minutes), **Cool-down** (0–60, 0 for none) and **Rounds** (1–10). The values are remembered between sessions. The defaults are 15 minutes, 5 minutes and 3 rounds.

| Button | While running | While paused |
| --- | --- | --- |
| START | Pause | Resume |
| DOWN | Next reading: heart rate, stress, temperature | Skip to the next phase |
| BACK | Nothing, so a stray press can't end the session | Resume, Save or Discard |

The session saves itself when the last phase ends. BACK then leaves the app.

## Requirements

- The [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/) 9.3 or later, installed with the SDK Manager, with the epix (Gen 2) device files
- Java 11 or later
- A developer key for signing builds

To make a developer key:

```sh
openssl genrsa -out developer_key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out developer_key.der -nocrypt
```

Keep it out of the repo and back it up: every later build of the app must be signed with the same key.

## Building

```sh
SDK="$(cat ~/Library/Application\ Support/Garmin/ConnectIQ/current-sdk.cfg)bin"

# A release build for the watch
"$SDK/monkeyc" -d epix2 -f monkey.jungle -y path/to/developer_key.der -r -o bin/SaunaTimer.prg

# Run it in the simulator
"$SDK/connectiq" &
"$SDK/monkeydo" bin/SaunaTimer.prg epix2
```

To build for another watch, add its product id to `manifest.xml` and pass it with `-d`.

## Tests

The timing, session controls, ring geometry, chimes and readings have unit tests. They run in the simulator:

```sh
"$SDK/monkeyc" -d epix2 -f monkey.jungle -y path/to/developer_key.der --unit-test -o bin/test.prg
"$SDK/monkeydo" bin/test.prg epix2 -t
```

`monkeydo` holds back its output when it isn't writing to a terminal. To capture it in a file, run it under `script -q /dev/null`.

## Installing on the watch

The epix (Gen 2) connects over USB as a media (MTP) device, so it doesn't show up in Finder. On a Mac, use [OpenMTP](https://openmtp.ganeshrvel.com/):

1. Quit Garmin Express, which otherwise holds on to the watch.
2. Connect the watch and copy `SaunaTimer.prg` into its `GARMIN/APPS` folder.
3. Disconnect it. On the watch, press START, scroll to **Add** and choose **Sauna Timer**.

## Things to know

- **Settings from the phone.** The Garmin Connect app shows settings only for apps installed from the Connect IQ Store. A copied-on app uses the setup menu on the watch.
- **Stress.** Garmin measures stress from heart rate variability while you're at rest, so during a session the watch may not have a value. The app then shows "--".
- **Temperature and heat.** The temperature is the watch's own, warmed by your wrist, not the air's. Garmin rates its watches to run only up to about 60 °C, and most saunas are hotter, so check your watch's manual before you take it in.

## Licence

[MIT](LICENSE)
