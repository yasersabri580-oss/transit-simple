# Transit Simple — TS-P03

Static HTML/CSS/ES modules, no runtime dependencies. Run from repository root:
```sh
python3 -m http.server 8000 --directory prototype
node --test prototype/tests/*.test.mjs
```
Open http://localhost:8000/ (not file://). Hash routes work on refresh.

Vercel: import yasersabri580-oss/transit-simple, production branch main, Root Directory prototype, Framework Preset Other, Build Command disabled, Output Directory "." (static root), Install Command disabled, no environment variables. Deployment requires owner connection to Vercel.

GitHub Pages alternative: Settings > Pages > Deploy from a branch > main > / (root) > Save. Open the project's /prototype/ URL. Only use fictional demo information: Pages may be public.

Company, persons, receipts, payments, four cashboxes, incomes and expenses are editable. Dashboard balances are calculated from active records. Vehicles, direct expenses and independent waybills are editable. Border cargo and reports remain explicit placeholders. Documents are interactive previews only, not production printing. All data is browser-local; no sync or backup, no guarantee of offline reload. Logo must be PNG/JPEG/WebP up to 2 MB. Browser storage quota may be lower. Use only fictional information in this prototype.

Money is represented by integer minor-unit strings in JSON and BigInt for calculations: AFN/IRT scale 0, USD/EUR scale 2. All fourteen logical collections use one atomic versioned snapshot; preferences use a separate key. Financial logic uses a common ledger with stable registration order, active revisions and tenant-scoped ownership. Category defaults are added idempotently to existing snapshots without clearing preferences or company data.

Waybill weights are entered directly in metric tons, stored as integer millionths of a ton (one gram), and quantities as integer millionths of the selected unit. Input beyond six fractional digits is rejected unless the excess digits are zero. Rate is in currency minor units per ton; final freight is rounded half-up once to currency minor units. Waybill headers and cargo rows are saved in one snapshot; logical ID remains stable across revisions. Deleted drivers and owners remain historical references, not owners of those documents. No financial entries are created by waybills.

## TS-P05 reports
Reports are read-only views over the existing active selectors: person statement, currency cashbox, categorized income/expenses, direct expense scopes, goods as of an optional end date, movements and saved document previews. Use Reports, select type and relevant filters; the report totals describe the date/category/reference scope, while search narrows visible rows. Open the original dossier to edit or delete. LocalStorage is device/browser-specific; no backup/sync, actual printing or V5 engine. Vercel: root prototype, Other, no build command. No currency conversion.
