# Rails Assignment - Splitwise

## Setup
- Clone the repository in your local machine.
- `config/database.yml` is committed (uses local peer auth in development and `DATABASE_URL` in production).
- Run `bundle install` and `yarn install`.
- Compile packs with `NODE_OPTIONS=--openssl-legacy-provider ./bin/webpack` (needed on Node 17+).
- Run `rails db:setup`, this will also seed data in the `User` model.
- Demo login: `demo@example.com` / `password`
- Run `rails s` to start the server and `rails c` for rails console

## Requirements

- Ruby - 3.3.10
- Rails - 8.1.2
- Git (configured with your Github account)
- Node - 12.13.1


## Things available in the repo
- Webpacker configured and following packages are added and working.
  - Jquery
  - Bootstrap
  - Jgrowl
- Devise installed and `User` model is added. Sign in and Sign up pages have been setup.
- Routes and layouts for following page have been added.
  - Dashboard - This will be the root page.
  - Friend page - `/people/:id`


## Submission
- Make the improvements as specified in your technical assignment task.
- Commit all changes to the single PR.
- Deploy your app to Heroku or any other platform.
- Send us the link of the dpeloyed application and your PR.

## Railway deploy
- Deploy the `feature/splitwise-expenses` branch (not empty `main`).
- Add a Postgres plugin and set:
  - `SECRET_KEY_BASE` (e.g. `rails secret`)
  - `RAILS_ENV=production`
  - `RAILS_SERVE_STATIC_FILES=true`
- Do **not** set `NODE_OPTIONS` in the Railway dashboard — Node 22 rejects
  `--openssl-legacy-provider` during `mise install`. It is applied only in the
  asset precompile step via `nixpacks.toml`.
- Runtime is pinned in `mise.toml` (`ruby 3.3.10`, `node 20.x`, `yarn 1.22`).


## Contact us
If you need any help regarding this assignment or want to join [Commutatus](https://www.commutatus.com/), drop us an email at work@commutatus.com
