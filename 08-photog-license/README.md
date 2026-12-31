# 08-photog-license

Quotes a photography license fee.

## Sample output

```
License quote: $1800
```

## Run locally

```bash
cd 08-photog-license
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
