# Jira QA comment, in English

Texts I approved. They show tone, length and structure. Never copy their facts.

## Bugfix with concrete values

````
The refund amount now comes from BigCommerce, so a partial refund reduces only the refunded part of the sale. Full refunds and sales refunded before this release should behave as before.

1. Create an order for 29.95 with the BigCommerce integration connected and issue a **partial refund of 15.00**. The CRM Refund column shows **15.00**, not 29.95, and the sale is not marked as fully refunded.
2. Issue a second partial refund of 5.00 on the same order. The CRM shows the cumulative **20.00**, with no double count.
3. Issue a full refund on a new order. The sale shows its full price as refunded, as before.
4. Refund an order through a status change to `Refunded` and then through a refund event. The sale shows as refunded once, with **no duplicate** amount.
5. Open a sale refunded before this release. It keeps its previous refunded amount, because this change does not correct it.
````

## Feature behind a flag, with a known break

````
Shopify stores connected through the public app now use short-lived tokens that renew on their own. This is behind the `SHOPIFY_APP_ONLY_TOKENS` feature flag, which must be **enabled for the test product before connecting the store**.

1. With the flag on, connect a Shopify store from scratch through the public app. The connection succeeds, the web pixel is created and the integration is `ACTIVE`.
2. Leave that store connected for **more than 1 hour**, then place orders and update customers in Shopify. Sales and leads keep arriving in Hyros, the integration stays `ACTIVE` and **no expired token notification** shows up.
3. Uninstall the app from the Shopify admin, then connect the same store again from Hyros. The uninstall sets the integration to `INACTIVE` with the app uninstalled notification, and the reconnect **succeeds on the first try** with no auth error.
4. Regression with the flag off: connect a store through the public app and through a custom app. Both behave as before, and the tokens do not expire.

**Expected break when turning the flag off:** a store connected while the flag was on stops working if the flag is turned off later. Within about 1 hour its token expires, the integration goes `INACTIVE` and the user gets the expired token notification. This is known and accounted for. Reconnecting the store with the flag off fixes it.
````

## Refactor with no behaviour change

````
This is a cleanup with no expected behavior change. The goal is a regression pass on lead conversions.

1. A new lead opts in through an ad click. One lead conversion is created.
2. The same lead opts in again. With `EXISTING_LEADS_CONVERSION` off, nothing new is created. With it on, there is still no duplicate for the same event.
3. The same lead matches a rule with a different event name. A second conversion is created for that event.
4. Product with two Facebook integrations on different pixels. Each pixel gets its own conversion, with no duplicate per pixel.
5. Deferred rules (conversion starts in `VALIDATING`) and Google Ads lead conversions are created once, with no duplicates on repeated events.
````

## Flow with setup, SQL and reference logs

````
The daily job now really uninstalls the Shopify app of accounts blocked for more than 30 days. When the account is enabled again, the customer is told to reconnect, and reconnecting Shopify sets the integration back to `ACTIVE`.

Setup: an account with the Shopify public app installed on a dev store that no other Hyros account uses.

1. In Super Admin > User Info, set **Lock Account** to `ACCOUNT_BLOCKED` and click Change. Then move the block date back: `UPDATE hero_users SET last_blocked_date = DATE_SUB(NOW(), INTERVAL 31 DAY) WHERE id = <userId>;`
2. In Super Admin settings > Jobs Manager, run `uninstallAppsForBlockedUsersJobDetail`. The app is **no longer installed** in the store (Shopify admin > Settings > Apps), and the integration shows `INACTIVE` in Integrations > Shopify.
3. Set **Lock Account** back to `ENABLED`. The account gets a **"Reconnect your integrations"** notification that lists the Shopify store, plus Stripe if it is `INACTIVE`. Inactive HubSpot or HighLevel integrations are not listed, because they keep the daily invalid token notification.
4. Reinstall Shopify from Integrations. The integration is back to `ACTIVE`, and a test order placed in the store arrives as a sale.
5. Enable a blocked account that has no inactive Shopify or Stripe integration. **No** notification is created.

**Reference logs**

Step 2 (integrations):

```
10:18:12 [INFO] UninstallAppsForBlockedUsers : Job started
10:18:12 [INFO] UninstallAppsForBlockedUsers : [UNINSTALL_APPS_FOR_BLOCKED_USERS] Found 1 blocked users with Shopify integration to process
10:18:12 [INFO] UninstallAppsForBlockedUsers : Queued app uninstall for user 10 store <externalId>
10:18:12 [INFO] ShopifyService : Uninstalling the Shopify app for integration <externalId> because no other Hyros account uses store example-store.myshopify.com
10:18:15 [INFO] ShopifyAccessTokenProvider : Dropping the cached app-only access token for shop example-store.myshopify.com
10:18:15 [INFO] ExternalIntegrationService : [SHOPIFY] Marking integration with externalId: <externalId> as INACTIVE for user: userId: 10
10:18:16 [INFO] AbstractKafkaMessageListener : [UNINSTALL_APPS_FOR_BLOCKED_USERS] Successfully processed uninstall for externalId: <externalId> - Provider: SHOPIFY
```
````

## List of expected behaviours

````
1. An agent keeps running when its SDR-only inbox needs reconnection.
2. If that integration also sends marketing emails, the agent still stops.
3. The user gets a new "SDR paused" notification that lists the affected agents.
4. SDR replies and forwards on the broken inbox fail, and the lead moves on.
5. Reply checks skip the broken integration, and waiting threads expire to `EXCEEDED`.
6. When the 2 hour flag expires, Air asks Hyros for the real state of the integration.
7. If the integration only needs reconnection, Air keeps its threads and sends no false "integration deleted" notification.
8. If the integration was deleted, Air stops its threads, as before.
9. A network error with Hyros no longer stops threads. Air retries on the next check.
10. After reconnection, reply checks work again with no agent restart.
````

## Context of the cause and what the fix restores

````
Context: the issue was not coming from subject variants. It was caused by the step that removes duplicate links from the email. It only affected representative type emails, and only when the email actually contained a repeated link (if there was no duplicate, nothing happened).

When deleting the duplicate link, the entire email header was lost, along with:

1. The typography. The email arrived in Times/serif instead of Arial. This is what QA reported.
2. The template's base design styles: margins and text color.
3. The mobile version of the signature: it stopped adjusting properly on small screens.
4. The fallback subject line. If the subject was left with an uncompleted field, there was no longer anything to replace it with at the time of sending. It failed silently.
5. The email title.
6. The document format declaration, which in some email clients changes how the whole email looks.

The fix returns the complete email instead of just its content, so all 6 points are restored at once.
````
