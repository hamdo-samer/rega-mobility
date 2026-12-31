# REGA Mobility

**Flutter · Firebase · TypeScript** &nbsp; | &nbsp; [العربية](README.ar.md) · [Setup](docs/SETUP.md) · [Editions](editions/README.md)

A ride request starts on a passenger’s map. A driver receives the trip, and an operator can follow the service through a web dashboard. This repository brings those three views together and preserves the separate dispatch prototypes.

## Explore the platform

| Component | What to look for |
| --- | --- |
| [Rider](platform/rider_app/lib) | Destination search, map state and trip requests |
| [Driver](platform/driver_app/lib) | Driver availability, trip updates and account screens |
| [Admin web](platform/admin_web/lib) | Operations, ride data and administration |
| [Cloud Functions](platform/functions/src/index.ts) | Server-side decisions and commission processing |
| [Shared Dart package](platform/packages/rega_core) | Shared data types used across the apps |

The primary codebase lives in [platform](platform). [Earlier editions](editions) show a rider and driver pair, a separate rider iteration and a dispatch model with a dedicated office application.

## Quick check

Use Node.js 20 and npm in the functions directory.

```sh
cd platform/functions
npm ci --ignore-scripts
npm run lint
```

For Flutter, start with the [configuration guide](docs/SETUP.md). Supply your own Firebase and map settings. The public copy uses placeholders and excludes deployment credentials and signed binaries.

## Validation

The main backend passed its TypeScript check. The Dart files across the editions passed syntax parsing and relative import checks. Device builds, payment behavior and live dispatch have not been validated for this public snapshot.
