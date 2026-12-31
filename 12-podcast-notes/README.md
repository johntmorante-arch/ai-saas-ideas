# 12-podcast-notes

Formats podcast episode notes.

## Sample output

```
Episode 1 with Ana - soil, seeds, frost
```

## Run locally

```bash
cd 12-podcast-notes
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
