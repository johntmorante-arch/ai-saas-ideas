# 14-quilt-yardage

Calculates quilt panels and fabric yardage.

## Sample output

```
2 panels, 4.44 yards
```

## Run locally

```bash
cd 14-quilt-yardage
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
