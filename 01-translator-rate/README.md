# 01-translator-rate

Formats a price input into a quote string.

## Sample output

```
Quote: $450.00
```

## Run locally

```bash
cd 01-translator-rate
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
