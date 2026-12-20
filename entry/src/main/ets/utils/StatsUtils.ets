import { CareRecord, CareStats, DailyCareCount } from '../model/CareRecord';
import { Plant } from '../model/Plant';
import { CareTypeConstants } from '../constants/AppConstants';
import { DateUtils } from './DateUtils';

export class StatsUtils {
  static countDuePlants(plants: Plant[], now: Date = new Date()): number {
    let count: number = 0;
    plants.forEach((plant: Plant) => {
      if (DateUtils.isDueForWatering(plant.lastWateredDate, plant.wateringIntervalDays, now)) {
        count += 1;
      }
    });
    return count;
  }

  static countRecordsSince(records: CareRecord[], since: Date): number {
    let count: number = 0;
    records.forEach((record: CareRecord) => {
      let time: number = new Date(record.recordedAt).getTime();
      if (!isNaN(time) && time >= since.getTime()) {
        count += 1;
      }
    });
    return count;
  }

  static calculate(plants: Plant[], records: CareRecord[], now: Date = new Date()): CareStats {
    let dueCount: number = StatsUtils.countDuePlants(plants, now);
    let sevenDaysAgo: Date = DateUtils.startOfDay(DateUtils.addDays(now, -6));
    let records7Days: number = StatsUtils.countRecordsSince(records, sevenDaysAgo);
    let completionRate: number = plants.length === 0 ? 0 :
      Math.round(((plants.length - dueCount) / plants.length) * 100);
    let recentActivity: string = records.length === 0 ? '还没有养护记录' : '最近一次养护 ' +
      DateUtils.relativeTime(records[0].recordedAt, now);
    return {
      plantCount: plants.length,
      dueCount: dueCount,
      records7Days: records7Days,
      completionRate: completionRate,
      recentActivity: recentActivity
    };
  }

  static buildLast7Days(records: CareRecord[], now: Date = new Date()): DailyCareCount[] {
    let result: DailyCareCount[] = [];
    for (let offset: number = 6; offset >= 0; offset--) {
      let day: Date = DateUtils.addDays(now, -offset);
      let dateText: string = DateUtils.formatDate(day);
      let count: number = 0;
      records.forEach((record: CareRecord) => {
        let recordDate: Date = new Date(record.recordedAt);
        if (!isNaN(recordDate.getTime()) && DateUtils.formatDate(recordDate) === dateText) {
          count += 1;
        }
      });
      result.push({
        date: dateText,
        label: '周' + DateUtils.weekdayLabel(day),
        count: count
      });
    }
    return result;
  }

  static careTypeLabel(careType: string): string {
    if (careType === CareTypeConstants.WATER) {
      return '浇水';
    }
    if (careType === CareTypeConstants.FERTILIZE) {
      return '施肥';
    }
    if (careType === CareTypeConstants.PRUNE) {
      return '修剪';
    }
    if (careType === CareTypeConstants.REPOT) {
      return '换盆';
    }
    return '养护';
  }

  static careTypeIcon(careType: string): string {
    if (careType === CareTypeConstants.WATER) {
      return 'water';
    }
    if (careType === CareTypeConstants.FERTILIZE) {
      return 'fertilize';
    }
    if (careType === CareTypeConstants.PRUNE) {
      return 'prune';
    }
    if (careType === CareTypeConstants.REPOT) {
      return 'repot';
    }
    return 'leaf';
  }

  static careTypeColor(careType: string): string {
    if (careType === CareTypeConstants.WATER) {
      return '#4B88C7';
    }
    if (careType === CareTypeConstants.FERTILIZE) {
      return '#C7873E';
    }
    if (careType === CareTypeConstants.PRUNE) {
      return '#9A6CB5';
    }
    return '#6C8B4D';
  }
}
