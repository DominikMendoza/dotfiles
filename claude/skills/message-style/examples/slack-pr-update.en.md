# Slack message about a PR, in English

Texts I approved. They show tone, length and structure. Never copy their facts.

## Bugfix with the cause explained

````
Hi, leaving the PR for this HAT. I noticed we were using the domain to detect Google Workspace emails, which is not very accurate, since many Google Workspace accounts use a custom domain. So I added a check based on the host.
````

## Short bugfix

````
Leaving another PR, for the HMA about illegal characters in URLs. Instead of discarding them right away, I checked the logs and noticed CDNs usually add them to serve images in different resolutions on the fly. What I did now is remove that part so we get the image the regular way.
````

## Large PR with a list of changes

````
Hi, leaving the PR so we can catch replies sent from any other integration that have the SMTP integration's sender as reply-to.
• Changed the strategy for sending the identifier through the emails.
• Tuned the IMAP filter so it finds the replies better.
• Added an extra section to the templates for the "tracking identifiers".
    ◦ No need to regenerate the templates.
    ◦ If they are not SDR emails, these identifiers are not sent.
• Reworked the `SMTPEmailClient` class so it is easier to test, and added its test cases.
````

## One card split in two PRs

````
Hi guys, about this card AIR-1816, I am leaving 2 PRs because the two changes are quite different, so it is easier to digest:
• PR so the prospect analysis supports other providers besides Anthropic, OpenAI for now.
• Draft PR to add a new field that tells apart the models that support structured outputs, which we use in other contexts too. It is a draft because after merging the previous branch I plan to merge it into develop as well. I exposed it as a checkbox, off by default, in the models UI. Leaving a short video there.
````

## PR with open points to decide

````
Leaving the PR with the migration job for the TPT.
There are a few things we still need to discuss and define:
• The job is set to run every 10 days.
• I added a property to test with, with a default value of 10k.
• I put the migration in 167/01. It is still not clear how we are going to ship it, so the number is not final.
````

## Feature behind a flag

````
Hi team! The PR for the Shopify expiring tokens card is open. With the `SHOPIFY_APP_ONLY_TOKENS` flag on, stores connected through the public app get short lived tokens from Shopify and renew them on their own, so syncs keep running after a token expires. If a customer uninstalls the app, the integration is still disabled and they get the usual notification, and a temporary Shopify outage no longer disconnects the store. It also fixes reconnecting a store right after reinstalling the app, which was failing. With the flag off nothing changes for customers. Would appreciate a review when you get a chance :peepo-love:!

The setup on the Shopify side is already done, and the AWS secrets are configured too.
````

## Hotfix with a step after the deploy

````
[HOTFIX] Hi I leave this PR for this HPC fixing the missing reason on Google conversions blocked by the conversion action limit, and counting only the enabled conversion actions toward that limit. After the deploy we need to run a one-off update in PROD OpenSearch. It is in the PR description.
````
