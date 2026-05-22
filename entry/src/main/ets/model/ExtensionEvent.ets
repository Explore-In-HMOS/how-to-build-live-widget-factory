export class ExtensionEvent {
  private startSecondPageCallback: (() => void) | undefined = undefined;

  setStartSecondPage(callback: () => void): void {
    this.startSecondPageCallback = callback;
  }

  startFormEditSecondPage(): void {
    if (this.startSecondPageCallback) {
      this.startSecondPageCallback();
    }
  }
}
