# PromptDeck

A small Rails app to store, search, and discuss AI prompts. Built as a learning project to practice modern Rails patterns end-to-end.

> **Status:** v1 — single shared prompt library with real-time comments. Multi-team support, versioning, and a Claude API integration are on the roadmap for v2.

## What it does

- Sign up / log in with email + password
- Browse all prompts in the library
- Create a prompt with a title, body (markdown), and tags
- Search prompts by keyword (Postgres full-text)
- Open a prompt and discuss it — comments stream live via ActionCable
- A background job (Sidekiq) computes word/char counts asynchronously after each save
- **Test a prompt against Claude** — fires a Sidekiq job that calls the Anthropic API and streams the response back to the browser via Turbo

## Stack

| Layer | Choice |
|---|---|
| Ruby / Rails | Ruby 3.3, Rails 7.1 |
| Database | PostgreSQL 16 (full-text search via `pg_search`) |
| Cache / queue / cable | Redis 7 |
| Background jobs | Sidekiq |
| Authentication | Devise |
| Frontend | Hotwire (Turbo + Stimulus) — no SPA |
| Styling | Tailwind via `tailwindcss-rails` |
| Real-time | ActionCable (Redis adapter) |
| Local dev | Docker Compose (web + sidekiq + postgres + redis) |
| CI | GitHub Actions (boot smoke-check) |

## Quickstart

### With Docker (recommended)

```bash
git clone https://github.com/<your-username>/promptdeck.git
cd promptdeck
cp .env.example .env
docker compose up --build
```

App on http://localhost:3000. Sidekiq dashboard at http://localhost:3000/sidekiq.

### Without Docker

```bash
brew install postgresql@16 redis
bundle install
bin/rails db:setup
bin/rails s              # web on :3000
bundle exec sidekiq      # in another terminal
```

A demo user is seeded:

| Email | Password |
|---|---|
| `demo@promptdeck.dev` | `password123` |

## Architecture notes

### Service objects

Non-trivial mutations live in `app/services/` rather than controllers or models. Controllers parse params, call a service, render. Models stay as data + scopes.

```ruby
def create
  result = Prompts::Create.new(author: current_user, params: prompt_params).call
  if result.success?
    redirect_to result.prompt, notice: "Prompt saved."
  else
    @prompt = result.prompt
    render :new, status: :unprocessable_entity
  end
end
```

### Search

`pg_search` configures a `tsvector`-backed search across `title` and `body`. The `Prompts::Search` service handles ranking + tag filtering so the controller stays thin.

### Real-time comments

When a comment is created, the `CommentsChannel` broadcasts a Turbo Stream frame to all subscribers of that prompt's channel. The browser appends it without a refresh, no manual JS state.

### Background work

`PromptIndexerJob` runs after every prompt save (`after_commit`). It computes derived fields (word count, char count) and persists them. A trivial example, but it shows the wiring of Active Job → Sidekiq → Redis.

### Claude API integration

`POST /prompts/:id/test_runs` creates a `PromptTestRun` record and enqueues `RunPromptTestJob`. The job calls the Anthropic Messages API via a thin `Claude::TestPrompt` service object (Net::HTTP only — no third-party gem) and broadcasts the result back to the browser via `Turbo::StreamsChannel`. State transitions (`pending → running → completed | failed`) are reflected in the UI in real time.

If `ANTHROPIC_API_KEY` is unset, the service returns a friendly error instead of calling the API — so the feature is testable end-to-end without a key.

## Roadmap (v2)

- [ ] RSpec test suite (model + service + request specs)
- [ ] Teams + memberships (multi-tenant)
- [ ] Prompt versioning with diff view
- [x] "Test with Claude" — calls the Anthropic API
- [ ] Weekly digest job (scheduled via sidekiq-cron)
- [ ] Tag autocomplete
- [ ] Streaming Claude responses (server-sent events)

## License

MIT.
