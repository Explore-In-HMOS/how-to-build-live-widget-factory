# How to Build Live Widget Factory

HarmonyOS smart watch codelab for Form Kit: a weather widget with mock data for a few cities (default Istanbul). It covers the full widget lifecycle in a `FormExtensionAbility`, a dimension-aware card (temperature only on small slots, full details on larger ones), app-to-widget sync of every stored widget id, a two-level edit flow (`formEdit` extension plus a second-page city picker ability), a live interactive overlay that can open the app with `startAbilityByLiveForm`, and a button that opens the system Widget Manager. Part of the [Explore-In-HMOS sample catalog](https://github.com/Explore-In-HMOS/hmos-index).

## Project

| | |
|---|---|
| Platform | Smart wearable (HarmonyOS watch), `deviceTypes: ["wearable"]` |
| Language | ArkTS with ArkUI, Stage model; ArkTS widget (`uiSyntax: "arkts"`) |
| SDK | HarmonyOS 5.1.0(18), target and compatible (`build-profile.json5`); hvigor model 5.1.0. The README says API 20+ |
| Kits | Form Kit (`formProvider`, `formBindingData`, `formInfo`, `LiveFormExtensionAbility`, `FormEditExtensionAbility`), Ability Kit, ArkData (`preferences`), ArkUI, Basic Services Kit, Performance Analysis Kit |
| Permissions | `ohos.permission.KEEP_BACKGROUND_RUNNING` (declared; no background task code) |
| Tested on | Huawei Watch 5 |

## Layout

| Path | Role |
|---|---|
| `entry/src/main/ets/pages/Index.ets` | City selector, "sync widgets" (`updateForm` to all ids), open Widget Manager, refresh count |
| `entry/src/main/ets/entryformability/EntryFormAbility.ets` | `onAddForm`, `onUpdateForm`, `onFormEvent` (`changeCity` message), `onRemoveForm`, visibility and state callbacks |
| `entry/src/main/ets/entryformeditability/EntryFormEditAbility.ets` | Level-1 edit session, loads `pages/Extension`, `startSecondPage` |
| `entry/src/main/ets/formeditsecpageability/FormEditSecPageAbility.ets`, `pages/CityPicker.ets` | Level-2 city picker |
| `entry/src/main/ets/pages/Extension.ets`, `model/ExtensionEvent.ets` | Level-1 edit page and its bridge to the ability |
| `entry/src/main/ets/liveformability/LiveFormExtAbility.ets` | Live form extension (`type: "liveViewLockScreen"`), loads `widget/pages/LiveWeatherPage` |
| `entry/src/main/ets/widget/pages/WeatherCard.ets` | The registered widget (`form_config.json`); `postCardAction` `router` on tap, `message` on refresh |
| `entry/src/main/ets/widget/pages/WidgetCard.ets` | Template card, not registered in `form_config.json` |
| `entry/src/main/ets/model/WeatherData.ets` | `CITY_WEATHER` mock table, `getWeatherData`, `weatherToRecord` |
| `entry/src/main/ets/util/WidgetIdPrefs.ets` | Preferences store of active form ids |
| `entry/src/main/resources/base/profile/form_config.json` | `WeatherWidget`: default `2*3`, 8 dimensions, circle and rect shapes, `formConfigAbility: ability://EntryFormEditAbility` |

## How the widget gets data

- Every `onAddForm` stores the form id in preferences and `onRemoveForm` deletes it; the app and `onFormEvent` iterate those ids for `formProvider.updateForm`.
- Bound keys come from `weatherToRecord`; keep them equal to the `@LocalStorageProp` names in `WeatherCard.ets`.
- Widget router events reach `EntryAbility` (`onCreate`/`onNewWant`) as want parameters.

## Build and run

1. Open the repository root in DevEco Studio matching the SDK (5.1.0 or later); the first sync runs `ohpm install`.
2. Signing: `signingConfigs` in `build-profile.json5` is empty on purpose. Use File > Project Structure > Signing Configs > Automatically generate signature, or a manual profile with the watch UDID.
3. Build: Build > Build Hap(s), or `hvigorw assembleHap --mode module -p product=default` with the DevEco command line tools.
4. Run on a watch, then add the widget from the Widget Manager. Device setup: [Run on a Smart Wearable](https://github.com/Explore-In-HMOS/hmos-index/blob/main/docs/GETTING_STARTED.md#5-run-on-a-smart-wearable).

## Conventions

- Write "HarmonyOS", never "HarmonyOS NEXT" or "Harmony OS", in code, strings and docs.
- The first line of `README.md` is the catalog index note; keep it first. README titles use "How To ..." with every word capitalized.
- Never commit signing material (`*.p12`, `*.cer`, `*.p7b`).
- License: MIT, `Copyright (c) <year> Explore-In-HMOS`.
