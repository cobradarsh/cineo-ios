# Cineo

A personal companion app for a **Mahindra XEV 9e Cineluxe** (Satin White, KA05 NR 1440).
Cinematic‑dark SwiftUI cockpit for iPhone, installable on iOS 16.5 via **TrollStore**.

*Crafted by Adarsh.*

## What it is — and isn't

Cineo is a **local** companion, not a clone of Mahindra's Me4U. It does **not** hold
Mahindra's private API credentials, so it can't pull live telemetry or command the car
from their cloud. Instead it gives you a far nicer cockpit around a **last‑known /
tap‑to‑update** state, with genuinely useful offline tools — and hands off to the official
Me4U app for any real remote command.

Everything is stored on your phone (`Documents/aether_state.json`). No account, no network.

## Sections

- **Home** — Satin White hero, live charge ring, range, quick stats, at‑a‑glance alerts.
- **Charge** — AC (11.2 kW) / DC time & cost, range‑by‑%, battery‑care tips.
- **Trips** — log drives, Wh/km, ₹ saved vs petrol, eco‑score.
- **Health** — tyre‑pressure log, service schedule, document vault with expiry alerts.
- **Remote** — honest control panel (drives your saved state/scene) + "Open Me4U" handoff.
- **About** — full Cineluxe spec sheet, editable tariffs/placard, your creator credit.

## Build

No local toolchain needed — GitHub Actions (`macos-15-intel`) compiles it:

- Push to `main` → `.github/workflows/build.yml` runs `build.sh`, produces **`Cineo.ipa`**
  (artifact `Cineo`) and **simulator screenshots** (artifact `screenshots`).
- Install over SSH: `bash tools/phone.sh install <Cineo.ipa>` (TrollStore helper).

`build.sh` compiles `App/Sources/*.swift` with `swiftc` for `arm64‑apple‑ios16.0`,
compiles the icon with `actool`, bundles the Oxanium fonts + car render, and ad‑hoc signs
with `App/app.entitlements` (TrollStore keeps the entitlements).

## Credits

- Typeface: **Oxanium** (SIL OFL) — the same sharp numerals the car's UI uses.
- Car render: Mahindra marketing image, used here for one owner's personal app.
