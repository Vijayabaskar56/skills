# Driving Blood

## MCP

Start with `goto`, then `elements` (interactive controls with refs) or `tree`. Act with `click`,
`fill`, `select`, `check`, `press`, `scroll`, `wait`. Read with `screenshot` (viewport PNG),
`markdown`, `extract`, `evaluate`. Refs stay valid until the next navigation.

The MCP `screenshot` has no viewport or full-page option; it uses the server's `--window-size`.
For a phone-width or full-page shot, use the CLI.

## CLI

```sh
blood-browser screenshot <url> --viewport 390x844 -o shot.png      # --full-page, --selector CSS
blood-browser markdown <url>                                        # readable text
blood-browser extract <url> --spec '{"title":"h1","links":{"selector":"nav a","attr":"href","all":true}}'
blood-browser pdf <url> -o page.pdf
blood-browser screenshot <url1> <url2> -j 4 -o 'out/{n}.png'        # {n} is 1-based; out/ must exist
```

URLs without a scheme get `https://`, except localhost, which gets `http://`.

## CDP with Playwright

```sh
blood-browser serve --cdp --port 9333 &      # 9222 is the default; agent-display uses 9222
```

```js
// run with node, not bun
import { chromium } from "playwright-core"
const browser = await chromium.connectOverCDP("http://127.0.0.1:9333")
const context = browser.contexts()[0] ?? (await browser.newContext())
const page = await context.newPage()
await page.setViewportSize({ width: 390, height: 844 })
await page.goto("http://localhost:3000/")
await page.getByRole("button", { name: "Save" }).click()
await page.screenshot({ path: "after.png" })
await browser.close()
```

Role locators, `fill`, `selectOption` and `ariaSnapshot()` work. Each page runs in its own process
that exits when closed, so an idle server holds about 10 MiB.

## Known gaps (0.1.1, checked 2026-12-26)

- Thin light borders and soft shadows can be missing (seen on ui.shadcn.com cards).
- Form placeholder text can render slightly larger than in Chromium.
- Heavy Next.js pages load about 2x slower than in Chromium; memory stays about 7x lower.
- `window.name` is `undefined` instead of `""`.
- No audio, video or stealth; WebDriver and DevTools coverage is partial.
