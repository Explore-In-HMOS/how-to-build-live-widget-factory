> **Note:** To access all shared projects, get information about environment setup, and view other guides, please visit [Explore-In-HMOS Index](https://github.com/Explore-In-HMOS/hmos-index).
>
> **Catalog:** See this project with related samples on the [catalog website](https://explore-in-hmos.github.io/projects/how-to-build-live-widget-factory/), or [browse all samples](https://explore-in-hmos.github.io/). New here? Read the [introduction article](https://medium.com/huawei-developers/600-open-source-samples-for-building-harmonyos-apps-24bbb370caf6).

# How to Build Live  Widget Factory

A wearable weather widget with full lifecycle management, live interactive overlay, and city-picker edit flow for HarmonyOS watches. The app displays real-time mock weather data via a static widget, supports an interactive live form overlay, and allows city selection through a two-level edit flow — all built with FormKit and ArkTS.

# Preview

<div>
  <img src="screenshots/ss1.png" width="24%">
  <img src="screenshots/ss2.png" width="24%">
  <img src="screenshots/ss3.png" width="24%">
  <img src="screenshots/ss4.png" width="24%">
</div>

# Use Cases

- **Widget Lifecycle Management** — Handle the full widget lifecycle (`onAddForm`, `onUpdateForm`, `onFormEvent`, `onRemoveForm`) inside `EntryFormAbility`, persist widget instance IDs with `Preferences`, and push weather updates to all active instances via `formProvider.updateForm`.
- **Dimension-Aware Widget UI** — Render different layouts based on the widget slot size: small slots (1×1, 1×2, 2×2) show temperature only; larger slots show the full city, temperature, condition, humidity, and last-updated time.
- **App → Widget Data Flow** — Push city weather data from the main app to all widget instances simultaneously using `formProvider.updateForm` with `formBindingData.createFormBindingData`, keeping every watch face widget in sync.
- **Widget Edit Flow (Two Levels)** — Handle the level-1 edit page inside `FormEditExtensionAbility` via `UIExtensionContentSession`, bridge communication to the page through `ExtensionEvent`, and launch the level-2 city picker via `FormEditExtensionContext.startSecondPage`.
- **Live Interactive Widget** — Render an interactive overlay on the watch face using `LiveFormExtensionAbility` and `UIExtensionContentSession`, and navigate to the main app directly from the widget via `startAbilityByLiveForm`.
- **Widget Manager Integration** — Open the system Widget Manager from within the app using `formProvider.openFormManager` so users can add the weather widget to their watch face without leaving the app.
- **postCardAction Router & Message Events** — Send `router` events from the widget body tap to launch `EntryAbility`, and send `message` events from the refresh button to trigger `onFormEvent` for a city data refresh.

# Technology

## Stack

- **Languages**: ArkTS
- **Frameworks**: HarmonyOS SDK (API 20+)
- **Tools**: DevEco Studio 6.0+
- **Libraries & Kits**:
    - `@kit.FormKit`
    - `@kit.AbilityKit`
    - `@kit.ArkUI`
    - `@kit.ArkData`
    - `@kit.PerformanceAnalysisKit`
    - `@kit.BasicServicesKit`

## Required Permissions
- `ohos.permission.KEEP_BACKGROUND_RUNNING`

**Target APIs**

| Module | API Used |
|---|---|
| **formProvider** | `formProvider.updateForm()` |
| **formProvider** | `formProvider.openFormManager()` |
| **formBindingData** | `formBindingData.createFormBindingData()` |
| **FormExtensionAbility** | `onAddForm()` / `onUpdateForm()` / `onFormEvent()` / `onRemoveForm()` |
| **FormExtensionAbility** | `onCastToNormalForm()` / `onChangeFormVisibility()` / `onAcquireFormState()` |
| **FormEditExtensionAbility** | `onSessionCreate()` / `onSessionDestroy()` |
| **FormEditExtensionContext** | `context.startSecondPage()` |
| **LiveFormExtensionAbility** | `onLiveFormCreate()` / `onLiveFormDestroy()` |
| **LiveFormExtensionContext** | `context.startAbilityByLiveForm()` |
| **UIExtensionContentSession** | `session.loadContent()` / `session.terminateSelf()` |
| **formInfo** | `FormParam.IDENTITY_KEY` / `FormParam.NAME_KEY` / `FormState.READY` / `Rect` |
| **UIAbility** | `onCreate()` / `onNewWant()` / `onWindowStageCreate()` |
| **preferences** | `getPreferencesSync()` / `putSync()` / `deleteSync()` / `flushSync()` |
| **postCardAction** | `action: 'router'` / `action: 'message'` |
| **AppStorage** | `AppStorage.setOrCreate()` / `AppStorage.get()` |
| **LocalStorage** | `storage.setOrCreate()` / `storage.get()` |
| **hilog** | `hilog.info()` / `hilog.error()` |

# Directory Structure

```
entry/src/main/
├── ets/
│   ├── entryability/
│   │   └── EntryAbility.ets                  // UIAbility entry point; handles widget router events
│   ├── entrybackupability/
│   │   └── EntryBackupAbility.ets             // Backup ability
│   ├── entryformability/
│   │   └── EntryFormAbility.ets              // Widget lifecycle: add, update, event, remove
│   ├── entryformeditability/
│   │   └── EntryFormEditAbility.ets          // Level-1 widget edit session handler
│   ├── formeditsecpageability/
│   │   └── FormEditSecPageAbility.ets        // Level-2 city picker UIAbility
│   ├── liveformability/
│   │   └── LiveFormExtAbility.ets            // Live interactive widget extension
│   ├── model/
│   │   ├── WeatherData.ets                   // Weather data interface, mock data, helpers
│   │   └── ExtensionEvent.ets                // Bridge between FormEditAbility and Extension page
│   ├── pages/
│   │   ├── Index.ets                         // Main app UI: city selector and widget controls
│   │   ├── CityPicker.ets                    // Level-2 city selection page
│   │   └── Extension.ets                     // Level-1 widget edit page
│   ├── util/
│   │   └── WidgetIdPrefs.ets                 // Preferences wrapper for persisting widget formIds
│   └── widget/
│       └── pages/
│           ├── WeatherCard.ets               // Static widget UI (dimension-aware)
│           ├── LiveWeatherPage.ets           // Live widget interactive overlay
│           └── WidgetCard.ets                // Default widget card
└── resources/
    └── base/
        ├── element/
        │   ├── color.json                    // All color token definitions
        │   └── string.json                   // All string definitions
        └── profile/
            ├── form_config.json              // Widget configuration (dimensions, update policy)
            └── main_pages.json               // Page routing
```

# Constraints and Restrictions

## Supported Devices

- Huawei Watch 5

# License

**How to Build Live Widget Factory** is distributed under the terms of the MIT License.
See the [LICENSE](./LICENSE) for more information.
