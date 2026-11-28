# Reply on an HPC card

HPC is the support project. The reporter is a support analyst who stands
between the customer and engineering. They know the product well and do not
read code. Write for someone who will pass the answer on to the customer:
precise, with no internals.

Always in English.

- **Greeting.** One line with the mention: "Hey @Name!". A short "happy
  Monday" is fine. No "I hope you are well".
- **Answer first.** Open with the conclusion: the cause was found, it is
  expected behaviour, it is fixed, it is a limit of the provider, or what I
  need from them.
- **Explain in product terms.** What the customer sees and what the system
  does, as rules, such as "The retry only reprocesses conversions in
  `FAILED`". No class names, no tables, no job names. Statuses and field names
  the analyst can see in the app go in backticks.
- **Evidence.** Exact dates and times with the time zone, counts and names of
  audiences or events. An error returned by a provider goes in a fenced block,
  with a link to the provider's documentation when it settles the point.
- **Third parties.** When the cause is on the side of a provider, say plainly
  that we cannot change it, and what the customer can do instead.
- **Shape.** Short paragraphs. A list when there are several findings or
  steps. Write direct sentences. Do not use bold labels followed by a colon,
  such as "**The Issue:** ...". In a long reply that answers several questions,
  each question can be a bold line of its own. A `---` rule separates the
  answer from a follow-up or a question.
- **Bold.** The one fact the analyst must take away.
- **Close with the next step.** What I did or will do, what the analyst or the
  customer must do, or a direct question. Suggest a new card when the request
  is an improvement and not a bug. Do not promise a date.
- **Length.** A simple answer is 40 to 80 words. A full investigation may take
  200 or more, with a list.
- Never paste a credential, a token or an app password.
