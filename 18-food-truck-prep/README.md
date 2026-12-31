# 18-food-truck-prep

Computes prep weight for a food truck order.

## Sample output

```
Prep 7.9 kg
```

## Run locally

```bash
cd 18-food-truck-prep
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
