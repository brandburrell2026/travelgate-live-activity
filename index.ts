// Stub entry — the actual native module is registered automatically by
// `expo-module.config.json` after `npx expo prebuild` and pod install.
//
// We intentionally do not call `requireNativeModule` here; consumers go
// through `services/liveActivityService.ts` which uses
// `requireOptionalNativeModule` so the app keeps working in Expo Go and on
// non-iOS platforms.
export {};
