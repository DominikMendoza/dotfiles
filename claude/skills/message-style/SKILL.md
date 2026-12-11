---
name: message-style
description: Write, in my own voice, the texts I paste at work, in Spanish or English - a Slack message that announces or updates a PR, a Slack progress summary (daily or weekly), a Jira QA comment, a reply to a support analyst on an HPC card, or a pull request description. Use when asked to draft, rewrite, shorten or translate one of these, to turn notes into a Slack message or a Jira comment, or when another skill needs the wording rules for one of them.
---

# Message style

One place for how my work messages are written. Other skills decide *what* to
say. This one decides *how* it reads.

Nothing is posted anywhere. I paste every text myself.

## 1. Pick the format and the language

| Format | Rules | Examples | Default language |
| ------ | ----- | -------- | ---------------- |
| Slack message about a PR | `formats/slack-pr-update.md` | `examples/slack-pr-update.<lang>.md` | Spanish |
| Slack progress summary | `formats/slack-progress-summary.md` | `examples/slack-progress-summary.<lang>.md` | Spanish |
| Jira QA comment | `formats/jira-qa-comment.md` | `examples/jira-qa-comment.<lang>.md` | English |
| Reply on an HPC card | `formats/jira-hpc-reply.md` | `examples/jira-hpc-reply.en.md` | English, always |
| PR description | `formats/pr-description.md` | `examples/pr-description.<lang>.md` | English |

`<lang>` is `es` or `en`. The language I ask for wins over the default. HPC
replies are in English even when I ask in Spanish.

Read the rules file and the examples file of that format and that language, and
no other. Mixing two formats is how a Slack message ends up reading like a QA
comment. When I ask for two formats, write them one at a time.

The examples show tone, length and structure. Never copy their facts.

## 2. Rules for every format

**Content**

- Lead with what changed or what was found. No warm-up and no recap of the
  request.
- Say only what I can confirm. Never claim a video, a test run or a deploy that
  the session does not show. Ask me when it matters.
- Be specific. Name the thing instead of pointing at it with "esto" or "this",
  even when the word carries a link.
- Do not name a person unless I ask for it. Write "luego de acuerdos se
  decidió", not who agreed. A greeting to the person I answer is fine.
- Leave out process noise: which branch it was cut from, a commit I will push
  later, the state of the pipeline. Add it only when the reader must act on it.
- Match the length to the size of the change. A big PR may take a list. A small
  fix takes two sentences.

**Formatting**

I paste these texts as they are, so the markup must be right for where it goes.

- Inline code for anything a reader could search or type: classes, methods,
  enums, statuses, feature flags, config keys, endpoints, field names.
- A fenced code block for anything of more than one line, or meant to be copied
  whole: logs, SQL, a request, a script, an error returned by a provider.
- Bold for the keywords the reader must not miss: the expected result, the
  condition, the one warning. A few per text. When everything is bold, nothing
  is.
- Slack uses its own markup: `*bold*`, `_italic_`, `` `code` `` and `•` for
  bullets. Jira and Bitbucket take Markdown: `**bold**`, `` `code` ``, `-` or
  `1.` lists. Never use Jira wiki markup such as `{{code}}` or `h3.`.
- No em or en dashes, no arrows such as `->`, no Unicode emojis.

**Language**

- Spanish: the neutral, conversational Spanish I use with the team, written
  with correct spelling and accents. Technical terms the team says in English
  stay in English: PR, flag, deploy, refund, merge, fix.
- English: simple words and short sentences.
- Code names, statuses and the texts of the UI are never translated.

## 3. Show

- Put each text in its own fenced block, with nothing else inside the fence.
  Use a four-backtick fence when the text holds a code block.
- Talk to me in the language I wrote in. Only the text follows its own
  language.
- When I ask for changes, redraft only the text I named.
- For a Slack text, write it to the scratchpad, check it for dashes and Unicode
  emojis, copy it with `wl-copy < <file>`, read it back with `wl-paste`, and
  tell me it is there. Never leave a process running to hold the clipboard.
