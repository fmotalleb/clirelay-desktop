# CLIRelay contract

The implementation follows the supplied portal contract, cross-checked against local client request definitions and fixtures. A live server and authoritative server checkout were unavailable for validation. Deployments must support the following routes under the same normalized base. The client removes trailing slashes and the /manage or /manage/apikey-lookup suffix, preserves deployment paths, and rejects credentials, query strings and fragments.

| Method and path | Credentials and body | Fields consumed |
| --- | --- | --- |
| POST /v0/portal/auth/login | username and password JSON | access_token, refresh_token, expires_at, refresh_expires_at, user.id, user.username, must_change_password |
| POST /v0/portal/auth/refresh | refresh_token JSON | Replacement session for the same user |
| GET /v0/portal/auth/me | Portal bearer | user.id, must_change_password, model-rules, quota-usage |
| GET /v0/portal/api-keys | Portal bearer | items with id, disabled, expires_at, is_default, quota and rule fields |
| GET /v0/portal/api-keys/{id}/secret | Portal bearer, ID encoded as one segment | Matching id and key |
| POST /v0/management/public/usage/summary | Portal bearer and empty JSON object | found, quota-scopes and legacy limits |
| GET /v1/models | Selected key bearer | data with id and optional numeric created |

TLS uses the system trust chain. Redirects are disabled for CLIRelay. The default connect and response timeouts are 10 and 25 seconds. Refresh is single-flight and runs approximately 30 seconds before expiry or on demand. A rejected access token gets one refresh and replay. Terminal account and revocation errors require login. No server-side logout endpoint is assumed. Error mapping uses known codes and HTTP status, discarding raw response text.

Account totals use the account scope. Key totals use the key listing. Each quota-limits matrix supplies requests, tokens and cost by window, matched with quota-usage.total. Missing cells in a supplied usage matrix count as zero. Model rules match by ID against quota-usage.rules[].used. Five-hour resets use five-hour-resets-at. Period spending uses period, limit, used and resets_at. A matching period augments an existing cost reset. Legacy daily and lifetime request and cost pairs in limits or at the top level only fill missing buckets. Limits are never added together. A false found flag is unavailable. An empty valid response reports no limits. Invalid, nonpositive limits and negative or nonfinite usage are discarded.

Updates use a separate HTTPS client. See the [release contract](build.md).
