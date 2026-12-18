#!/usr/bin/env python3
"""Usage: uv run --with playwright python web_take.py <url> <takeFolder> [WxH] [scale] [seconds]

Records a Playwright page as timestamped frames, for conform.py. Run directly, it records a plain
page scrolling for a few seconds (default 1200x788 at scale 2.5, 4 s). Set TAKE_CHROMIUM to a
Chromium binary to use one other than the build this Playwright version expects. For a real flow,

import it from the project's own capture script (run with PYTHONPATH=<skill>/scripts):

    from web_take import Take
    take = Take(page, width=3000, height=1970)   # starts recording; frames arrive only when the page changes
    take.cursor()                                # optional: draw a pointer, because a headless page has none
    page.mouse.move(x, y, steps=24); take.mark("clicked"); page.mouse.click(x, y)
    take.stop("takes/save-01")                   # writes 0000.jpg ... and take.json {times, marks}

Size the browser so viewport x device_scale_factor equals the target screen's pixel size.
Marks and frame times share the wall clock, so conform.py can address a mark as @clicked."""
import base64, json, time
from pathlib import Path

CURSOR = """() => {
  if (document.getElementById('__take_cursor')) return;
  const c = document.createElement('div');
  c.id = '__take_cursor';
  c.innerHTML = '<svg width="22" height="32" viewBox="0 0 22 32" xmlns="http://www.w3.org/2000/svg"><path d="M2 2v23l6-5.5 4 9.5 4-1.7-4-9.3h8z" fill="#000" stroke="#fff" stroke-width="1.6" stroke-linejoin="round"/></svg>';
  c.style.cssText = 'position:fixed;left:0;top:0;z-index:2147483647;pointer-events:none;will-change:transform;transform:translate(-100px,-100px)';
  document.documentElement.appendChild(c);
  addEventListener('mousemove', e => { c.style.transform = `translate(${e.clientX - 2}px,${e.clientY - 2}px)`; }, true);
}"""


class Take:
    def __init__(self, page, width, height, quality=96):
        self.page, self.frames, self.marks = page, [], {}
        self.cdp = page.context.new_cdp_session(page)
        self.cdp.on("Page.screencastFrame", self._frame)
        self.cdp.send("Page.startScreencast", {"format": "jpeg", "maxWidth": width, "maxHeight": height, "quality": quality, "everyNthFrame": 1})

    def _frame(self, f):
        self.frames.append((f["metadata"]["timestamp"], f["data"]))
        self.cdp.send("Page.screencastFrameAck", {"sessionId": f["sessionId"]})

    def cursor(self):
        self.page.evaluate(CURSOR)

    def mark(self, name, at=None):
        self.marks[name] = time.time() if at is None else at

    def stop(self, folder):
        self.page.wait_for_timeout(120)
        self.cdp.send("Page.stopScreencast")
        folder = Path(folder)
        if folder.exists() and any(folder.iterdir()):
            raise SystemExit(f"refused: {folder} is not empty; name a new take")
        folder.mkdir(parents=True, exist_ok=True)
        for i, (_, data) in enumerate(self.frames):
            (folder / f"{i:04}.jpg").write_bytes(base64.b64decode(data))
        times = [t for t, _ in self.frames]
        (folder / "take.json").write_text(json.dumps({"times": times, "marks": self.marks}))
        gaps = sorted(b - a for a, b in zip(times, times[1:]))
        span = times[-1] - times[0]
        print(f"take {folder}: {len(times)} frames over {span:.2f}s ({len(times) / span:.0f} fps average, median gap {gaps[len(gaps) // 2] * 1000:.0f} ms, longest {gaps[-1] * 1000:.0f} ms)")
        print("marks: " + ", ".join(f"{k}={v - times[0]:.2f}" for k, v in self.marks.items()))
        return folder


if __name__ == "__main__":
    import sys
    from playwright.sync_api import sync_playwright
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    w, h = map(int, (sys.argv[3] if len(sys.argv) > 3 else "1200x788").split("x"))
    scale = float(sys.argv[4]) if len(sys.argv) > 4 else 2.5
    seconds = float(sys.argv[5]) if len(sys.argv) > 5 else 4
    with sync_playwright() as pw:
        import os
        browser = pw.chromium.launch(executable_path=os.environ.get("TAKE_CHROMIUM"), args=[f"--force-device-scale-factor={scale}"])
        page = browser.new_page(viewport={"width": w, "height": h}, device_scale_factor=scale)
        page.goto(sys.argv[1], wait_until="networkidle")
        take = Take(page, round(w * scale), round(h * scale))
        take.mark("start")
        for _ in range(int(seconds * 30)):
            page.mouse.wheel(0, 12)
            page.wait_for_timeout(33)
        take.mark("end")
        take.stop(sys.argv[2])
        browser.close()
