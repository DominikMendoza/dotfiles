# Jira QA comment

The comment QA reads to know which flows to test.

- **Opening.** One or two sentences of context: what behaviour changes, or that
  it is a regression pass with no expected change. Name the feature flag here,
  and when it must be on before the test starts.
- **Setup, optional.** One line when the test needs a special account, store or
  data: "Setup: an account with...".
- **Flows.** A numbered list, **5 items at most**. Merge cases that are
  variants of each other. Each item is the setup or action, then the expected
  result, in one to three sentences.
- **Point of view.** What QA does in the app and what they must see. Name the
  screen, the button and the text shown. No class or method names, unless the
  name is what QA sets or reads.
- **Formatting.** Backticks for statuses, enums, flags, settings and field
  names. Bold for the expected result when it is the point of the item, such as
  **no duplicate**. A fenced block for SQL or a command QA must run, and for
  reference logs.
- **After the list, optional.** A known break or limitation, opened with a bold
  phrase, such as "**Expected break when turning the flag off:**".
- **Other shapes.** When the card is not a flow, keep the same voice: a
  numbered list of expected behaviours, or a short explanation of the cause
  followed by what the fix restores.
- Markdown only. The Jira editor turns it into rich text on paste.
