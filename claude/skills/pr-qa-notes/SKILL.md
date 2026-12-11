---
name: pr-qa-notes
description: Gather the branch, the card and the session, then write a short pull request description and a Jira QA comment with the flows to test, ready to paste, and on request a short Slack message that shares the PR with the team. Use when asked for the PR description or PR comment, for the QA section of a card, for the flows or paths to test, for a Slack message to share or announce a PR, or to wrap up a card that is done.
---

# PR and QA notes

Turn the work on the current branch into two texts for me to paste:

1. a short pull request description,
2. a Jira comment with the flows QA must test.

Both are in English by default. When I ask for it, also write a third text: a short Slack
message that shares the PR with the team. Nothing is posted: not to
the pull request, not to Jira, not to Slack.

## 1. Gather

Read all of this before writing anything.

- **Branch and card key.** `git branch --show-current`. The key is the prefix,
  such as `HMA-8393`. When the branch carries no key, go on without it.
- **Card.** Read it through the Atlassian connector: summary, description and
  acceptance criteria. When the connector is not available, go on without it and
  say so in one line.
- **Base.** `develop`, `staging` or `master-hotfix`. When I did not say which,
  use `staging`.
- **Scope.** Against the base chosen above, after refreshing it. Read the diff
  itself, not only the stat.

  ```
  bb && git fetch origin staging
  git log --oneline origin/staging..HEAD
  git diff origin/staging...HEAD
  ```

  When `git status --porcelain` lists anything, read those changes too and say
  that they are not committed yet.
- **This session.** What was asked, what was decided and why, what was
  discarded, and what was left out of scope on purpose. A diff cannot tell this.

## 2. Write

The wording belongs to the `message-style` skill. Load it through the Skill
tool and follow its rules and examples for each text, one text at a time:

| Text | `message-style` format | Language |
| ---- | ---------------------- | -------- |
| PR description | PR description | English, unless I ask for Spanish |
| Jira QA comment | Jira QA comment | English, unless I ask for Spanish |
| Slack message, only when I ask for it | Slack message about a PR | Spanish, unless I ask for English |

What this skill adds is the content:

- **PR description.** Take it from the diff and the session: what changes in
  behaviour, what a reviewer would ask about, and anything the deploy needs.
- **Services to deploy, on `HMA-*` cards.** Close the PR description with one
  line, `Services to deploy: A, B, C`. Get the list from the `apps-to-deploy`
  skill, run against the branch the PR targets. When a shared module such as
  `hyros-backend-common` drives the list, name the services that run the
  changed code, and tell me in the chat which ones only bundle it.
- **Jira QA comment.** Take the flows from the acceptance criteria of the card
  and from what was tested in this session. Include the setup QA needs, such as
  a flag, an account state or a query to run.
- **Slack message.** Tell the team what changes, not how the code does it.
  Never claim a video exists; ask me when it matters.

## 3. Show

Show the two texts in this order: PR description, then Jira QA comment. Put
each one in its own fenced block, ready to copy, with nothing else inside the
fence. Talk to me in the language I wrote in.
When I asked for the Slack message, show it after them as a quote, and say it
is already in the clipboard.

Then end with one question: whether I want a short artifact that explains this
flow and what the change implies. Do not build it unless I say yes.

When I ask for changes, redraft only the text I named and show it again.

## 4. The artifact, only when I say yes

A short page for someone new to this flow, with two columns side by side so I
can compare them:

- **Plain language.** What the flow is for, what happens before and after the
  change, and why it matters to the user. No code names.
- **Technical.** The classes, conditions and checks involved, and what the
  change removed, added or moved.

Match the two columns topic by topic, so each plain point sits next to its
technical counterpart. Stack them on a phone. Keep it to about one screen of
reading. Build and publish it with the Artifact tool, following its rules.
