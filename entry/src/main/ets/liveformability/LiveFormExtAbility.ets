import { formInfo, LiveFormInfo, LiveFormExtensionAbility } from '@kit.FormKit';
import { UIExtensionContentSession } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG: string = 'LiveFormExtAbility';
const DOMAIN: number = 0x0000;

export default class LiveFormExtAbility extends LiveFormExtensionAbility {
  onLiveFormCreate(liveFormInfo: LiveFormInfo, session: UIExtensionContentSession): void {
    const storage: LocalStorage = new LocalStorage();
    storage.setOrCreate('context', this.context);
    storage.setOrCreate('session', session);
    const formId: string = liveFormInfo.formId;
    storage.setOrCreate('formId', formId);
    const borderRadius: number = liveFormInfo.borderRadius;
    storage.setOrCreate('borderRadius', borderRadius);
    const formRect: formInfo.Rect = liveFormInfo.rect;
    storage.setOrCreate('formRect', formRect);

    hilog.info(DOMAIN, TAG,
      `onLiveFormCreate formId: ${formId}, borderRadius: ${borderRadius}, ` +
        `formRect: ${JSON.stringify(formRect)}`);
    session.loadContent('widget/pages/LiveWeatherPage', storage);
  }

  onLiveFormDestroy(liveFormInfo: LiveFormInfo): void {
    hilog.info(DOMAIN, TAG, `onLiveFormDestroy formId: ${liveFormInfo.formId}`);
  }
}
