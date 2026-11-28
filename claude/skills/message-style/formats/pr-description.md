# Pull request description

Short enough to read without scrolling much.

- Two or three paragraphs. No headings. A list only when the branch holds
  several unrelated changes.
- **First paragraph.** What changes and why, in terms of behaviour: what
  happened before, and what happens now. Not which files moved. It may open
  with a verb, such as "Fixes", "Adds", "Makes", "Cleans up".
- When there is no behaviour change, say so plainly.
- **Then what a reviewer would ask about.** A removed check, where a rule is
  still enforced, an extra call, what happens when it fails, a test or an
  assertion that changed, a known limitation, what is left for a follow-up
  card.
- **Deploy notes.** A migration that must run first, a flag, new secrets, or a
  step to run once after the deploy. A request or script to run goes in a
  fenced block, with a sentence that says where to run it and what it changes.
- **Formatting.** Backticks for classes, methods, enums, fields, endpoints,
  flags and config keys. Bold for the points a reviewer must not miss, at most
  two or three, and each one a full phrase.
- No tool names, no attribution line, no filler such as "This PR".
- Bitbucket renders Markdown. Write `(` and `)` plain, with no backslash.
