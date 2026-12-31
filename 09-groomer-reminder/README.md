# 09-groomer-reminder

Writes a pet grooming reminder.

## Sample output

```
Hi Jo, it has been 7 weeks since Biscuit
```

## Run locally

```bash
cd 09-groomer-reminder
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
