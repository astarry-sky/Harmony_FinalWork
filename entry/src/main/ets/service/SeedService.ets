import { CareTypeConstants } from '../constants/AppConstants';
import { CareRecord } from '../model/CareRecord';
import { Plant } from '../model/Plant';
import { CareRecordRepository } from '../repository/CareRecordRepository';
import { PlantRepository } from '../repository/PlantRepository';
import { DateUtils } from '../utils/DateUtils';

export class SeedService {
  static async seed(context: Context): Promise<void> {
    let plantRepo: PlantRepository = new PlantRepository(context);
    let recordRepo: CareRecordRepository = new CareRecordRepository(context);
    let now: Date = new Date();
    let createdAt: string = now.toISOString();

    let monstera: Plant = {
      id: 0,
      name: '龟背竹',
      species: '天南星科 · 龟背竹',
      location: '客厅飘窗',
      coverPath: '',
      wateringIntervalDays: 5,
      lastWateredDate: DateUtils.daysAgoString(2, now),
      notes: '喜欢明亮的散射光，每周转动一次花盆。',
      reminderEnabled: false,
      reminderHour: 9,
      reminderMinute: 0,
      reminderId: 0,
      createdAt: createdAt
    };
    let monsteraId: number = await plantRepo.insert(monstera);

    let mint: Plant = {
      id: 0,
      name: '薄荷',
      species: '唇形科 · 薄荷',
      location: '厨房窗台',
      coverPath: '',
      wateringIntervalDays: 2,
      lastWateredDate: DateUtils.daysAgoString(4, now),
      notes: '叶片变软就说明缺水，喜欢通风和充足光照。',
      reminderEnabled: false,
      reminderHour: 8,
      reminderMinute: 30,
      reminderId: 0,
      createdAt: DateUtils.formatDateTime(now)
    };
    let mintId: number = await plantRepo.insert(mint);

    let succulent: Plant = {
      id: 0,
      name: '桃蛋',
      species: '景天科 · 桃蛋多肉',
      location: '书房桌面',
      coverPath: '',
      wateringIntervalDays: 12,
      lastWateredDate: DateUtils.daysAgoString(5, now),
      notes: '耐旱怕积水，土壤完全干透后再浇。',
      reminderEnabled: false,
      reminderHour: 10,
      reminderMinute: 0,
      reminderId: 0,
      createdAt: DateUtils.formatDateTime(DateUtils.addDays(now, -1))
    };
    let succulentId: number = await plantRepo.insert(succulent);

    let records: CareRecord[] = [
      { id: 0, plantId: monsteraId, careType: CareTypeConstants.WATER, note: '浇透水，托盘无积水',
        recordedAt: DateUtils.dateTimeDaysAgo(2, 9, 10, now) },
      { id: 0, plantId: monsteraId, careType: CareTypeConstants.PRUNE, note: '剪去一片发黄老叶',
        recordedAt: DateUtils.dateTimeDaysAgo(5, 18, 20, now) },
      { id: 0, plantId: mintId, careType: CareTypeConstants.WATER, note: '清晨补水 200ml',
        recordedAt: DateUtils.dateTimeDaysAgo(4, 8, 35, now) },
      { id: 0, plantId: mintId, careType: CareTypeConstants.PRUNE, note: '摘心促进分枝',
        recordedAt: DateUtils.dateTimeDaysAgo(3, 19, 5, now) },
      { id: 0, plantId: succulentId, careType: CareTypeConstants.FERTILIZE, note: '稀释多肉营养液',
        recordedAt: DateUtils.dateTimeDaysAgo(1, 10, 15, now) },
      { id: 0, plantId: succulentId, careType: CareTypeConstants.WATER, note: '沿盆边少量浇水',
        recordedAt: DateUtils.dateTimeDaysAgo(5, 9, 50, now) },
      { id: 0, plantId: monsteraId, careType: CareTypeConstants.FERTILIZE, note: '生长季薄肥一次',
        recordedAt: DateUtils.dateTimeDaysAgo(6, 16, 30, now) }
    ];
    for (let i: number = 0; i < records.length; i++) {
      await recordRepo.insert(records[i]);
    }
  }
}
