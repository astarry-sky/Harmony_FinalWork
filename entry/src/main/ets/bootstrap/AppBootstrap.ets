import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { AppConstants } from '../constants/AppConstants';
import { PlantRepository } from '../repository/PlantRepository';
import { PermissionService } from '../service/PermissionService';
import { ReminderService } from '../service/ReminderService';
import { DatabaseManager } from '../database/DatabaseManager';
import { SettingsRepository } from '../repository/SettingsRepository';
import { SeedService } from '../service/SeedService';

export class AppBootstrap {
  static async initialize(context: common.UIAbilityContext): Promise<void> {
    await DatabaseManager.getInstance().initialize(context);
    let settings: SettingsRepository = new SettingsRepository(context);
    AppStorage.setOrCreate<boolean>('vibrationEnabled', await settings.getVibrationEnabled());
    AppStorage.setOrCreate<string>('lastTipTitle', await settings.getLastTipTitle());
    AppStorage.setOrCreate<string>('lastTipContent', await settings.getLastTipContent());
    AppStorage.setOrCreate<string>('lastTipTag', await settings.getLastTipTag());

    let seeded: boolean = await settings.hasSeeded();
    if (!seeded) {
      await SeedService.seed(context);
      await settings.markSeeded();
    }

    await AppBootstrap.migrateReminders(context);
  }

  private static async migrateReminders(context: common.UIAbilityContext): Promise<void> {
    let pref = await preferences.getPreferences(context, AppConstants.PREF_NAME);
    if (await pref.get('cycleRemindersV13', false)) {
      return;
    }
    let repo = new PlantRepository(context);
    let plants = await repo.listAll();
    let complete = true;
    for (let i = 0; i < plants.length; i++) {
      let plant = plants[i];
      if (!plant.reminderEnabled) {
        continue;
      }
      if (!await PermissionService.isNotificationEnabled()) {
        return;
      }
      let old = plant.reminderId;
      let next = await ReminderService.createWateringReminder(plant, context);
      if (next <= 0) {
        complete = false;
        continue;
      }
      plant.reminderId = next;
      await repo.update(plant);
      if (old !== next) {
        await ReminderService.cancelReminder(old);
      }
    }
    if (complete) {
      await pref.put('cycleRemindersV13', true);
      await pref.flush();
    }
  }
}
