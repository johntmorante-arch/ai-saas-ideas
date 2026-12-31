# 10-market-break

Computes units needed to break even.

## Sample output

```
Sell 13 units to break even
```

## Run locally

```bash
cd 10-market-break
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
