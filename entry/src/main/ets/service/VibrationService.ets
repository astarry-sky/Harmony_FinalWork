import { vibrator } from '@kit.SensorServiceKit';
import { SettingsRepository } from '../repository/SettingsRepository';

export class VibrationService {
  static async vibrate(context: Context, duration: number = 40): Promise<void> {
    try {
      let settings: SettingsRepository = new SettingsRepository(context);
      let enabled: boolean = await settings.getVibrationEnabled();
      if (!enabled) {
        return;
      }
      await vibrator.startVibration(
        { type: 'time', duration: duration },
        { id: 0, usage: 'notification' }
      );
    } catch (error) {
    }
  }
}
