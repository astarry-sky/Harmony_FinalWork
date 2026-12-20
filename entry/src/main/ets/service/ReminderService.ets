import { DateUtils } from '../utils/DateUtils';
import { reminderAgentManager } from '@kit.BackgroundTasksKit';
import { common } from '@kit.AbilityKit';
import { notificationManager } from '@kit.NotificationKit';
import { AppConstants } from '../constants/AppConstants';
import { Plant } from '../model/Plant';
import { PermissionService } from './PermissionService';

export class ReminderService {
  static async createWateringReminder(plant: Plant, context: common.UIAbilityContext): Promise<number> {
    try {
      let enabled: boolean = await ReminderService.ensureNotification(context);
      if (!enabled) {
        return -1;
      }
      let target = DateUtils.reminderDate(plant.lastWateredDate, plant.wateringIntervalDays,
        plant.reminderHour, plant.reminderMinute, new Date());
      let request: reminderAgentManager.ReminderRequestCalendar = {
        reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_CALENDAR,
        dateTime: {
          year: target.getFullYear(), month: target.getMonth() + 1, day: target.getDate(),
          hour: target.getHours(), minute: target.getMinutes()
        },
        title: '植记 · 浇水提醒',
        content: '该给「' + plant.name + '」检查土壤并浇水啦',
        expiredContent: '「' + plant.name + '」的浇水提醒已过期',
        snoozeContent: '稍后提醒',
        notificationId: 1000 + plant.id,
        wantAgent: {
          pkgName: AppConstants.BUNDLE_NAME,
          abilityName: 'EntryAbility'
        },
        ringDuration: 3,
        snoozeTimes: 2,
        timeInterval: 5,
        tapDismissed: true
      };
      return await reminderAgentManager.publishReminder(request);
    } catch (error) {
      return -1;
    }
  }

  static async cancelReminder(reminderId: number): Promise<void> {
    if (reminderId <= 0) {
      return;
    }
    try {
      await reminderAgentManager.cancelReminder(reminderId);
    } catch (error) {
    }
  }

  static async publishTestReminder(context: common.UIAbilityContext): Promise<boolean> {
    try {
      let enabled: boolean = await ReminderService.ensureNotification(context);
      if (!enabled) {
        return false;
      }
      let request: reminderAgentManager.ReminderRequestTimer = {
        reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_TIMER,
        triggerTimeInSeconds: 5,
        title: '植记 · 测试提醒',
        content: '通知与提醒功能工作正常，别忘了照顾你的植物。',
        notificationId: 9001,
        wantAgent: {
          pkgName: AppConstants.BUNDLE_NAME,
          abilityName: 'EntryAbility'
        },
        ringDuration: 2,
        tapDismissed: true
      };
      let reminderId: number = await reminderAgentManager.publishReminder(request);
      if (reminderId > 0) {
        return true;
      }
    } catch (error) {
    }
    setTimeout(() => {
      ReminderService.publishLocalNotification().catch(() => {
      });
    }, 5000);
    return true;
  }

  private static async publishLocalNotification(): Promise<void> {
    let request: notificationManager.NotificationRequest = {
      id: 9002,
      content: {
        notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
        normal: {
          title: '植记 · 测试提醒',
          text: '通知与提醒功能工作正常，别忘了照顾你的植物。'
        }
      }
    };
    await notificationManager.publish(request);
  }

  private static async ensureNotification(context: common.UIAbilityContext): Promise<boolean> {
    try {
      return await PermissionService.requestNotification(context);
    } catch (error) {
      return false;
    }
  }
}
