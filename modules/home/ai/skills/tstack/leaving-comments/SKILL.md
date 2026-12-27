---
name: leaving-comments
description: Use whenever leaving comments, opening PRs or issues
---

# Leaving Comments

Prefix every agent-authored comment left on the user's behalf with this GitHub
note callout:

```md
> [!NOTE]
> Silence engineer, <model> is talking

Actual comment starts here.
```

Use the human-readable name of the model that wrote the comment, as reported by
the harness, runtime info, or model catalog. Treat models reported by the
harness as public by default; do not omit or replace a known model name because
it is newer than your training cutoff or unfamiliar.

Use the harness name alone only when the harness does not expose a model name.
Do not guess or substitute another model's name.

Before posting, check the entire comment, including quoted text and
attachments, for secrets and private details.

Keep the attribution inside the note and the actual reply outside it. Do not
add a horizontal rule, Setext underline, heading, signature footer, or a second
attribution.

Apply this format to top-level PR comments, inline review comments, replies to
bots or reviewers, and written explanations used before resolving or dismissing
feedback. Do not add it to commit messages, or text the user explicitly asked
to post verbatim without attribution.

Write the comment itself in a direct style:

- Lead with the conclusion.
- Cite the relevant code, behavior, check, or reproduction.
- Keep it concise and avoid filler, canned thanks, or status narration.
- Distinguish verified facts from judgment.

After posting, verify that GitHub returned the comment or review URL. Resolve
a review thread only after its response was posted successfully.
