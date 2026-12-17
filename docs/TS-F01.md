# TS-F01 — Flutter mobile foundation — source import checkpoint (INCOMPLETE)

Source: yasersabri580-oss/Transity, codex/transity-desktop-responsive, commit 42e85324095cb8520852b8208d784524dda65516. Destination: transit-simple only. Prototype remains intact. Source files are imported for reuse, not yet connected to a Flutter entry point. Do not treat this checkpoint as a buildable application.

Owner's new instructions supersede the prototype-only phase and desktop scope: Flutter mobile only, retain original UI components/theme/form designs, reuse approved prototype Home and person-card design. The original repository is read-only. Existing AGENTS.md domain rules remain applicable except explicit new owner decisions.

## Imported
- Complete lib/core/widgets (46 files) and lib/core/shared/widgets (2 files), complete lib/theme_builder (10 files).
- Multi-calendar date picker and helpers, tenant calendar, formatter and number-display preferences.
- Original party, vehicle and driver forms, login, recovery and login scene.
- V5 document schema/codec/output contract subset; original document rendering widgets already included in core/widgets. Not the complete engine.
- Original party preferences source as reference, not a complete transaction title setting.

## Remaining acceptance work (do not mark TS-F01 complete)
1. Scaffold Flutter Android/mobile application, preserve prototype and its CI. Port all transitive imports, fonts/assets with licenses, package versions and local dependencies needed by retained components; remove desktop-only, old business services, role/permission/branch access dependencies. No original server credentials, API URLs or old database reuse.
2. Wire original theme and forms (party, vehicle, driver) to Transit Simple Drift/Cubit/repositories; retain their design, not old required business fields or restrictions. Driver is a person, not a separate mandatory business entity. Date selection and date display use solar Hijri, Gregorian and lunar Hijri; persisted preference. Number formats: configurable grouping/decimal separators, input as-you-type, normalize Persian/Arabic digits, no ambiguous equal separators, retain exact money arithmetic. Default 125,500 and 2,500.75.
3. Reuse original bottom navigation widget. Five destinations exactly: خانه، اشخاص، برنامه‌ها، بارهای ورودی، گزارش. Home and party list/card design from prototype. Compact search and filter UI; programs tab only shell in this task; no trip/state-machine introduction. Other tabs may be honest placeholders until implementation. Mobile only.
4. Settings: only Dari and Pashto (RTL); calendar, number display/input preferences and transaction titles. Default display titles طلب and گرفت, keep canonical receive/payment and correct signs per AGENTS.md; verify mapping against source/prototype before binding. UI term بالانس مشتری. No new financial operation types.
5. Reuse login/recovery UI. Adapt the original Users table, omit roles, permissions, role/status-based access restrictions and old authorization sync. Keep tenant separation and authentication. Every authenticated user has equal business access within its own tenant. Do not store plaintext passwords, create fake recovery or connect to original production service. Auth service/recovery integration must be explicit and tested; separate backend work if required.
6. Finish exact existing schema V5 runtime, PDF, print/preview and template installation/storage adapter; no designer UI, no competing engine. Rebind using Simple data only. Do not carry irrelevant old domain modules, AI or permissions.
7. Update AGENTS.md and ROADMAP.md for explicit phase transition and settings exceptions, preserve domain rules. Run flutter pub get, gen-l10n, build_runner as required, flutter analyze and flutter test; no heavy CI build. Verify RTL, date/number input, nav, source forms, role-free auth and V5 real preview. Commit completed feature to main only after validation. Do not modify the original repo.

## Checkpoint limitation
The current environment has no Flutter/Dart SDK, no direct GitHub clone connectivity, and connector calls are bounded. The source import is incomplete; old imports remain; no Flutter execution or tests have been run. No claims of working login, data persistence, navigation or printing.
