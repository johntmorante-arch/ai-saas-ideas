# 13-sitter-quote

Totals a pet sitting quote.

## Sample output

```
Total: $250
```

## Run locally

```bash
cd 13-sitter-quote
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
