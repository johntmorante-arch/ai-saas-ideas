# 04-potter-cost

Computes a price from pottery cost inputs.

## Sample output

```
Price: $50.40
```

## Run locally

```bash
cd 04-potter-cost
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
