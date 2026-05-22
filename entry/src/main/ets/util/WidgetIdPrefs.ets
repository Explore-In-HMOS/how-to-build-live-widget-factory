import { Context } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';

const STORE_NAME: string = 'widget_ids';

export default class WidgetIdPrefs {

  static addFormId(context: Context, formId: string): void {
    try {
      const prefs = preferences.getPreferencesSync(context, { name: STORE_NAME });
      prefs.putSync(formId, formId);
      prefs.flushSync();
      console.info(`[WidgetIdPrefs] addFormId: ${formId}`);
    } catch (err) {
      console.error(`[WidgetIdPrefs] addFormId failed: ${JSON.stringify(err)}`);
    }
  }

  static removeFormId(context: Context, formId: string): void {
    try {
      const prefs = preferences.getPreferencesSync(context, { name: STORE_NAME });
      prefs.deleteSync(formId);
      prefs.flushSync();
      console.info(`[WidgetIdPrefs] removeFormId: ${formId}`);
    } catch (err) {
      console.error(`[WidgetIdPrefs] removeFormId failed: ${JSON.stringify(err)}`);
    }
  }

  static getFormIds(context: Context): string[] {
    try {
      const prefs = preferences.getPreferencesSync(context, { name: STORE_NAME });
      const all = prefs.getAllSync();
      const ids = Object.values(all) as string[];
      console.info(`[WidgetIdPrefs] getFormIds: ${JSON.stringify(ids)}`);
      return ids;
    } catch (err) {
      console.error(`[WidgetIdPrefs] getFormIds failed: ${JSON.stringify(err)}`);
      return [];
    }
  }
}
