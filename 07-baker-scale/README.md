# 07-baker-scale

Scales recipe ingredient quantities.

## Sample output

```
Flour 1050 g, sugar 700 g
```

## Run locally

```bash
cd 07-baker-scale
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
