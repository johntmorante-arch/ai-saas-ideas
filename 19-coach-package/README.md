# 19-coach-package

Splits a coaching package charge and keep amount.

## Sample output

```
Charge $450, keep $330
```

## Run locally

```bash
cd 19-coach-package
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
