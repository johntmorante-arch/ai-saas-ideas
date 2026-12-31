# 05-tutor-invoice

Generates a tutoring invoice note.

## Sample output

```
Lee family: 4 lessons x $45 = $180
```

## Run locally

```bash
cd 05-tutor-invoice
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
