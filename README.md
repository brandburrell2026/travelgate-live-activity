# travelgate-live-activity

Expo native module that drives **ActivityKit** Live Activities and writes the shared **App Group** snapshot consumed by the WidgetKit extension in `targets/widget/`.

## Layout

| Path | Role |
|------|------|
| `expo-module.config.json` | Registers `TravelGateLiveActivityModule` on iOS |
| `ios/TravelGateLiveActivityModule.swift` | `startActivity`, `updateActivity`, `endActivity`, `syncWidget`, `getPushToken` |
| `ios/SharedTypes.swift`, `ios/LiveActivityAttributes.swift` | Codable snapshot + ActivityKit attributes (duplicated in `targets/widget/` for the extension target) |
| `index.ts` | Intentional stub — JS uses `services/liveActivityService.ts` |

## App integration

The TravelGate app depends on this package via:

```json
"travelgate-live-activity": "file:./modules/live-activity"
```

After changing Swift, run:

```bash
pnpm --filter @workspace/travelgate exec expo prebuild -p ios --clean
```

## GitHub

Optional standalone repo: `brandburrell2026/travelgate-live-activity` (widget Swift stays in the main app repo under `targets/widget/`).
