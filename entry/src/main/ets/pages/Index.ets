import { formProvider, formBindingData } from '@kit.FormKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { Want, common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { promptAction } from '@kit.ArkUI';
import WidgetIdPrefs from '../util/WidgetIdPrefs';
import { getWeatherData, WeatherData, DEFAULT_CITY, weatherToRecord } from '../model/WeatherData';

const TAG: string = 'Index';
const DOMAIN: number = 0xFF00;
const CITIES_LIST: string[] = ['Istanbul', 'London', 'Tokyo', 'New York'];

function cityLabel(city: string): Resource {
  if (city === 'Istanbul') {
    return $r('app.string.city_istanbul');
  }
  if (city === 'London') {
    return $r('app.string.city_london');
  }
  if (city === 'Tokyo') {
    return $r('app.string.city_tokyo');
  }
  return $r('app.string.city_newyork');
}

@Entry
@Component
struct Index {
  @State selectedCity: string = DEFAULT_CITY;
  @State weatherInfo: string = '';
  @State widgetCount: number = 0;
  private context: common.UIAbilityContext | undefined = undefined;

  aboutToAppear(): void {
    this.context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    this.refreshWidgetCount();
    this.updateWeatherInfo(this.selectedCity);
  }

  private refreshWidgetCount(): void {
    if (!this.context) {
      return;
    }
    const ids = WidgetIdPrefs.getFormIds(this.context);
    this.widgetCount = ids.length;
    hilog.info(DOMAIN, TAG, `[refreshWidgetCount] ${this.widgetCount} widget(s) active`);
  }

  private updateWeatherInfo(city: string): void {
    const data: WeatherData = getWeatherData(city);
    this.weatherInfo = `${data.temp} · ${data.condition} · 💧${data.humidity}`;
  }

  private openWidgetManager(): void {
    if (!this.context) {
      hilog.error(DOMAIN, TAG, '[openWidgetManager] context is undefined');
      return;
    }
    const bundleName: string = this.context.applicationInfo.name;
    const want: Want = {
      bundleName: bundleName,
      abilityName: 'EntryFormAbility',
      parameters: {
        'ohos.extra.param.key.form_dimension': 8,
        'ohos.extra.param.key.form_name': 'WeatherWidget',
        'ohos.extra.param.key.module_name': 'entry'
      }
    };
    try {
      formProvider.openFormManager(want);
      hilog.info(DOMAIN, TAG, `[openWidgetManager] opened, bundleName=${bundleName}`);
    } catch (err) {
      const e = err as BusinessError;
      hilog.error(DOMAIN, TAG, `[openWidgetManager] failed. code=${e.code}, msg=${e.message}`);
      promptAction.openToast({ message: `Error: ${e.message}` });
    }
  }

  private pushToAllWidgets(city: string): void {
    if (!this.context) {
      return;
    }
    const data: WeatherData = getWeatherData(city);
    const bindingData: formBindingData.FormBindingData =
      formBindingData.createFormBindingData(weatherToRecord(data));
    const ids: string[] = WidgetIdPrefs.getFormIds(this.context);
    hilog.info(DOMAIN, TAG, `[pushToAllWidgets] pushing to ${ids.length} widget(s), city=${city}`);
    ids.forEach((id: string) => {
      formProvider.updateForm(id, bindingData)
        .then(() => {
          hilog.info(DOMAIN, TAG, `[pushToAllWidgets] updated formId=${id}`);
        })
        .catch((err: BusinessError) => {
          hilog.error(DOMAIN, TAG,
            `[pushToAllWidgets] failed for formId=${id}. code=${err.code}, msg=${err.message}`);
        });
    });
    promptAction.openToast({ message: `Widget updated: ${city}` });
  }

  build() {
    Scroll() {
      Column({ space: 16 }) {

        Text($r('app.string.app_title'))
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .margin({ top: 45 })

        Text(`Active widgets: ${this.widgetCount}`)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))

        Divider()
          .color($r('app.color.divider'))
          .margin({ left: 16, right: 16 })

        Column({ space: 4 }) {
          Text(cityLabel(this.selectedCity))
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_accent'))
          Text(this.weatherInfo)
            .fontSize(13)
            .fontColor($r('app.color.text_muted'))
        }
        .width('90%')
        .padding(16)
        .backgroundColor($r('app.color.card_bg'))
        .borderRadius(16)

        Text($r('app.string.select_city_label'))
          .fontSize(13)
          .fontColor($r('app.color.text_secondary'))
          .alignSelf(ItemAlign.Start)
          .margin({ left: 16 })

        ForEach(CITIES_LIST, (city: string) => {
          Row() {
            Text(cityLabel(city))
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)
            if (city === this.selectedCity) {
              Text('✓')
                .fontSize(14)
                .fontColor($r('app.color.text_accent'))
            }
          }
          .width('90%')
          .height(44)
          .padding({ left: 16, right: 16 })
          .backgroundColor(
            city === this.selectedCity
              ? $r('app.color.city_selected_bg')
              : $r('app.color.card_bg')
          )
          .borderRadius(10)
          .onClick(() => {
            this.selectedCity = city;
            this.updateWeatherInfo(city);
          })
        }, (city: string) => city)

        Divider()
          .color($r('app.color.divider'))
          .margin({ left: 16, right: 16 })

        Button($r('app.string.btn_sync_widgets'))
          .width('88%')
          .height(44)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .backgroundColor($r('app.color.btn_primary'))
          .borderRadius(22)
          .onClick(() => {
            this.pushToAllWidgets(this.selectedCity);
          })

        Button($r('app.string.open_form_manager_button'))
          .width('88%')
          .height(44)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .backgroundColor($r('app.color.btn_secondary'))
          .borderRadius(22)
          .onClick(() => {
            this.openWidgetManager();
          })

        Button($r('app.string.btn_refresh_count'))
          .width('88%')
          .height(36)
          .fontSize(13)
          .fontColor($r('app.color.text_secondary'))
          .backgroundColor($r('app.color.card_bg_dark'))
          .borderRadius(18)
          .onClick(() => {
            this.refreshWidgetCount();
          })

      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .padding({ bottom: 32 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.app_bg'))
  }
}