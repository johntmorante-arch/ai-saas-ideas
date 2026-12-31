# 15-cleaner-bid

Produces a cleaning service bid.

## Sample output

```
Bid: $160
```

## Run locally

```bash
cd 15-cleaner-bid
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
