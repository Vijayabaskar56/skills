# Record a device take

Drive and record through the session's device tool so the user can watch; follow the house device
rules in the agent instructions for which tool and which simulator. Install and launch the build
first, and put the app in the state the shot starts from before recording.

## iOS simulator

Proven 2026-12-18 on an iPhone 17 Pro simulator with agent-device, mounted on the iPhone model:

    <agent-device> open <bundle-id> --relaunch
    <agent-device> record start --scope device --hide-touches <absolute/takes/name/raw.mp4>
    ... drive the flow, pausing between actions ...
    <agent-device> record stop

The file is HEVC at the device's pixel size (1206 x 2622 there) with a variable frame rate.
`conform.py` accepts it directly; address beats in take seconds, or pass `--marks name=sec`.

- Measured: 91 frames over 5.5 s, so about 16 a second across the take. Read conform's "distinct
  per shot second" line; if motion looks stepped, record a second route and compare before
  choosing. Calibrate: no higher-rate iOS route is proven yet.
- The simulator's aspect can differ slightly from the model's screen (0.5% there). Conform into
  the model's aspect at the take's width, for example `--size 1206x2610`.
- `--hide-touches` keeps the tap overlay out of the take. Leave it off only if the shot wants taps.
- The status bar shows the simulator's clock and carrier. Calibrate: a clean status bar override
  is not proven yet.

## Android emulator or phone

Not proven yet. The same `record start` and `record stop` calls apply; Android encodes a frame
only when the screen changes and splits recordings past 180 s. Prove one take on the `pixel` or
`galaxy` model, then replace this paragraph with the measured numbers.

## iPad

Not proven yet. Record an iPad simulator the same way and mount it on the `ipad` model.

## Mac app

Not proven yet. Calibrate a route that records one window at its pixel size, then mount it on the
`macbook` or `display` model.

## Entry template

    ## <platform>
    Proven <date> on <device> with <tool>, mounted on <model>.
    Commands: ...
    Measured: <frames> over <seconds>, <size>, aspect drift <percent>.
    Gaps: ...
