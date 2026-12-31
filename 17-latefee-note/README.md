# 17-latefee-note

Drafts an overdue invoice reminder.

## Sample output

```
Hi Acme, invoice A-17 is 14 days overdue
```

## Run locally

```bash
cd 17-latefee-note
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
