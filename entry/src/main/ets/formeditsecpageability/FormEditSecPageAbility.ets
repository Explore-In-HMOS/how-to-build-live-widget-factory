import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG: string = 'FormEditSecPageAbility';
const DOMAIN: number = 0xFF00;

/**
 * This is a standard UIAbility that renders a city selection page.
 * When the user picks a city, it calls formProvider.updateForm to
 * push the new city data to all widget instances..
 */
export default class FormEditSecPageAbility extends UIAbility {

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, '[onCreate]');
    try {
      hilog.info(DOMAIN, TAG, `[onCreate] want=${JSON.stringify(want)}`);
    } catch (e) {
      hilog.error(DOMAIN, TAG, '[onCreate] failed to stringify want');
    }
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, TAG, '[onWindowStageCreate]');

    windowStage.loadContent('pages/CityPicker', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG,
          `[onWindowStageCreate] loadContent failed: ${JSON.stringify(err)}`);
        return;
      }
      hilog.info(DOMAIN, TAG, '[onWindowStageCreate] loadContent succeeded');
    });
  }

  onForeground(): void {
    hilog.info(DOMAIN, TAG, '[onForeground]');
  }

  onBackground(): void {
    hilog.info(DOMAIN, TAG, '[onBackground]');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, '[onDestroy]');
  }
}
