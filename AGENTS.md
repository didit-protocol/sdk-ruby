# Didit Ruby SDK (`sdk-ruby`)

Official Didit server-side Ruby gem (`didit-sdk`). Shared contract: `docs/DESIGN.md` (identical across all 7 server SDKs) and `CONTRIBUTING.md`. Mechanically enforced rules live in `spec/contract_spec.rb`, `spec/design_contract_spec.rb`, and `spec/authentication/contract_spec.rb`.

## Toolchain

Ruby >= 3.1, Bundler, RSpec, WebMock, RuboCop, RBS/Steep (Ruby >= 3.3).

## Commands

```sh
bundle install                  # install dev gems
bundle exec rake generate       # regenerate from openapi/
bundle exec rake generate:check # fail if generated code is stale
bundle exec rake spec           # unit tests (live skipped)
bundle exec rake codegen:spec   # generator & spec-sync tests
bundle exec rake rubocop        # lint
bundle exec steep check         # type check (Ruby 3.3+)
COVERAGE=1 bundle exec rspec    # >= 90% core line coverage
```

## Boundaries & Rules

- **Generated (never edit):** `lib/didit/{resources,types}*`, `sig/didit/{resources,types}*`, `spec/generated/`. Edit `codegen/` or `openapi/overlay.json`, then run `bundle exec rake generate`.
- **Hand-written core:** `lib/didit.rb`, `lib/didit/*.rb`, `lib/didit/internal/`, `lib/didit/webhooks*`, `lib/didit/authentication*`, matching `sig/`.
- **Read-only:** `openapi/{verification,account,authentication,webhook-vectors,breaking-vectors}.json`, `CHANGELOG.md`.
- **Sync & releases:** API changes come from `mintlify-docs`; core changes ship across all 7 SDKs with matching `docs/DESIGN.md`. Never tag or publish manually (release-please PR merge publishes).
