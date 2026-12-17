---
name: auto-demo
description: Use when asked to add a demo to a pull request — e.g. "demo this PR", "auto-demo", "add screenshots/video of the change to the PR". Captures the real running app (screenshots for static UI changes, short video/GIF for flows and motion, or a step-by-step text walkthrough), hosts the media so it renders in the PR body, and updates the PR's Demo section between auto-demo markers. Complements auto-qa (test evidence) and auto-pr-reviewer (code judgement).
---

# Auto Demo

> Inspired by the `ponytail-task-to-pr` workflow from
> [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail)
> (MIT): show the change working, don't just describe it. The process below
> is rewritten in our own words, with explicit rules for hosting media so it
> actually renders in a PR body.

A reviewer should be able to see what changed without checking out the
branch. This skill captures the change running for real, picks the lightest
medium that proves it, and puts it in the PR description — labelled honestly
for what it is.

## Inputs

- PR reference (URL, or number plus repo) or a branch with an open PR. The
  demo lives in the PR body, so a PR must exist; if there is none, ask
  whether to create one or just deliver the media files.
- Optional direction: specific screens/flows to show, viewport, before/after.

## Process

1. **Decide the medium from the change type.**
   - Static UI change (layout, copy, styling, new screen) → screenshots.
     Before/after pair when the change modifies something existing.
   - Flow, interaction, animation, or state transition → short video or GIF
     (aim under ~30 seconds; trim dead time at the start/end).
   - CLI/API change → terminal capture or a fenced code block with the real
     command and its real output. Do not screenshot text that could be text.
   - Text walkthrough → when the requester asks for a text demo, or when
     the change cannot be captured as media here. Write numbered steps of
     what a user does and what they see at each step, quoting the real UI
     text, messages, or output observed while running the app. Label it as
     a text walkthrough, never as a recording.
   - No user-visible change (refactor, internal plumbing) → say so in the
     Demo section and stop; a demo of nothing is noise. Point to `auto-qa`
     evidence instead.
2. **Run the real app.** Start the PR head's code in dev/demo mode with
   seeded or fixture data that makes the change legible (realistic names,
   non-empty states, the edge case the PR fixes). Record how it was run and
   the head SHA. If the real app genuinely cannot run here (missing service,
   hardware, credentials), a faithful fixture/mock render is acceptable
   **only** if labelled as such in the caption — never pass a simulation off
   as the real thing.
3. **Capture deliberately.**
   - Consistent viewport (state it, e.g. 1440×900 desktop, 390×844 mobile);
     capture both if the change is responsive-relevant.
   - Frame the changed area; crop out irrelevant chrome, but keep enough
     context that a reviewer knows where they are in the app.
   - For video/GIF: script the steps first, move at a readable pace, pause
     briefly on the result. No cursor wandering, no notifications popping in.
   - Annotate only when it adds information (arrow/box on the changed
     element in a busy screen). Keep an unannotated original if annotation
     could hide detail.
   - Write alt text for every image describing what it shows, for reviewers
     using screen readers or when images fail to load.
4. **Privacy and safety check before anything is uploaded.** Inspect every
   frame: no real user data, emails, tokens, internal URLs, or personal
   notifications. Seeded/demo data only. If something sensitive slipped in,
   re-capture — do not blur-and-ship secrets.
5. **Host the media so it renders in the PR body.** In order of preference:
   1. **GitHub user-attachments upload** (drag-and-drop in the web UI, or an
      upload tool if the environment provides one): renders inline, keeps
      binaries out of git history. Note the resulting
      `github.com/user-attachments/assets/…` URL.
   2. **Commit to the PR branch** under `docs/demo/<pr-number>-<slug>.png`
      (or `.webm`/`.gif`) and reference it as
      `https://github.com/<owner>/<repo>/blob/<commit-sha>/docs/demo/<file>?raw=true`,
      using the full SHA of the commit that added the file. Do not use the
      branch name: PR branches are usually deleted after merge, and a
      branch-based link then 404s. A SHA link keeps working after the
      branch is gone, because GitHub keeps PR commits reachable. This
      renders inline for logged-in viewers, including on private
      repos. It adds binary weight to history, so keep files small
      (compress screenshots; prefer WebM over GIF for anything long) and
      ask before committing anything large (rule of thumb: > a few MB) or
      when the repo has a no-binaries convention.
   - Do **not** rely on `raw.githubusercontent.com` URLs with tokens — they
     expire and the demo silently breaks. Do not hotlink third-party file
     hosts without the requester's approval.
   - GitHub renders `.mp4`/`.mov`/`.webm` attachments as inline players;
     GIFs and PNG/JPG render as images. If a committed video does not
     render as a player in the body, link it with a poster screenshot.
6. **Update the PR body's Demo section.** Fetch the current body fresh
   immediately before writing. Replace only the region between the markers,
   preserving everything else byte-for-byte (including `auto-qa`'s section):

   ```markdown
   <!-- auto-demo:start -->
   ...generated demo section...
   <!-- auto-demo:end -->
   ```

   If the markers are absent, append the section (with markers) at the end.
   If they appear more than once, stop and ask. Re-running replaces the
   previous demo (and, if media was committed to the branch, removes or
   supersedes the old files rather than accumulating them).
7. **Verify it renders.** Re-read the PR body after updating and confirm
   the media URLs resolve and the section is intact. A demo that 404s is
   worse than no demo — fix the hosting before reporting done.
8. **Report back**: what was captured, medium and why, hosting route used,
   head SHA shown, and the PR link. Mention any labelling caveats
   (fixture data, simulated render, before shot taken from base branch).

## Output format

The Demo section written into the PR body:

```markdown
<!-- auto-demo:start -->
## Demo

<One or two sentences: what changed and what to look at.>
Captured from `<short SHA>` running <how, e.g. "local dev server with
seeded demo data"> at <viewport>.

### After
![<alt text describing the new state>](<media URL>)
*<Caption: what this shows and what to notice.>*

### Before
![<alt text describing the old state>](<media URL>)
*<Caption, including where the before was captured from (base branch,
previous release, …).>*

<!-- For flows, replace/augment with video: -->
<video src="<media URL>" controls></video>
*<Caption: steps shown, in order.>*
<!-- auto-demo:end -->
```

For CLI/API changes, the section is a fenced block with the exact command
and its real, unedited output (trimmed only for length, with `…` marking
the trim), plus one sentence on what to notice.

For a text walkthrough, the section is:

```markdown
<!-- auto-demo:start -->
## Demo (text walkthrough)

Walked through on `<short SHA>` running <how>. No screenshots or video.

1. <What the user does.> → <What they see, quoting real UI text or output.>
2. <Next step.> → <Observed result.>

What to notice: <one sentence on the change this shows.>
<!-- auto-demo:end -->
```

## Guardrails

- Real app, real data shape, honest labels. Fixture/seeded data is fine and
  should be said; simulated renders must be labelled as simulated; never
  fabricate a screenshot of a state the code cannot produce.
- Privacy check every frame before upload. No production data, credentials,
  or personal information in media, captions, or alt text.
- Preserve the PR body outside the markers exactly; fetch fresh before
  writing so concurrent edits (human or `auto-qa`) are not clobbered.
- Respect binary-size hygiene: compress, prefer WebM to GIF, ask before
  committing large media to the branch, and clean up superseded demo files
  on re-runs. If the repo forbids committed binaries, use user-attachments
  or deliver files locally with an explanation.
- Alt text on every image; captions that tell the reviewer what to look at,
  not just what the screen is called.
- Do not merge, approve, or change code as part of demoing. If capturing
  reveals a bug, report it (and hand off to `auto-qa`/`auto-pr-reviewer`)
  rather than quietly fixing or hiding it.
- If tooling/auth blocks uploading or updating the PR body, deliver the
  media files and the exact Demo section text in your reply, and say
  plainly that the PR was not updated, and why.
