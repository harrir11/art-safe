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

## Tests

    bin/rails test
