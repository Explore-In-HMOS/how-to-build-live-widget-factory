import { FormEditExtensionAbility } from '@kit.FormKit';
import { UIExtensionContentSession, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { ExtensionEvent } from '../model/ExtensionEvent';

const TAG: string = 'EntryFormEditAbility';
const DOMAIN: number = 0xFF00;

export default class EntryFormEditAbility extends FormEditExtensionAbility {
  onCreate(): void {
    hilog.info(DOMAIN, TAG, '[onCreate]');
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

  /**
   * Called when the home screen opens an edit session for this widget.
   *
   * @param want     Contains the formId of the widget being edited
   * @param session  UIExtensionContentSession used to load the edit page
   */
  onSessionCreate(want: Want, session: UIExtensionContentSession): void {
    try {
      hilog.info(DOMAIN, TAG, `[onSessionCreate] want=${JSON.stringify(want)}`);
    } catch (e) {
      hilog.error(DOMAIN, TAG, '[onSessionCreate] failed to stringify want');
    }

    const extensionEvent: ExtensionEvent = new ExtensionEvent();
    extensionEvent.setStartSecondPage(() => this.openSecondPage());

    const storage: LocalStorage = new LocalStorage();
    storage.setOrCreate('extensionEvent', extensionEvent);
    storage.setOrCreate('session', session);

    try {
      session.loadContent('pages/Extension', storage);
      hilog.info(DOMAIN, TAG, '[onSessionCreate] loadContent succeeded');
    } catch (err) {
      hilog.error(DOMAIN, TAG,
        `[onSessionCreate] loadContent failed: ${JSON.stringify(err)}`);
    }
  }

  onSessionDestroy(session: UIExtensionContentSession): void {
    hilog.info(DOMAIN, TAG, '[onSessionDestroy]');
  }

  /**
   * Uses FormEditExtensionContext.startSecondPage to hand off the
   * level-2 edit page information to the Widget Manager.
   *
   * The Widget Manager will then render FormEditSecPageAbility as the
   * level-2 city picker page.
   */
  private openSecondPage(): void {
    const bundleName: string = this.context.extensionAbilityInfo.bundleName;
    const secPageAbilityName: string = 'FormEditSecPageAbility';

    hilog.info(DOMAIN, TAG,
      `[openSecondPage] bundleName=${bundleName}, ` +
        `secPageAbilityName=${secPageAbilityName}`);

    try {
      this.context.startSecondPage({
        bundleName: bundleName,
        parameters: {
          'secPageAbilityName': secPageAbilityName
        }
      }).then((result) => {
        hilog.info(DOMAIN, TAG,
          `[openSecondPage] startSecondPage result: ${result.resultCode}`);
      }).catch((err: Error) => {
        hilog.error(DOMAIN, TAG,
          `[openSecondPage] startSecondPage failed: ${JSON.stringify(err)}`);
      });
    } catch (err) {
      hilog.error(DOMAIN, TAG,
        `[openSecondPage] startSecondPage exception: ${JSON.stringify(err)}`);
    }
  }
}
