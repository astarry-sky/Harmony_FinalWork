import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { AppBootstrap } from '../bootstrap/AppBootstrap';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'PlantLog', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    AppBootstrap.initialize(this.context).then(() => {
      this.loadMainPage(windowStage);
    }).catch(() => {
      hilog.error(DOMAIN, 'PlantLog', 'Bootstrap failed, loading UI with defaults.');
      this.loadMainPage(windowStage);
    });
  }

  private loadMainPage(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'PlantLog', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
      }
    });
  }
}
