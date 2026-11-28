# Slack message about a PR

The message I post in the team channel when a PR opens or gets an important
update.

- **Opening.** A short greeting and the PR in the same sentence: "Buenas, dejo
  PR para...", "Dejo otra PR para el HMA que...", "Hi team! The PR for ... is
  open." Write "PR" and the card key as plain words. I add the links myself.
  No dramatic openings such as "Ufff, acabé sobre la hora".
- **Body.** What the change does and why, in terms the team uses. When I found
  the cause of a bug, say it in one sentence: "Noté que...". Say what stays the
  same when the team could worry about it, such as "with the flag off nothing
  changes".
- **How technical.** The team is technical, but this is not the PR description.
  Name a feature flag, a class or a status when the reader needs it, in
  backticks. Leave out implementation detail such as which filter term was
  added.
- **Lists.** One short paragraph for a normal PR. A `•` list when the PR holds
  several changes, when a card is split in two PRs, or when there are open
  points to decide. One line per bullet.
- **Closing, optional.** Only facts I can confirm: a video is attached, setup
  already done, a strategy or flag that must be created after the merge, what
  is left for a follow-up card. A request for review is fine.
- **Length.** About 40 to 120 words. A large PR may reach 150 with a list.
- **Emojis.** At most one Slack custom emoji shortcode at the end, the way I
  close, such as `:pepe-ok:` or `:pepe-justright:`. It is optional.
