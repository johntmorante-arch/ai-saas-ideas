# 16-beekeeper-feed

Calculates syrup and sugar for bee feed.

## Sample output

```
20 L syrup, about 17.8 kg sugar
```

## Run locally

```bash
cd 16-beekeeper-feed
npm install
node server.js
```

The server listens on PORT (default 3000) and exposes `POST /run`.
The JSON body fields are defined in that kit's `server.js`.

## Verify

From the repo root run `node smoke-test.js`. All 20 kits should pass.
