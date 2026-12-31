# ai-saas-ideas - 20 Micro-SaaS Starter Kits

Small self-contained Node.js apps built with Express and better-sqlite3.
Every folder is its own runnable kit exposing a single `POST /run` endpoint.

## How to buy

- **Any 3 kits - $97** (buyer picks any three from the list below)
- **Full bundle, all 20 - $399**

## The 20 kits

| Kit | What it does | README |
| --- | ------------ | ------ |
| `01-translator-rate` | Formats a price input into a quote string. | [README](01-translator-rate/README.md) |
| `02-brew-stock` | Estimates how many weeks pale malt stock will last. | [README](02-brew-stock/README.md) |
| `03-agent-followup` | Writes a follow-up message for a sales agent. | [README](03-agent-followup/README.md) |
| `04-potter-cost` | Computes a price from pottery cost inputs. | [README](04-potter-cost/README.md) |
| `05-tutor-invoice` | Generates a tutoring invoice note. | [README](05-tutor-invoice/README.md) |
| `06-mower-route` | Plans a mowing route and time budget. | [README](06-mower-route/README.md) |
| `07-baker-scale` | Scales recipe ingredient quantities. | [README](07-baker-scale/README.md) |
| `08-photog-license` | Quotes a photography license fee. | [README](08-photog-license/README.md) |
| `09-groomer-reminder` | Writes a pet grooming reminder. | [README](09-groomer-reminder/README.md) |
| `10-market-break` | Computes units needed to break even. | [README](10-market-break/README.md) |
| `11-wedding-timeline` | Builds a wedding day timeline. | [README](11-wedding-timeline/README.md) |
| `12-podcast-notes` | Formats podcast episode notes. | [README](12-podcast-notes/README.md) |
| `13-sitter-quote` | Totals a pet sitting quote. | [README](13-sitter-quote/README.md) |
| `14-quilt-yardage` | Calculates quilt panels and fabric yardage. | [README](14-quilt-yardage/README.md) |
| `15-cleaner-bid` | Produces a cleaning service bid. | [README](15-cleaner-bid/README.md) |
| `16-beekeeper-feed` | Calculates syrup and sugar for bee feed. | [README](16-beekeeper-feed/README.md) |
| `17-latefee-note` | Drafts an overdue invoice reminder. | [README](17-latefee-note/README.md) |
| `18-food-truck-prep` | Computes prep weight for a food truck order. | [README](18-food-truck-prep/README.md) |
| `19-coach-package` | Splits a coaching package charge and keep amount. | [README](19-coach-package/README.md) |
| `20-print-queue` | Quotes a print job. | [README](20-print-queue/README.md) |

## Run any kit

```bash
cd <kit-folder>
npm install
node server.js
```

Then POST to `http://localhost:3000/run` using the JSON fields defined in that kit's `server.js`.

## Verify everything

From the repo root run `node smoke-test.js`. All 20 kits should pass.
