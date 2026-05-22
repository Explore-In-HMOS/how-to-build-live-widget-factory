import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { formBindingData, formInfo, formProvider } from '@kit.FormKit';
import { BusinessError } from '@kit.BasicServicesKit';
import WidgetIdPrefs from '../util/WidgetIdPrefs';
import { getWeatherData, WeatherData, weatherToRecord } from '../model/WeatherData';

const TAG: string = 'EntryAbility';
const DOMAIN: number = 0xFF00;

/**
 * EntryAbility — the main application UIAbility.
 *
 * Handles router events from the widget (postCardAction action:'router')
 * via onCreate (cold start) and onNewWant (warm start / background resume).
 *
 * Also demonstrates how the app can push widget updates via
 * formProvider.updateForm when the user changes settings inside the app.
 */
export default class EntryAbility extends UIAbility {
  private currentWindowStage: window.WindowStage | null = null;
  private targetPage: string = 'main';

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, '[onCreate]');
    // Store bundleName in AppStorage so widget pages (LiveWeatherPage) can
    AppStorage.setOrCreate('bundleName', this.context.applicationInfo.name);
    this.handleWidgetRouterEvent(want, 'onCreate');
  }

  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, '[onNewWant]');
    this.handleWidgetRouterEvent(want, 'onNewWant');

    if (this.currentWindowStage !== null) {
      this.onWindowStageCreate(this.currentWindowStage);
    }
  }

  private handleWidgetRouterEvent(want: Want, source: string): void {
    hilog.info(DOMAIN, TAG, `[handleWidgetRouterEvent] source=${source}`);

    if (want.parameters) {
      // Extract formId if present (widget sent it as a parameter)
      const formId: string =
        (want.parameters[formInfo.FormParam.IDENTITY_KEY] ?? '') as string;

      if (formId) {
        hilog.info(DOMAIN, TAG, `[handleWidgetRouterEvent] formId=${formId}`);
        // Optionally update widget immediately after app opens
        this.refreshWidget(formId);
      }

      // Extract target page param from postCardAction params
      const paramsStr: string = (want.parameters.params ?? '') as string;
      if (paramsStr) {
        try {
          const params: Record<string, string> =
            JSON.parse(paramsStr) as Record<string, string>;
          this.targetPage = params.targetPage ?? 'main';
        } catch (err) {
          this.targetPage = 'main';
        }
      }

      hilog.info(DOMAIN, TAG,
        `[handleWidgetRouterEvent] targetPage=${this.targetPage}`);
    }
  }

  /**
   * Push a fresh weather update to a specific widget instance
   * when the app comes to the foreground via widget tap.
   */
  private refreshWidget(formId: string): void {
    const data: WeatherData = getWeatherData('Istanbul');
    const bindingData: formBindingData.FormBindingData =
      formBindingData.createFormBindingData(weatherToRecord(data));

    formProvider.updateForm(formId, bindingData)
      .then(() => {
        hilog.info(DOMAIN, TAG, `[refreshWidget] updated formId=${formId}`);
      })
      .catch((err: BusinessError) => {
        hilog.error(DOMAIN, TAG,
          `[refreshWidget] failed. code=${err.code}, msg=${err.message}`);
      });
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, TAG, '[onWindowStageCreate]');
    this.currentWindowStage = windowStage;

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG,
          `[onWindowStageCreate] loadContent failed: ${JSON.stringify(err)}`);
        return;
      }
      hilog.info(DOMAIN, TAG, '[onWindowStageCreate] loadContent succeeded');
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, '[onWindowStageDestroy]');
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
