# 11-wedding-timeline

Builds a wedding day timeline.

## Sample output

```
Start arranging by 8:00, leave by 13:00
```

## Run locally

```bash
cd 11-wedding-timeline
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
