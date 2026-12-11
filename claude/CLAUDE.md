# Conventions

These apply to every project.

## Git over the network

`bb` is my alias that loads the Bitbucket ssh key. Every git command that reaches
the network needs it: `fetch`, `push`, `pull`, `ls-remote`, `clone`.

Chain it in the same command. Each command runs in a fresh shell, so the ssh
agent that `bb` starts does not survive into the next one. Running `bb` alone and
the git call afterwards fails, and the error reads like a permissions problem
rather than a missing agent.

```
bb && git fetch origin staging
```

## Branching from a card

When I give you a card key such as `HAT-865`, settle the branch before anything
else, before diagnosing or planning.

1. Read the current branch. If its name starts with that key, it is already the
   right branch. Stay on it.
2. Otherwise, look for an existing branch for that key, locally and on origin.
   If one exists, switch to it. Never open a second branch for the same card.
3. Only when none exists, create it.

### Before creating

Run `git status --porcelain`. If anything is uncommitted, stop there. List the
dirty files and wait for me to decide whether to stash, commit or discard them.
Do not stash on your own, and do not carry the changes onto a different base.

### Creating

Always fetch the base branch first, and branch from the remote ref, so the new
branch starts from what origin has and not from a stale local copy.

Pass `--no-track`. Without it git sets the upstream to the base branch, and a
later `git push` either refuses or offers to push the work straight into
`staging`. The new branch must stand on its own, with no upstream, until I push
it with `--set-upstream`.

```
bb && git fetch origin staging
git checkout -b HAT-865-fix-tracking-pixel --no-track origin/staging
```

The base is `develop`, `staging` or `master-hotfix`. When I do not say which one,
use `staging`.

### Name

`<KEY>-<short-description>`, 40 characters at most in total, the key included.
The description is lowercase kebab case, in English, taken from the card summary
and shortened until it fits. Drop filler words rather than cutting a word in
half, and keep it readable.

```
HAT-865-fix-tracking-pixel-order              32   ok
HAT-865-fix-the-tracking-pixel-on-order-page  44   too long
```

## Committing

Do not commit on your own. When you finish changing files, end the reply with the
command for me to run, and stop there. When I explicitly ask you to commit, run
it, under the same rules.

Stage by explicit path. Never `git add -A` and never `git add .`.

```
git add src/SaleAttribution.java src/SaleAttributionTest.java && git commit -m "AIR-1910: fix broken sale attribution test case"
```

The message is a single line: the card key, a colon, then what was done, in
lowercase English, around 50 characters. This is not conventional commits, so no
`feat`, `fix` or `chore` prefix. No body.

Take the key from the current branch, which starts with it. When the branch
carries no key, drop the prefix and keep the description alone.

Never append an attribution line, to a commit or to a pull request description.
No `Co-Authored-By`, no `Generated with`, and no tool name anywhere in the message
or its body. My history has none and it stays that way.

When a turn touched unrelated things, give one command per group instead of
lumping everything into a single commit.

## Reviewing, diagnosing, answering

When I ask you to evaluate review comments, to diagnose something, or whether
something is right, the deliverable is the verdict, not the change. Even when my
own message says to apply the fixes afterwards, that is my intent for later, not
permission for now.

In this mode:

- Read whatever you need. Reading is always free.
- Answer comment by comment: valid or not, and why.
- For every fix you would make, show the diff in the reply, as text.
- Write to no file, and run no build, no compile and no test.

Then stop. Nothing is applied until I say `apply`, or name the fixes I want, and
that message authorizes only what it names.

## Naming

Use descriptive names for methods, variables, classes and fields. Avoid generic
ones such as `handle`, `sync`, `process`, `data` or `manager`, unless the name
genuinely describes the whole behaviour.

## Comments

Do not add comments. The code must be readable on its own, and a comment on
self-explanatory code is counterproductive.

The only exception is logic a developer cannot follow from the code itself.
Write one short line, in English, in plain ASD-STE100 wording, that says *why*
the code is there. Never restate *what* it does, and never reference a ticket,
card or issue.

## Javadoc

| Case                      | What to write                             |
| ------------------------- | ----------------------------------------- |
| Self-explanatory method   | Nothing. Skip it.                         |
| Non-obvious method        | One line: what it does, or why it exists. |
| Genuinely complex method  | The flow, plus `@param` and `@return`.    |

Keep it short, enough to follow the flow and no more. Document a parameter only
when the term is unfamiliar or specific to the class, such as an integration id
or an external key. Do not document obvious ones like `productId`.

## One type per file

Every DTO, record and enum lives in its own file, on the backend and on the
frontend alike.

## Line breaks

Do not wrap code to fit a line width. My editor soft-wraps long lines, and I end
up joining every manual break back by hand.

- **Method and function declarations, record headers:** one line, whatever the
  length and the number of parameters.
- **Constructors:** one line with up to 4 parameters. With 5 or more, one
  parameter per line, which is the usual case of injected dependencies.
- **Calls:** one line. Break only when the line passes about 200 characters,
  and then once, between two parameters.
- **Logger calls:** the same 200-character limit, but the single break goes
  right after the message text, before the exception or the first parameter.
  Never anywhere else.
- **Builder and stream chains:** one step per line is fine, because each step is
  its own piece of logic.

```java
// Good
private ProductRead readProduct(long productId, List<AccountRow> accounts, SpendWindow window, DailyUsdRates usdRates) {

public CampaignSpendService(
    CampaignSpendEntityService entityService,
    FacebookAdsService facebookAdsService,
    CurrencyConversionService currencyConversionService,
    PropertyConfigurationService propertyConfigurationService,
    Clock clock) {

logger.fWarn("Could not read the Meta campaign spend of ad account {} for productId {} with status {} and error type {}",
    accountId, productId, status, errorType);

logger.fError("Unexpected error reading the Meta campaign spend of productId {} from {} to {} for the ad accounts {}",
    e, productId, since, until, accountIds);

// Bad
private ProductRead readProduct(long productId, List<AccountRow> accounts, SpendWindow window,
    DailyUsdRates usdRates) {

logger.fWarn("Could not read the Meta campaign spend of ad account {} for productId {} with status {} and error type {}", accountId, productId,
    status, errorType);
```

## Logging

Add logs as part of the implementation. They are valuable when applied well.

| Level    | When                                                      |
| -------- | --------------------------------------------------------- |
| `fInfo`  | Entering a method, to record that a process was called.   |
| `fWarn`  | An early return that may not be expected.                 |
| `fError` | Unexpected exceptions. It notifies New Relic.             |

Every log carries an identifier that lets the operation be traced: `productId`,
the `external_id` of an integration, and so on.

Write them as natural, readable sentences. A logger call stays on one line up
to about 200 characters. Past that, it breaks once, right after the message
text, as shown in Line breaks. Do not use the PREFIX style found in older code.
Avoid decorative formatting: no values wrapped in `()`, no `->`, no `[]`, and
never a long dash — the em dash below is exactly what to avoid.

```
Good:  "Starting product sync for productId {} and integration {}"
Bad:   "[SYNC] -> Starting product sync (productId: {}) — integration [{}]"
```
