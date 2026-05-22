import { formInfo } from '@kit.FormKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG: string = 'LiveWeatherPage';
const DOMAIN: number = 0x0000;

@Entry
@Component
struct LiveWeatherPage {
  city: string = 'Istanbul';
  temp: string = '22°C';
  condition: string = 'Sunny';
  @State isPressed: boolean = false;

  private storageForPage: LocalStorage | undefined = undefined;
  private liveFormContext: ESObject = undefined;
  private formId: string = '';
  private widgetBorderRadius: number = 16;
  private formRect: formInfo.Rect | undefined = undefined;

  aboutToAppear(): void {
    this.storageForPage = this.getUIContext().getSharedLocalStorage();
    this.liveFormContext = this.storageForPage?.get<ESObject>('context');
    this.formId = this.storageForPage?.get<string>('formId') ?? '';
    this.widgetBorderRadius = this.storageForPage?.get<number>('borderRadius') ?? 16;
    this.formRect = this.storageForPage?.get<formInfo.Rect>('formRect');

    hilog.info(DOMAIN, TAG,
      `aboutToAppear formId=${this.formId}, borderRadius=${this.widgetBorderRadius}, ` +
      `formRect=${JSON.stringify(this.formRect)}`);

    if (!this.liveFormContext) {
      hilog.error(DOMAIN, TAG, 'liveFormContext is undefined!');
    }
  }

  private navigateToApp(): void {
    if (!this.liveFormContext) {
      hilog.error(DOMAIN, TAG, 'liveFormContext is undefined');
      return;
    }

    const bundleName: string =
      AppStorage.get<string>('bundleName') ?? 'com.hmosdemos.wearable';

    try {
      this.liveFormContext.startAbilityByLiveForm({
        bundleName: bundleName,
        abilityName: 'EntryAbility'
      })
        .then(() => {
          hilog.info(DOMAIN, TAG, 'startAbilityByLiveForm succeeded');
        })
        .catch((err: BusinessError) => {
          hilog.error(DOMAIN, TAG,
            `startAbilityByLiveForm failed. code=${err.code}, msg=${err.message}`);
        });
    } catch (err) {
      hilog.error(DOMAIN, TAG,
        `startAbilityByLiveForm exception: ${JSON.stringify(err)}`);
    }
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      // Background layer — sized and positioned to match the widget slot
      Column()
        .width(this.formRect ? this.formRect.width : '100%')
        .height(this.formRect ? this.formRect.height : '100%')
        .offset({
          x: this.formRect ? this.formRect.left : 0,
          y: this.formRect ? this.formRect.top : 0
        })
        .borderRadius(this.widgetBorderRadius)
        .linearGradient({
          angle: 135,
          colors: [
            [$r('app.color.live_widget_gradient_start'), 0.0],
            [$r('app.color.live_widget_gradient_end'),   1.0]
          ]
        })

      // Content layer
      Column({ space: 4 }) {
        Text(this.city)
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Text(this.temp)
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))

        Text(this.condition)
          .fontSize(12)
          .fontColor($r('app.color.text_condition'))

        Row() {
          Text($r('app.string.live_widget_open_app'))
            .fontSize(11)
            .fontColor(this.isPressed
              ? $r('app.color.text_primary')
              : $r('app.color.text_link'))
            .padding({ left: 10, right: 10, top: 4, bottom: 4 })
            .backgroundColor(this.isPressed
              ? $r('app.color.live_btn_pressed')
              : $r('app.color.live_btn_normal'))
            .borderRadius(10)
        }
        .margin({ top: 6 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
    .onClick(() => {
      // CRITICAL: direct call inside onClick — no setTimeout, no Promise wrapper
      this.navigateToApp();
    })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.isPressed = true;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.isPressed = false;
      }
    })
  }
}
