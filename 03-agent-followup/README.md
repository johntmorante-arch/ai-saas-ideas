# 03-agent-followup

Writes a follow-up message for a sales agent.

## Sample output

```
Hi Sam, thanks for touring 12 Oak St.
```

## Run locally

```bash
cd 03-agent-followup
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
