# 02-brew-stock

Estimates how many weeks pale malt stock will last.

## Sample output

```
Pale malt: 1.8 weeks left
```

## Run locally

```bash
cd 02-brew-stock
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
