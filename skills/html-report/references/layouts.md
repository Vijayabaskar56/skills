# Layout choices

SKILL.md step 4 describes the default page: one table with status markers. Follow this file when
the request or the rows need something else.

## Markers: status or severity

| The rows answer | Use | Build with |
| --- | --- | --- |
| Is it done, or does it exist? | status: ✅ `Yes`, ⚠️ `Partly`, ❌ `No`, label hidden | nothing extra |
| How much does it matter? | severity: 🔴 `High`, 🟡 `Medium`, ⚪ `Low`, word shown | `--markers severity` |

A page uses one set. A severity cell shows its word:

```html
<td class="vbg-custom-status"><span aria-hidden="true">🔴</span> High</td>
```

Say in one line above the table what severity measures ("how much this could affect a buyer").
Order the rows High first. Severity is a judgment: when the cause of a problem is unconfirmed, say
so on the page, and put that sentence in `keep.txt`.

With severity markers the page no longer shows what is live or done. State that once in a sentence
that is true for every row, or give it a column.

## One table or two

Use two tables only when the reader must act on one group and only read the other, for example
"What the team fixed" and "What needs a decision". Give each a heading, and say in the lede which
one needs a reply. Three groups or more go back to one table with the Kind column.

```html
<section class="vbg-section">
  <h2 class="vbg-heading-20" id="decisions-title">What needs a decision</h2>
  <div class="vbg-table-wrap"><table class="vbg-custom-disclosure" id="decisions" aria-labelledby="decisions-title">
```

Each table starts with the toggle column, then has its own columns, and each detail row's
`colspan` matches its own table. In `source.md`, write one Markdown table per page table, in page
order.

## Parts to leave out

The legend, the stat strip and the closing section are optional. Keep one only when it tells the
reader something the rows and the lede do not. Leave the legend out when the marker's word is
visible and clear.
