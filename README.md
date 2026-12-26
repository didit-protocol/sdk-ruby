# Didit Ruby SDK

The official [Didit](https://didit.me) Ruby library.
Identity verification (KYC), business verification (KYB), AML screening, biometrics, transaction monitoring, Travel Rule and customer authentication, from your backend.

- Every Didit server API: sessions, standalone checks, KYB, users and businesses, workflows, webhooks, cases, bank data, transactions, wallet screening, Travel Rule and account management.
- Typed results with RBS signatures (checked with Steep), generated from the [OpenAPI contract](openapi/).
- Webhook verification and Didit Authentication (OpenID Connect) token verification built in.
- Standard library `net/http` with persistent connections, retries and timeouts. The only dependency is `jwt`, and only the Authentication module loads it.

## Install

```ruby
# Gemfile
gem "didit-sdk"
```

```sh
gem install didit-sdk
```

```ruby
require "didit"
```

Ruby 3.1 or newer (tested on 3.1, 3.2, 3.3, 3.4 and 4.0).

## Quickstart

Create a session, send the user to its URL, read the decision and verify the webhook Didit sends when it changes.

```ruby
require "didit"

didit = Didit::Client.new # reads DIDIT_API_KEY

session = didit.sessions.create(workflow_id: "your-workflow-id", vendor_data: "user-42")
redirect_to session.url

decision = didit.sessions.retrieve_decision(session.session_id)
decision.status # => "Approved", "Declined", "In Review", ...
decision.id_verifications&.first&.first_name

# In your webhook endpoint (Rails), with the raw body:
event = didit.webhooks.verify(request.raw_post, request.headers, ENV.fetch("DIDIT_WEBHOOK_SECRET"))
case event
in Didit::Webhooks::StatusUpdatedEvent(status: "Approved", session_id:) then approve(session_id)
in Didit::Webhooks::StatusUpdatedEvent then nil
in Didit::Webhooks::UnknownEvent then nil # a type this SDK version does not know yet
else nil
end
```

[`examples/quickstart.rb`](examples/quickstart.rb) runs the same steps. [`examples/`](examples/) also has standalone ID verification, AML screening, transaction screening, Travel Rule, Bank data, Authentication, webhook receivers for Rails, Sinatra and Rack, and an alert webhook receiver.

## Configuration

```ruby
didit = Didit::Client.new(
  api_key: "...",              # default ENV["DIDIT_API_KEY"]
  organization_id: "...",      # default ENV["DIDIT_ORGANIZATION_ID"]; needed by application-scoped methods
  application_id: "...",       # default ENV["DIDIT_APPLICATION_ID"]; needed by application-scoped methods
  base_url: "https://verification.didit.me",
  account_base_url: "https://apx.didit.me/auth/v2",
  timeout: 60,                 # seconds per attempt
  max_retries: 2,
  default_headers: {},
  logger: nil,                 # any object with #debug; or DIDIT_LOG=debug for stderr
  http_client: nil             # ->(uri) { Net::HTTP.new(...) } for proxies or a CA bundle
)
```

- One client per process is the intended use. It is thread safe, keeps connections open per host, and a forked child never reuses its parent's connections.
- `with_options` returns a copy with some options changed that shares the connections: `didit.with_options(timeout: 5, max_retries: 0)`.
- Every method takes `request_options:` for one call: `{ timeout:, max_retries:, extra_headers:, extra_query:, extra_body:, idempotency_key: }`.
- Application-scoped methods (all of `cases`, `networks`, `regulatory_reports`, `report_templates` and `business_sessions`, and some of `sessions`, `users`, `businesses` and `transactions`): the SDK fills `organization_id` and `application_id` from the client, and raises `Didit::ConfigurationError` before sending when either is missing.
- The API key is sent only to `base_url`. It never appears in logs, error messages or error bodies.

## Making calls

Resources follow the API: `didit.sessions`, `didit.sessions.imports`, `didit.users`, `didit.transactions.rules`, `didit.cases.notes`, and so on.
Ids in the URL are positional arguments; everything else is a keyword.

```ruby
didit.users.update("user-42", display_name: "Maria", metadata: { plan: "gold" })
didit.sessions.update_status(session_id, new_status: "Declined", comment: nil) # nil sends JSON null
```

A keyword you leave out is not sent. Unknown or missing keywords raise `ArgumentError`, like any Ruby method.
Nested objects are Hashes with the API's field names, as symbols or strings.

Results are typed objects:

```ruby
session.session_id         # typed reader
session[:session_id]       # any field, also ones this SDK version does not know yet
session.to_h               # the JSON object with symbol keys
session.created_at         # Time
```

`didit.with_raw_response` gives the HTTP response behind a result:

```ruby
raw = didit.with_raw_response.sessions.create(workflow_id: "...")
raw.status      # => 201
raw.request_id  # => "..."
session = raw.parse
```

## Errors

| Error | When |
|---|---|
| `Didit::DiditError` | base of everything below |
| `Didit::APIConnectionError` / `Didit::APITimeoutError` | no response |
| `Didit::APIStatusError` | any non-2xx, with `status`, `body`, `headers`, `request_id` |
| `BadRequestError` 400, `AuthenticationError` 401, `PermissionDeniedError` 403, `NotFoundError` 404, `ConflictError` 409, `UnprocessableEntityError` 422, `RateLimitError` 429, `InternalServerError` 5xx | subclasses of `APIStatusError` |
| `Didit::APIResponseValidationError` | a 2xx that is not the documented content, or a pagination link that loops or leaves the API |
| `Didit::WebhookVerificationError` | webhook verification failed, with a `reason` |
| `Didit::TokenVerificationError` | an Authentication token failed verification, with a `reason` |
| `Didit::ConfigurationError` | missing API key or ids, or an invalid argument, before anything is sent |

```ruby
begin
  didit.sessions.retrieve_decision(session_id)
rescue Didit::NotFoundError
  # ...
rescue Didit::APIStatusError => e
  logger.warn("Didit #{e.status}: #{e.message}") # the message ends with the request id
end
```

## Retries and timeouts

Failed requests are retried up to `max_retries` times (default 2) with exponential backoff from 0.5 s, full jitter, capped at 8 s, honouring `Retry-After` (capped at 60 s).
GET, HEAD, PUT and DELETE are retried on connection errors, timeouts, 408, 429 and 5xx.
POST and PATCH are retried only on 429 and when the connection failed before the request was sent, never after it may have reached the server.

### Idempotency

The `idempotency_key` request option sends an `Idempotency-Key` header, so repeating the same operation with the same key never runs or bills it twice.

```ruby
didit.sessions.create(workflow_id: "wf", request_options: { idempotency_key: "signup-8c1f" })
```

With a key, POST and PATCH are retried like GET.

## Pagination

```ruby
page = didit.sessions.list(limit: 50)
page.total_count          # the API's count across pages
page.each { |s| puts s.status } # this page
page.next_page            # the next Didit::Page, or nil

didit.sessions.list(limit: 50).auto_paging_each { |s| puts s.session_id } # every page, fetched as needed
```

## Files and binary responses

Upload arguments take a `Pathname`, an `IO` (`File`, `StringIO`, ...), a `String` with the file's bytes, or a `Didit::FilePart` to set the file name and content type:

```ruby
didit.id_verification.verify(front_image: Pathname("passport.jpg"))
didit.face_match.compare(user_image: File.open("selfie.jpg", "rb"), ref_image: Didit::FilePart.new(bytes, filename: "ref.png"))
```

Reports come back as bytes, or in chunks to a block:

```ruby
pdf = didit.sessions.generate_pdf(session_id)
File.open("report.pdf", "wb") { |f| didit.sessions.generate_pdf(session_id) { |chunk| f.write(chunk) } }
```

## Webhooks

```ruby
event = Didit::Webhooks.verify(raw_body, headers, secret)            # or didit.webhooks.verify(...)
event = Didit::Webhooks.verify(raw_body, headers, [new_secret, old_secret]) # during a rotation
```

- Pass the raw request body: `request.raw_post` in Rails, `request.body.read` after `request.body.rewind` in Sinatra (it may have read the body for its params), `env["rack.input"].read` in Rack. Headers can be a Hash in any case, a Rack env or Rails `request.headers`.
- A delivery is accepted when `X-Signature` matches the body, `X-Signature-V2` matches its canonical JSON, or a `-Previous` variant matches (secret rotation). Timestamps older or newer than `tolerance:` (300 s) are rejected.
- `verify_parsed(payload, headers, secret)` is for frameworks that only give you the parsed JSON; it can check `X-Signature-V2` only.
- The deprecated `X-Signature-Simple` counts only with `allow_simple: true`; then `event.body_authenticated?` is false and you should re-fetch the record from the API.
- Failures raise `Didit::WebhookVerificationError` with `reason`: `:missing_signature`, `:invalid_signature`, `:missing_timestamp`, `:timestamp_mismatch`, `:timestamp_out_of_tolerance` or `:invalid_payload`.
- Events are typed: `StatusUpdatedEvent`, `DataUpdatedEvent`, `UserStatusUpdatedEvent`, `UserDataUpdatedEvent`, `BusinessStatusUpdatedEvent`, `BusinessDataUpdatedEvent`, `ActivityCreatedEvent`, `TransactionCreatedEvent`, `TransactionStatusUpdatedEvent`, `TravelRuleStatusUpdatedEvent`, `WalletAlertTriggeredEvent`, `WorkflowComplianceChangedEvent`, `KybRegistrySearchResolvedEvent`, the `Bank*Event` classes for every `bank.*` type, and `UnknownEvent` for anything else. Session events carry the typed `decision`.
- `WalletAlertTriggeredEvent` (`wallet.alert.triggered`) reports that a screened wallet's alert opened, reopened or got worse (`alert_event`). Its `triggered_at` (a `Time`), `dominant_risk_category` and `transaction_id` can be `nil`.
- `kyb.registry_search.resolved` callbacks arrive unsigned, so `verify` rejects them (with `:missing_signature`, or a timestamp reason when their timestamp fails the checks that come first). `Didit::Webhooks.parse_event(JSON.parse(body))` reads one without verifying it; treat it as untrusted and re-fetch the data from the API.

See [`examples/webhooks/`](examples/webhooks/) for Rails, Sinatra and Rack receivers. In a Rails controller that inherits from `ActionController::Base`, skip CSRF protection for the webhook action.

### Alert webhooks

Alert webhooks (`alert.*`) send your team's alerts, such as a verification in review, a failed top-up or a service incident, to a destination you add in the console under **Organization settings** > **Team notifications**. They have their own secret and signature, so verify them with `verify_alert`, not `verify`:

```ruby
alert = Didit::Webhooks.verify_alert(request.raw_post, request.headers, ENV.fetch("DIDIT_ALERT_SECRET"))
# or didit.webhooks.verify_alert(...)
case alert
in Didit::Webhooks::ServiceDegradedAlert(data:) then page_on_call(data&.service_name, data&.status)
in Didit::Webhooks::BillingAutorefillFailedAlert(data:) then notify_billing(paused: data&.paused == true)
in Didit::Webhooks::UnknownAlert then nil # an alert type this SDK version does not know yet
else notify_team(alert.title, alert.url)
end
```

- Pass the raw body and the full secret, including `whsec_`. `X-Signature-V2` must be the HMAC-SHA256 of `"<X-Timestamp>.<raw body>"`, compared in constant time, and `X-Timestamp` within `tolerance:` (300 s). Both headers are checked exactly as received, before the body is read: `X-Timestamp` must be 1 to 20 ASCII digits and `X-Signature-V2` one 64-character lowercase hex value, never trimmed, and a repeated header is rejected. The timestamp is checked first and the body is parsed only after the signature matches; it must be a JSON object with a string `webhook_type`.
- Failures raise `Didit::WebhookVerificationError` with `reason` `:missing_timestamp`, `:timestamp_out_of_tolerance`, `:missing_signature`, `:invalid_signature` or `:invalid_payload`. Answer them with `400`: Didit marks a destination that answers `401`, `403`, `404` or `410` for reconnection.
- Alerts are typed by `webhook_type`: `VerificationInReviewAlert`, `BusinessVerificationInReviewAlert`, `TransactionHeldAlert`, `AmlMonitoringHitAlert`, `BillingLowBalanceAlert`, `BillingBankConnectionsEndingAlert`, `BillingAutorefillFailedAlert` (`data.paused`), `BillingBackupCardChargedAlert`, `WebhookDeliveryFailingAlert`, `ServiceDegradedAlert` and `ServiceRecoveredAlert` (`data` is a `ServiceStatusAlertData`), `TestAlert`, and `UnknownAlert` for any other type. Each has `alert_id` (the same on every retry, so use it to drop duplicates), `created_at`, `severity`, `organization`, `title`, `subtitle`, `data` (`event`, `label`, `value`) and `url`; keys the SDK does not know stay readable with `alert[:key]` and `alert.data[:key]`. A field Didit leaves out or sends as `null` reads as `nil`, so use `alert.data&.paused`.

[`examples/alert_webhooks.ru`](examples/alert_webhooks.ru) is a Rack receiver for alerts: it refuses to start without `DIDIT_ALERT_SECRET`, limits the body to 64 KiB, handles each `alert_id` once in a bounded, locked cache (an alert without one is always handled; use a unique insert in your database with several workers) and answers other methods with `405` and `Allow: POST`. See [Alert webhooks](https://docs.didit.me/integration/alert-webhooks).

## Bank data

`didit.bank` runs account checks and reads bank data after the person connects a bank once.

```ruby
link = didit.bank.create_link(access: "ongoing", data: ["accounts"])
# Deliver link.url privately to the person connecting their bank.

# In the webhook handler, using the link ID saved for this person:
event = didit.webhooks.verify(raw_body, headers, ENV.fetch("DIDIT_WEBHOOK_SECRET"))
if event.is_a?(Didit::Webhooks::BankConnectionCreatedEvent) && event.connection_id &&
   didit.bank.get_link(link.id).connection_id == event.connection_id
  accounts = didit.bank.list_accounts(event.connection_id, limit: 50)
  accounts.items.size # accounts on this page
end
```

- `create_link` returns the hosted `url`, a `client_token` for Bank Link in a modal or inline, `expires_at` and `quote`. A completed link creates a connection (`bank.connection.created`) or a `bank.link.failed` event with its `error_code`.
- `bank.link.*` events read `link_id`, `status`, `connection_id`, `connection_ids`, `renews_connection_id`, `check_id` and `error_code`. `connection_ids` lists every connection the link produced, first one first: one per bank on a link created with `allow_multiple_institutions`, and empty until the link completes; it is `nil` on events stored before the field existed. On a multi-bank link `connection_id` is only the first bank, so check membership in `connection_ids` first and keep the singular fallback for older events and renewals. `renews_connection_id` is the connection a renew link targets, `nil` on a link that renews nothing and on events stored before it existed; `connection_id` stays `nil` until the link completes, and an older failed renewal may carry its target only in `connection_id`. To find the connection a link is about, use `event.renews_connection_id || event.connection_id`.
- `bank.connection.updated` has two shapes: a revocation starting reads `revocation_status` (`"pending"`), every other update reads `status_reason` (`"insufficient_balance"`, `"first_sync_failed"` or `nil`) and `ends_at` (a `Time` or `nil`); the fields of the other shape read `nil`. `bank.connection.revoked` may read `ended_by` `"system"` with `status_reason` `"unpaid"`: Didit ended the connection because its coming month was not paid.
- Cursor lists (`list_accounts`, `list_connections`) return `items` and `next_cursor`; `list_transactions` returns `items`, `next_page_token` and `has_more`. `sync_transactions` reads the change feed from a `cursor`.
- Bank data needs the `bank-data` permission on the API key: without it the API answers `403` with code `bank_data_access_denied`. A live sync past the bank's daily limit answers `429` with code `refresh_limit_reached` and `Retry-After`.
- `delete_connection` stops access at the bank and deletes the stored accounts, balances and transactions; it cannot be undone. `revoke_connection` stops access; stored data stays readable until the retention window ends.
- In production Bank data is on for sandbox applications first; a live application's calls answer `404` until it is enabled.

[`examples/bank_connection.ru`](examples/bank_connection.ru) runs the same steps.

## Transactions and Travel Rule

```ruby
txn = didit.transactions.create(
  transaction_id: "order-1001", transaction_category: "finance",
  transaction_details: { direction: "outbound", amount: 1500, currency: "EUR", action_type: "withdrawal" },
  subject: { entity_type: "individual", vendor_data: "user-42", full_name: "Maria Garcia" }
)
txn.status
didit.transactions.rules.list
didit.transactions.travel_rule.update_transfer(txn.txn_id, payment_txn_id: "0xabc...")
didit.wallet_screening.screen(wallet_address: "0x...", blockchain: "ethereum")
didit.travel_rule.list_vasps(search: "exchange")
```

Webhooks `transaction.created`, `transaction.status.updated` and `travel_rule.status.updated` arrive as typed events.

## Authentication

Didit Authentication gives your application an OpenID Connect issuer for your users. The `Didit::Authentication` module is for your backend: it verifies the tokens your frontend sends, exchanges codes, refreshes tokens, checks sessions, creates step-up verifications and approves or denies agent access requests. It never uses the API key.

```ruby
auth = Didit::Authentication.new("https://acme.auth.didit.me", client_id: ENV["DIDIT_APPLICATION_ID"])
# or Didit::Authentication.from_publishable_key("pk_live_...")

claims = auth.verify_access_token(bearer_token)           # ES256, typ at+jwt, iss, exp/nbf/iat with 60 s leeway
claims.sub
claims.org&.role

pkce = Didit::Authentication.create_pkce                  # redirect with pkce.code_challenge, state and nonce
tokens = auth.exchange_code(params[:code], code_verifier: pkce.code_verifier, redirect_uri: callback_url)
id = auth.verify_id_token(tokens.id_token, nonce: session[:nonce])
tokens = auth.refresh(tokens.refresh_token)               # serialise refreshes per session: reusing one revokes it

auth.get_session(access_token)                            # instant revocation check

amount = "250.00"
step_up = auth.create_step_up(access_token, action: "payout", amount: amount, currency: "EUR", return_to: url)
payout_approved = step_up.required == false
if step_up.required == true && %w[payout device].include?(step_up.rule)
  # After verification at step_up.verification_url, read the result. Accept each id only once.
  result = auth.retrieve_step_up(access_token, step_up.id)
  payout_approved = result.approved? && result.rule == step_up.rule &&
                    result.amount == amount && result.currency == "EUR"
end

options = auth.create_agent_approval_options(access_token, challenge: agent_challenge).options # WebAuthn options for the browser
consent = auth.submit_agent_consent(access_token, challenge: agent_challenge, decision: "approve", assertion: assertion,
                                    scopes: ["read"], organization_ids: [org_id], lifetime: 86_400)
consent.approved? ? consent.code : consent.denied?        # the agent request secret (challenge) is never logged
auth.revoke_session(access_token)
```

Discovery and keys are fetched on first use and cached as the issuer's `Cache-Control` says; an unknown key id triggers at most one refetch per minute.
Rejected tokens raise `Didit::TokenVerificationError` with a `reason` such as `:unsupported_algorithm`, `:invalid_issuer`, `:invalid_audience`, `:expired` or `:unknown_key`.

## Account management

The `didit.account` methods use the account API (`https://apx.didit.me/auth/v2`) and a Bearer token instead of the API key:

```ruby
login = didit.account.login(email: "you@example.com", password: "...")
account = didit.with_options(account_token: login.access_token)
account.account.organizations.list
```

## Debug logging

`DIDIT_LOG=debug` prints one line per request to stderr: method, path, status, duration and request id. It never prints bodies, headers or query strings. Pass `logger:` to send the same lines to your logger.

## Language notes

Choices this SDK makes where [docs/DESIGN.md](docs/DESIGN.md) leaves the language idiom open:

- **Arguments.** Ids in the path are positional; request fields are keywords. An omitted keyword is left out of the request and `nil` sends JSON `null`. `Didit::OMIT` leaves a keyword out explicitly, which helps when building calls conditionally. Keywords that are Ruby keywords (`retry:`, `case:`) work as usual.
- **Names.** Methods and readers are snake_case. A field that would hide an `Object` method gets a trailing underscore (`method` is `method_`); camelCase fields read as snake_case (`firstName` is `first_name`). An operation whose method name is a method every Ruby object has appends the singular resource (`messages.send` is `messages.send_message`); a name that would still hide a built-in method raises at generation time. `model[:wireName]` always gives the raw value.
- **Types.** Responses are `Didit::Model` subclasses under `Didit::Types`, loaded on first use. Readers convert on access and never raise: a value with an unexpected shape comes back as it is. Date-times are `Time`, dates are `Date`, numbers are `Float`, and string decimals stay strings. Models support `to_h`, `to_json`, `==` and pattern matching (`in {status: "Approved"}`).
- **Open enums.** Known values are frozen string constants (`Didit::Types::SessionDecisionStatus::APPROVED`, plus `VALUES`); values the SDK does not know are returned unchanged.
- **Signatures.** RBS signatures ship in `sig/` with the gem, so Steep users get typed calls and results. Readers of required fields are typed non-nil; if the API ever omits one, the reader returns nil.
- **Pages.** `Didit::Page` is `Enumerable` over the current page. Use `total_count` for the API's `count` (because `Enumerable#count` counts this page), `next_url`, `previous_url`, `next_page` and `auto_paging_each`. A `next` link to another origin, or one already followed, raises `APIResponseValidationError`. Lists that page with `next_offset` (case action receipts and duplicates) return plain results.
- **Errors.** Error names follow DESIGN. `APIResponseValidationError` (Python's name) covers 2xx responses that are not JSON and bad pagination links. Every check made before sending raises `ConfigurationError`, including invalid path ids (empty, `.` or `..`), uploads and request options. Verification `reason`s are Symbols.
- **Timeouts.** `timeout` applies to each attempt's connect, write and read separately, as net/http does; there is no overall deadline.
- **HTTP.** net/http with a small connection pool per origin. Redirects are never followed. Proxies come from the usual `http_proxy`/`https_proxy` variables, or from `http_client:`, a callable that returns a configured, not yet started `Net::HTTP` for a URI.
- **Uploads.** Files are read into memory before sending, so a retry can resend them. Content types come from a fixed table of file extensions, not the host's MIME database.
- **Deprecations.** Methods for operations removed from the API stay for one minor version and warn once through Ruby's `:deprecated` warning category (shown with `Warning[:deprecated] = true` or `ruby -W:deprecated`).
- **Webhooks.** The canonical JSON is serialised by the SDK itself, because Ruby prints floats differently from Python (`1.0e-05` instead of `1e-05`). `event.verified_by` names the header that matched. `verify` and `verify_parsed` take a `now:` keyword for tests.
- **Authentication.** The `jwt` gem checks the ES256 signature; the SDK checks everything else. `verify_id_token(token, nonce: nil)` requires a token without a nonce (the refresh case). A step-up's `method` field reads as `verification_method`. `clock:` (unix seconds) is for tests. The issuer is configured without a trailing slash; if its discovery document names it with one, tokens must carry that exact `iss`. A discovery document that names another issuer raises `ConfigurationError` and is fetched again only after a minute. Publishable keys are read with or without `=` padding.

## Development

See [CONTRIBUTING.md](CONTRIBUTING.md): generated versus hand-written code, `bundle exec rake generate`, tests, the daily spec sync and releases.

## Versioning

[Semantic versioning](https://semver.org), with one rule for API changes (DESIGN section 13):

- A change that mirrors the Didit API ships in a minor version, even when it can break typed code: a type change, a field that can now be null, or a removed field, operation or enum value. The API already behaves that way for every caller, so an older SDK version is not safer. The release notes list these changes under "API changes that can break typed code"; read that section before you upgrade, because a `~> 2.1` requirement installs new minor versions.
- A major version is only for a change to the SDK's own design: renaming or removing a method or resource the API still has, changing client configuration, errors, retries, pagination or webhook verification, or dropping a Ruby version.
- A method whose operation was removed upstream stays one more minor version, marked deprecated.
- A change limited to the API documentation releases nothing on its own; it ships with the next release.

The gem moved to 2.0.0 on 2026-11-05 under an earlier rule and continues from there. Releases are cut by release-please and the changelog is generated.

## Links

- API reference and guides: https://docs.didit.me
- Webhooks: https://docs.didit.me/integration/webhooks
- Design contract shared by every Didit server SDK: [docs/DESIGN.md](docs/DESIGN.md)
- Security: [SECURITY.md](SECURITY.md)

## License

MIT
