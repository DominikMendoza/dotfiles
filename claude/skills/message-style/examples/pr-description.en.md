# Pull request description, in English

Texts I approved. They show tone, length and structure. Never copy their facts.

## Refactor with no behaviour change

````
Cleans up `TrueTrackingService.shouldCreateLeadConversion`. Once the tracker name dedup passed, every remaining branch returned true, so the `EXISTING_LEADS_CONVERSION` and `VALIDATING` checks never changed the result. Both are removed.

No behavior change. A lead conversion is still skipped only when the lead already has one with the same tracker name and adspend type (same business and pixel for Facebook, same ad management id for Google). `EXISTING_LEADS_CONVERSION` is still enforced where it applies, in `LeadOptInService`, before the conversion is built.

Also updates the assertion message of `existingLeadsConversionMetadataDoesNotRescueAnExactTrackerMatch`, which described the removed check order.
````

## Bugfix explained through behaviour

````
Makes BigCommerce refunds of specific products land on the sales of those products. Before, every partial refund was split across all sales of the order by price, so refunding one product also reduced the others. Now, when a product is refunded, we read which order lines BigCommerce marks as refunded and apply each line's refunded value to its own sale. Custom amount refunds are still split across the sales of the order, and full refunds behave as before.

**Each refund event recalculates the refunded amount of every sale from what BigCommerce reports for the whole order**, so a repeated event changes nothing and item and custom refunds on the same order add up to the BigCommerce total in any order. Other integrations are not affected: the refund step moved to a new `applyRefundToSales` hook that keeps the previous behavior by default.
````

## Bugfix with the condition a reviewer must not miss

````
When Data Manager rejects `ingestEvents` with `PERMISSION_DENIED` on the customer's account, the conversions now end `FAILED` with `PERMISSION_DENIED` and a warning is logged. Before, they went back to `PENDING` with `DEFAULT_ERROR`, were re-sent on every job run and raised one New Relic error per retry, while the customer saw no reason.

**Only a denial on the customer's account fails the conversions:** the `ErrorInfo` must come from `datamanager.googleapis.com` with reason `PERMISSION_DENIED`, which all 491 production errors carry. Any other rejection, including a denial on our own project such as `SERVICE_DISABLED`, keeps the previous behavior: `PENDING`, `DEFAULT_ERROR` and `fError`. The diagnostics poller uses the same check to log a warning instead of an error when `retrieveRequestStatus` is denied. Its backoff and expiry do not change.

The submit result is now `DataManagerSubmitResult`, which carries the state each conversion takes.
````

## Feature behind a flag

````
Adds Shopify app-only access tokens behind the `SHOPIFY_APP_ONLY_TOKENS` flag, ahead of Shopify moving public apps to expiring offline tokens. For flagged products with a public app integration, every Admin API call now gets its token from `ShopifyAccessTokenProvider`. It requests the token with the client credentials grant and a client assertion signed with RS256 (`shopify.app-only.key-id`, `shopify.app-only.private-key`), and caches it in Redis per shop until two minutes before it expires. Custom apps and products without the flag keep using the stored token. When the flag is on, the OAuth install also asks for an expiring offline token (`expiring=1`).

When Shopify rejects a token, `invalidateIntegrationTokenExpired` first tries to get a new app-only token, and the integration stays active if Shopify issues one. **A 400, 401 or 403 on the token request means the app was uninstalled: it raises** `GenericInvalidTokenException`, so the integration is deactivated and the expired-token notification goes out as before. A 5xx or a signing failure raises a runtime exception and does not deactivate anything.

Also: Air drops its 24h cached store info when a native Shopify fetch fails, so it does not reuse an expired token. `ShopifyAPIClient` ignores cookies through a new `GenericClient.getCookieSpec` hook. The new secrets are in `Secrets-General.sh` and `task-def.json`, and the QA credentials are in `app.properties`. The refresh token of the expiring offline token is not stored, so **turning the flag off for a store connected while it was on leaves it with an expired token.**
````

## Fix with a step to run once after the deploy

````
Google conversions blocked by the 950 conversion action cap were saved as `NOT_SENT` with the error `CONVERSION_ACTION_LIMIT_REACHED` and `NO_INFO`, so the conversion history showed no reason. They now store `CONV_LIMIT_REACHED` as both the error description and the state information, which the UI already maps to "The Google account has reached the maximum limit of active conversion actions". The state stays `NOT_SENT`, and the limit-reached test now expects the new code.

The registry now stores the status Google reports for each action. Both conversion action queries select `conversion_action.status`, and `upsertFromGoogleAction` maps `REMOVED` and `HIDDEN` to their own statuses (`HIDDEN` is new in `GoogleConversionActionRegistryStatus`). `canCreateMoreActions` still counts only `ACTIVE` rows, so removed and hidden actions stop counting toward the cap, in line with Google's own limit on enabled actions per customer. An action without a known status stays `ACTIVE`, so the cap never counts too few. The 950 value is unchanged. When this reaches `staging`, `isStoredUnchanged` from `google-registry-skip-unchanged-sync` must also compare the status, or rows removed in Google stay `ACTIVE` there.

**After the deploy, run this once in PROD OpenSearch (main cluster, Dev Tools).** It gives the conversions already blocked the new code. It is a one-off request, not a stored migration, and it only changes `errorDescription`:

```
POST idx.hyros-pending-conversions-*/_update_by_query?conflicts=proceed&wait_for_completion=false
{
  "query": { "bool": { "filter": [
    { "term": { "state": "NOT_SENT" } },
    { "term": { "errorDescription": "CONVERSION_ACTION_LIMIT_REACHED" } }
  ] } },
  "script": {
    "lang": "painless",
    "source": "if (ctx._source.state == params.state && ctx._source.errorDescription == params.oldCode) { ctx._source.errorDescription = params.newCode } else { ctx.op = 'noop' }",
    "params": { "state": "NOT_SENT", "oldCode": "CONVERSION_ACTION_LIMIT_REACHED", "newCode": "CONV_LIMIT_REACHED" }
  }
}
```

The current count 2026/11/17 is `19483`docs.
````
