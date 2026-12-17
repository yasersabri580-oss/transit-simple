# Transit Simple — TS-P01

Static HTML/CSS/ES modules, no runtime dependencies. Run from repository root:
```sh
python3 -m http.server 8000 --directory prototype
node --test prototype/tests/core.test.mjs
```
Open http://localhost:8000/ (not file://). Hash routes work on refresh.

Vercel: import yasersabri580-oss/transit-simple, production branch main, Root Directory prototype, Framework Preset Other, Build Command disabled, Output Directory "." (static root), Install Command disabled, no environment variables. Deployment requires owner connection to Vercel.

GitHub Pages alternative: Settings > Pages > Deploy from a branch > main > / (root) > Save. Open the project's /prototype/ URL. Only use fictional demo information: Pages may be public.

Only company information and preferences are editable in P01. Other routes explicitly identify their pending implementation; no finance engine or real document generation yet. Dashboard zero values are demonstration values, not calculated balances. All data is browser-local; no sync or backup, no guarantee of offline reload. Logo must be PNG/JPEG/WebP up to 2 MB. Browser storage quota may be lower. Use only fictional information in this prototype.

Money is represented by integer minor-unit strings in JSON and BigInt for calculations: AFN/IRT scale 0, USD/EUR scale 2. All fourteen logical collections use one atomic versioned snapshot; preferences use a separate key. Future tasks must implement the domain logic and validation without bypassing active-record selectors.
