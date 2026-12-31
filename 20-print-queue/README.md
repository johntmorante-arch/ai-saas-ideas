# 20-print-queue

Quotes a print job.

## Sample output

```
Quote: $15.40
```

## Run locally

```bash
cd 20-print-queue
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
