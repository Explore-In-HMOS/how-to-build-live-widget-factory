import { formBindingData, FormExtensionAbility, formInfo, formProvider } from '@kit.FormKit';
import { Configuration, Want } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import WidgetIdPrefs from '../util/WidgetIdPrefs';
import { getWeatherData, DEFAULT_CITY, WeatherData, weatherToRecord } from '../model/WeatherData';

const TAG: string = 'EntryFormAbility';
const DOMAIN: number = 0xFF00;

/**
 * EntryFormAbility — the standard widget lifecycle manager.
 *
 * Demonstrates FormExtensionContext usage:
 *   - this.context.config.language  (read device locale)
 *   - this.context (passed implicitly to WidgetIdPrefs for preferences access)
 *
 * Key constraint: FormExtensionAbility exits 10 seconds after the last
 * lifecycle callback completes. Do NOT start long-running tasks here.
 * Use formProvider.updateForm with Promise and always catch errors.
 */
export default class EntryFormAbility extends FormExtensionAbility {
  /**
   * Called by the Widget Manager when the user adds this widget to the watch face.
   * Must return a FormBindingData synchronously.
   *
   * Uses FormExtensionContext (this.context) to:
   *   1. Read the current device language for logging.
   *   2. Access the application context for WidgetIdPrefs preferences.
   */
  onAddForm(want: Want): formBindingData.FormBindingData {
    hilog.info(DOMAIN, TAG, '[onAddForm] called');

    // FormExtensionContext: read device language
    const lang: string = this.context.config.language ?? 'unknown';
    hilog.info(DOMAIN, TAG, `[onAddForm] device language: ${lang}`);
    const formId: string =
      (want.parameters?.[formInfo.FormParam.IDENTITY_KEY] ?? '') as string;
    const formName: string =
      (want.parameters?.[formInfo.FormParam.NAME_KEY] ?? 'WeatherWidget') as string;

    hilog.info(DOMAIN, TAG, `[onAddForm] formId=${formId}, formName=${formName}`);

    // Persist the formId so we can broadcast updates to all widget instances
    if (formId) {
      WidgetIdPrefs.addFormId(this.context, formId);
    }

    const data: WeatherData = getWeatherData(DEFAULT_CITY);
    hilog.info(DOMAIN, TAG, `[onAddForm] initial data: ${JSON.stringify(data)}`);

    // Return binding data — the widget rendering service will inject these
    // values into WeatherCard.ets via @LocalStorageProp
    return formBindingData.createFormBindingData(weatherToRecord(data));
  }

  /**
   * Called when a temporary widget is promoted to a permanent widget.
   * No action needed for this codelab.
   */
  onCastToNormalForm(formId: string): void {
    hilog.info(DOMAIN, TAG, `[onCastToNormalForm] formId=${formId}`);
  }

  /**
   * Called by the Widget Manager for periodic updates (updateDuration in
   * form_config.json) or scheduled updates (scheduledUpdateTime).
   *
   * We push fresh weather data via formProvider.updateForm.
   * Note: the city should ideally be read from persisted preferences;
   * here we default to DEFAULT_CITY for simplicity.
   */
  onUpdateForm(formId: string): void {
    hilog.info(DOMAIN, TAG, `[onUpdateForm] formId=${formId}`);

    const data: WeatherData = getWeatherData(DEFAULT_CITY);
    const bindingData: formBindingData.FormBindingData =
      formBindingData.createFormBindingData(weatherToRecord(data));

    formProvider.updateForm(formId, bindingData)
      .then(() => {
        hilog.info(DOMAIN, TAG, `[onUpdateForm] updateForm success for formId=${formId}`);
      })
      .catch((err: BusinessError) => {
        hilog.error(DOMAIN, TAG,
          `[onUpdateForm] updateForm failed. code=${err.code}, msg=${err.message}`);
      });
  }

  /**
   * Called when the widget visibility changes (system apps only).
   * Logged here for completeness.
   */
  onChangeFormVisibility(newStatus: Record<string, number>): void {
    hilog.info(DOMAIN, TAG,
      `[onChangeFormVisibility] status=${JSON.stringify(newStatus)}`);
  }

  /**
   * Called when the widget sends a message event via postCardAction.
   * We use this to handle city-change requests triggered from the widget UI.
   *
   * Message payload format: { "action": "changeCity", "city": "London" }
   */
  onFormEvent(formId: string, message: string): void {
    hilog.info(DOMAIN, TAG, `[onFormEvent] formId=${formId}, message=${message}`);

    try {
      const payload: Record<string, string> = JSON.parse(message) as Record<string, string>;

      if (payload.action === 'changeCity') {
        const city: string = payload.city ?? DEFAULT_CITY;
        const data: WeatherData = getWeatherData(city);
        const bindingData: formBindingData.FormBindingData =
          formBindingData.createFormBindingData(weatherToRecord(data));

        const allIds: string[] = WidgetIdPrefs.getFormIds(this.context);
        allIds.forEach((id: string) => {
          formProvider.updateForm(id, bindingData)
            .then(() => {
              hilog.info(DOMAIN, TAG, `[onFormEvent] updated formId=${id} city=${city}`);
            })
            .catch((err: BusinessError) => {
              hilog.error(DOMAIN, TAG,
                `[onFormEvent] updateForm failed. code=${err.code}, msg=${err.message}`);
            });
        });
      }
    } catch (err) {
      hilog.error(DOMAIN, TAG, `[onFormEvent] parse error: ${JSON.stringify(err)}`);
    }
  }

  onRemoveForm(formId: string): void {
    hilog.info(DOMAIN, TAG, `[onRemoveForm] formId=${formId}`);
    WidgetIdPrefs.removeFormId(this.context, formId);
  }

  onConfigurationUpdate(config: Configuration): void {
    hilog.info(DOMAIN, TAG,
      `[onConfigurationUpdate] config=${JSON.stringify(config)}`);
  }

  onAcquireFormState(want: Want): formInfo.FormState {
    hilog.info(DOMAIN, TAG, '[onAcquireFormState]');
    return formInfo.FormState.READY;
  }
}
