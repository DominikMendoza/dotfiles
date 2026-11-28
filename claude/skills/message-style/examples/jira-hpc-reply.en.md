# Reply on an HPC card, in English

Texts I approved. They show tone, length and structure. Never copy their facts.

## Request for information

````
Happy Tuesday, @Name!

To verify, could you confirm that the email address (second field) is the same as the account used to generate the “App-specific Password”?

I would also like to know what error is being displayed on our interface.
````

## Provider error, with a request for information

````
Hey @Name, we are receiving these types of responses from Klaviyo.

```
400-98 Integrating company does not have API access
```

According to the [documentation](link), it appears to be an issue with the customer's account specifically.

---

Has anything changed in the last few weeks?

It would also be very helpful to check the status of the account on the platform.

This helps us a lot in our investigation.
````

## Expected behaviour

````
Hey @Name! This one is actually expected behavior rather than a bug.

AIR attributes a sale when AIR is either the `first` or the `last` tag in the lead's journey. In the example you shared (customer@example.com), the lead's first tag is `@ecom`, which comes from a click on an AIR agent. Because of that, the sale is attributed to AIR even though AIR isn't the last source. That's how AIR attribution (and therefore billing) is designed to work.

Regarding the flows being stopped, attribution doesn't take the current flow status into account (**this is a product decision**), so sales can still be attributed to AIR if the lead's journey includes an AIR tag.
````

## Root cause found, fix in progress

````
Hey @Name!

We found the cause. The Google Ads account reached an internal limit on how many conversion actions Hyros creates, so conversions that needed a new per-item action (like “Hyros Purchase - Ecom”) were not sent. Your general “Hyros Purchase” conversions are not affected. We are working on a fix and will add a clear reason in the sent history.

---

We have also escalated this to our development team so they can review how this limit is applied and make sure it does not keep blocking per-item conversions for accounts. We will update you as soon as it is live.
````

## Why a retry did nothing, with the next step

````
Hey @Name, here's what's happening:
- The retry only reprocesses conversions in `FAILED`. The `NOT_SENT` ones are skipped, that's why nothing happened with them.
- Those `NOT_SENT` conversions are from before `Nov 18 at 14:24 UTC`, when Hyros couldn't create the "Hyros Purchase - Ecom" conversion action in Google. That's the issue that got fixed, and from then on they're being sent.
- The `FAILED` ones with "click is too old" can't be sent: their Google click is more than 90 days older than the purchase, and Google rejects those. Retrying them won't change that.
- Today's retry did send 129 conversions to Hyros Lead.

To resend the `NOT_SENT` ones, the retry has to support them first. I'd suggest opening a new card to let the retry reprocess `NOT_SENT` conversions that were blocked by the conversion action limit. Even then, any of them with a click older than 90 days will still be rejected by Google.
````

## Summary of what was recovered

````
Hey @Name, summary of what was done:

1. Audiences. We recovered the original conditions of the 3 audiences from a database backup taken on Nov 17 at 14:12 UTC, right before the integration was deleted. We applied them to the same Meta audiences, so the ads were not touched. Before applying each one, we checked that its lead count matched what it was syncing on Nov 17.
   - Hyros buyers: 66 tags, about 29k leads.
   - Hyros Buyers APM only: 288 tags, about 44k leads.
   - Hyros Email Tagging: back to !clicked and !lead, as the customer asked. It syncs in the nightly job.
2. HyrosLead. We resent to Meta the leads from Nov 13 to Nov 16 at 08:52 UTC, when the customer turned "Send lead events" back on. All of them went through, with no rejections. Leads from Nov 3 to Nov 12 can't be resent, because Meta only accepts events from the last 7 days.
3. To prevent this from happening again. When a Meta integration is deleted, the dialog now warns that the conditions and tags of the synced audiences are deleted, and that reconnecting does not bring them back. This change will be included in the next deployment.
````

## Long reply that answers two questions

````
@Name Let me explain how the flow works, since this answers both of your questions.

**Why the email was sent now and not 24 hours after the purchase**

The flow is not started by the purchase. It's started by the **trigger**, which fires when we detect the lead browsing one of the pages configured in it (members.example.com). Each time that happens, the lead enters the flow and the rules are checked again.

This is what happened with this lead:

1. **The first time** the lead browsed a trigger page, they had made a purchase within the previous 24 hours. The "Purchase/Call made" rule detected it, so the email was **not** sent.
2. **Weeks later**, on September 23 at 00:02:47, the lead browsed a trigger page again. This time the rule checked the last 24 hours and found no purchase or call (the purchase was on September 8), so the lead continued and the email was sent at 00:49.

So the email wasn't delayed. It was sent right after the lead's most recent visit.

**About changing the time window to 6 days**

The rule always counts **backwards from the moment the lead enters the flow**, not from the purchase date. A 6-day window would only stop the email if the purchase or call happened within the 6 days before the visit. In this case, the purchase was about 15 days before, so 6 days would not have caught it either.

To exclude leads like this one, the window needs to cover the time between their purchase or call and their next visit to the trigger pages. For example, a 30-day window (or more, depending on your use case) would have stopped this email.
````
