# 06-mower-route

Plans a mowing route and time budget.

## Sample output

```
6.4 h planned, 1.6 h spare
```

## Run locally

```bash
cd 06-mower-route
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
