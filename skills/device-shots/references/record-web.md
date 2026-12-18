# Record a web take

For a site, a web app or a browser extension. Proven 2026-12-18 on a Chrome extension popup:
3000 x 1970 frames, 37 fps average, marks for opened, clicked and saved.

## The project's capture script

The script is the project's, because it knows the product: which URL, which build, what to click,
and what stands in for the backend. If the config has no `webCapture`, write one in the repo. It
imports this skill's recorder:

    PYTHONPATH=<skill>/scripts uv run --with playwright python <webCapture>

`scripts/web_take.py` documents the calls in its header: `Take(page, width, height)` starts
recording, `take.cursor()` draws a pointer, `take.mark(name)` stamps an event, `take.stop(folder)`
writes the frames and `take.json` and prints the frame rate.

## Rules that decide whether the take is usable

- Size the browser so viewport x `device_scale_factor` equals the screen's pixel size at the
  aspect `prove-screens.py` printed. Pass the same number as `--force-device-scale-factor`.
- Move the mouse with `steps`, or the pointer teleports.
- Stamp a mark at every event a beat will name, at the moment it happens: read UI text changes
  from the page, not from a guessed delay.
- Wait for fonts and the product's own element before starting the take.
- Check the build is the one the film should show: compare its build time with the branch's last
  UI commit before recording.

## Stand-in backend

Record real UI against stand-in data so nothing reaches a real account. For an extension, load a
copy of the built content script with a small service worker that answers the UI's messages; reuse
the reply shapes from the product's own test harness when it has one, since a reply of the wrong
shape makes the UI render its error state. For a web app, route network calls to fixtures with
`page.route`.

## Known gaps

- Frames arrive only when the page changes, at about 30 to 40 a second. Rendering the shot at a
  higher rate smooths the camera, not the UI.
- The take is the page only: no browser window, toolbar or tabs. A shot that needs browser chrome
  must composite it or record a real window. Calibrate: neither is proven yet.
- A headed capture of a real browser window is not proven yet.
