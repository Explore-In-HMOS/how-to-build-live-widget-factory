import { formBindingData, formProvider } from '@kit.FormKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import WidgetIdPrefs from '../util/WidgetIdPrefs';
import { getWeatherData, WeatherData, weatherToRecord } from '../model/WeatherData';

const TAG: string = 'CityPicker';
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
struct CityPicker {
  @State selectedCity: string = 'Istanbul';
  @State isUpdating: boolean = false;
  @State updateResult: Resource | null = null;
  private context: common.UIAbilityContext | undefined = undefined;

  aboutToAppear(): void {
    this.context = this.getUIContext().getHostContext() as common.UIAbilityContext;
  }

  private applyCity(city: string): void {
    if (!this.context) {
      hilog.error(DOMAIN, TAG, '[applyCity] context is undefined');
      return;
    }

    this.isUpdating = true;
    this.selectedCity = city;

    const data: WeatherData = getWeatherData(city);
    const bindingData: formBindingData.FormBindingData =
      formBindingData.createFormBindingData(weatherToRecord(data));

    const ids: string[] = WidgetIdPrefs.getFormIds(this.context);
    hilog.info(DOMAIN, TAG, `[applyCity] updating ${ids.length} widget(s) with city=${city}`);

    if (ids.length === 0) {
      this.updateResult = $r('app.string.no_widgets_found');
      this.isUpdating = false;
      return;
    }

    const promises = ids.map((id: string) =>
    formProvider.updateForm(id, bindingData)
      .then(() => {
        hilog.info(DOMAIN, TAG, `[applyCity] updated formId=${id}`);
      })
      .catch((err: BusinessError) => {
        hilog.error(DOMAIN, TAG,
          `[applyCity] updateForm failed for formId=${id}. code=${err.code}, msg=${err.message}`);
      })
    );

    Promise.all(promises).then(() => {
      this.updateResult = $r('app.string.updated_prefix');
      this.isUpdating = false;
      hilog.info(DOMAIN, TAG, '[applyCity] all updates complete');

      setTimeout(() => {
        this.context?.terminateSelf();
      }, 800);
    });
  }

  build() {
    Column({ space: 12 }) {

      Text($r('app.string.select_city_header'))
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ top: 24, bottom: 8 })

      ForEach(CITIES_LIST, (city: string) => {
        Row() {
          Text(cityLabel(city))
            .fontSize(14)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)

          if (city === this.selectedCity) {
            Text('✓')
              .fontSize(16)
              .fontColor($r('app.color.text_accent'))
          }
        }
        .width('88%')
        .height(48)
        .padding({ left: 16, right: 16 })
        .backgroundColor(
          city === this.selectedCity
            ? $r('app.color.city_selected_bg')
            : $r('app.color.edit_page_bg')
        )
        .borderRadius(12)
        .onClick(() => {
          this.applyCity(city);
        })
      }, (city: string) => city)

      if (this.updateResult !== null) {
        Text(this.updateResult)
          .fontSize(12)
          .fontColor($r('app.color.text_accent'))
          .margin({ top: 8 })
      }

      if (this.isUpdating) {
        LoadingProgress()
          .width(32)
          .height(32)
          .color($r('app.color.text_accent'))
          .margin({ top: 8 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.app_bg'))
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Start)
  }
}
