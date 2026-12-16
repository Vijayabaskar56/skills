---
name: slack-reply
description: Use when drafting a Slack message or reply for the user to send, such as answering a teammate or reporting what was checked or fixed. Writes it in the user's voice as plain sentences, runs it through unslop and a draft check, and hands it over unsent. Not for GitHub comments or PR text; use leaving-pr-comments or file-pr.
argument-hint: "<who it is for and what they asked>"
---

# Slack reply

Scripts live in `slack-reply/scripts/`. The user's own wording in the request overrides this file.

## 0. Check setup

Run `slack-reply/scripts/doctor.sh`. Fix each `missing` line with `slack-reply/references/setup.md`,
asking once before installing anything, and confirm the `session` line yourself.

**Done when** doctor exits 0 and unslop is in this session's skill list.

## 1. Gather what the person asked

List each point the person raised, in their order. If a point has no verified answer yet, find it
first or mark it as unconfirmed in the draft.

**Done when** every point has a verified answer or an "unconfirmed" mark.

## 2. Write the draft

Read `slack-reply/references/voice.md` and follow it for the opening, body and closing.

- Decide the audience first (external, teammate or post), as voice.md says. If the reader is
  from another company or team, open with "Hey @Name,". If they are a teammate, open the way the
  user already addresses them, never with "Hey".
- Give each point one plain sentence that names its subject inside the sentence, for example
  "Monik did pay for the old Pro plan on 14 Nov", in the person's order.
- Keep only what the reader needs to act on. Leave out IDs, file paths and how the check was done
  unless they asked.
- Use the team's names for products, plans and boards.
- If the message asks the reader to do something, end with the ask; otherwise end after the last
  point.

Save the draft to a temporary file, for example `$(mktemp -d)/draft.md`.

**Done when** the draft file exists and has one sentence per point from step 1.

## 3. Unslop and check the draft

Load the `unslop` skill and apply every rule. Slack drafts break rules 13 (dashes), 14 (colon
connectors), 15 and 16 (bold labels, inline-header lists) and 20 (chatbot phrases) most often.

Then run `slack-reply/scripts/check-draft.sh --to <external|teammate|post> <draft-file>` with
the audience from step 2. If it prints a `fail` line, rewrite that line and run it again.

**Done when** check-draft.sh prints `ok draft` and exits 0.

## 4. Hand it over

Show the final draft in a quote block for the user to copy, with any unconfirmed point named
below it.

**Done when** the user can see the full draft in the reply.

## Hard rules

- Leave sending to the user: show the draft and stop.
- Write in the user's voice, with no signature, agent marker or AI tool name.
- Rerun check-draft.sh after every edit the user asks for.

## Report

- The final draft in a quote block
- The last line check-draft.sh printed
- Each point still unconfirmed, with what would confirm it
