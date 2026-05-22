import { UIExtensionContentSession } from '@kit.AbilityKit';
import { ExtensionEvent } from '../model/ExtensionEvent';

const TAG: string = 'Extension';

let storage = new LocalStorage();

@Entry(storage)
@Component
struct Extension {
  message: string = '';
  private session: UIExtensionContentSession | undefined =
    storage.get<UIExtensionContentSession>('session');
  private extensionEvent: ExtensionEvent | undefined =
    storage.get<ExtensionEvent>('extensionEvent');

  aboutToAppear(): void {
    this.message = '';
  }

  onPageShow(): void {
    console.info(`${TAG} onPageShow`);
  }

  build() {
    Column({ space: 16 }) {

      Text($r('app.string.edit_page_title'))
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ top: 20 })
        .textAlign(TextAlign.Center)
        .width('100%')

      Divider()
        .color($r('app.color.edit_divider'))
        .margin({ left: 16, right: 16 })

      Text($r('app.string.edit_page_desc'))
        .fontSize(12)
        .fontColor($r('app.color.edit_text_muted'))
        .margin({ left: 16, right: 16 })
        .textAlign(TextAlign.Center)

      Button($r('app.string.btn_change_city'))
        .width('80%')
        .height(40)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .backgroundColor($r('app.color.city_selected_bg'))
        .borderRadius(20)
        .onClick(() => {
          console.info(`${TAG} Change City tapped`);
          this.extensionEvent?.startFormEditSecondPage();
        })

      Text($r('app.string.edit_current_city_prefix'))
        .fontSize(11)
        .fontColor($r('app.color.edit_text_dim'))
        .margin({ top: 4 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.edit_page_bg'))
    .justifyContent(FlexAlign.Start)
    .alignItems(HorizontalAlign.Center)
  }
}
