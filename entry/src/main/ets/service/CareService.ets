import { common } from '@kit.AbilityKit';
import { relationalStore } from '@kit.ArkData';
import { DatabaseManager } from '../database/DatabaseManager';
import { CareTypeConstants } from '../constants/AppConstants';
import { PlantRepository } from '../repository/PlantRepository';
import { DateUtils } from '../utils/DateUtils';
import { ReminderService } from './ReminderService';

export class CareService {
  private static pending: Set<number> = new Set<number>();

  static async save(context: common.UIAbilityContext, id: number, kind: string, note: string): Promise<string> {
    if (CareService.pending.has(id)) {
      return '正在保存，请稍候';
    }
    CareService.pending.add(id);
    try {
      let db = await DatabaseManager.getInstance().initialize(context);
      let now = new Date();
      let water = kind === CareTypeConstants.WATER;
      let tx = await db.createTransaction();
      try {
        if (water) {
          // 按本地自然日判重，数据库中的时间为 UTC。
          let start = DateUtils.startOfDay(now);
          let rows = await tx.querySql('SELECT id FROM care_records WHERE plantId=? AND careType=? ' +
            'AND recordedAt>=? AND recordedAt<? LIMIT 1',
            [id, kind, start.toISOString(), DateUtils.addDays(start, 1).toISOString()]);
          let duplicate = rows.rowCount > 0;
          rows.close();
          if (duplicate) {
            await tx.rollback();
            return '今天已经记录过浇水了';
          }
          let where = new relationalStore.RdbPredicates('plants').equalTo('id', id);
          if (await tx.update({ lastWateredDate: DateUtils.formatDate(now) }, where) !== 1) {
            throw new Error('植物不存在');
          }
        }
        await tx.insert('care_records', { plantId: id, careType: kind, note: note, recordedAt: now.toISOString() });
        await tx.commit();
      } catch (error) {
        await tx.rollback();
        throw new Error('养护事务失败');
      }
      if (water) {
        try {
          let repo = new PlantRepository(context);
          let plant = await repo.findById(id);
          if (plant && plant.reminderEnabled) {
            let old = plant.reminderId;
            let next = await ReminderService.createWateringReminder(plant, context);
            plant.reminderEnabled = next > 0;
            plant.reminderId = Math.max(0, next);
            await repo.update(plant);
            if (old !== next) {
              await ReminderService.cancelReminder(old);
            }
            if (next <= 0) {
              return '浇水已保存，提醒未开启，请在编辑页重试';
            }
          }
        } catch (error) {
          return '浇水已保存，请检查提醒设置';
        }
      }
      return '';
    } finally {
      CareService.pending.delete(id);
    }
  }
}
