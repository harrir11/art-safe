# Art Safe

A test site for anti-AI protection tools covering text, images, personal data, and audio.
Edit the tools and their descriptions in `app/models/protection_tool.rb`.

## Setup

Requires Ruby 3.3.6 (set in `.ruby-version`).

    bin/setup --skip-server
    bin/rails server

Then open http://localhost:3000.

## AI test panel

Uploads are sent to Claude (`app/models/ai_test.rb`) and are not saved by this app. It needs credentials:

    ant auth login   # or set ANTHROPIC_API_KEY, ant CLI: https://platform.claude.com/docs/en/cli-sdks-libraries/cli/quickstart

Each test is billed to that account. Set a spend limit in the Claude Console before making the site public.

## Deploy to Vercel

`Dockerfile.vercel` runs the app on Vercel's Container Runtime (beta). From this folder:

    npm install -g vercel
    vercel link
    vercel env add SECRET_KEY_BASE --environment production     # paste the output of: bin/rails secret
    vercel env add ANTHROPIC_API_KEY --environment production   # an API key from the Claude Console
    vercel --prod

Vercel doesn't keep files the app writes, so SQLite won't work there. The app stores nothing today;
use a hosted database before adding any data.

## Tests

    bin/rails test
