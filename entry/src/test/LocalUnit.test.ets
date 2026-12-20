import { describe, it, expect } from '@ohos/hypium';
import { CareRecord } from '../main/ets/model/CareRecord';
import { NetworkTip } from '../main/ets/model/NetworkTip';
import { Plant } from '../main/ets/model/Plant';
import { DateUtils } from '../main/ets/utils/DateUtils';
import { StatsUtils } from '../main/ets/utils/StatsUtils';
import { TipParser } from '../main/ets/utils/TipParser';
import { PlantVisuals } from '../main/ets/utils/PlantVisuals';

function makePlant(id: number, name: string, lastWateredDate: string, interval: number): Plant {
  return {
    id: id,
    name: name,
    species: '测试品种',
    location: '窗台',
    coverPath: '',
    wateringIntervalDays: interval,
    lastWateredDate: lastWateredDate,
    notes: '',
    reminderEnabled: false,
    reminderHour: 9,
    reminderMinute: 0,
    reminderId: 0,
    createdAt: '2026-11-01T08:00:00.000Z'
  };
}

function makeRecord(id: number, recordedAt: string): CareRecord {
  return {
    id: id,
    plantId: 1,
    careType: 'water',
    note: '',
    recordedAt: recordedAt
  };
}

export default function localUnitTest() {
  describe('DateUtils', () => {
    it('schedulesAcrossLeapMonth', 0, () => {
      let target = DateUtils.reminderDate('2028-02-28', 2, 8, 30, new Date(2028, 1, 28, 12));
      expect(DateUtils.formatDateTime(target)).assertEqual('2028-03-01 08:30');
    });

    it('usesNextAvailableTimeWhenOverdue', 0, () => {
      let now = new Date(2026, 11, 31, 12);
      expect(DateUtils.formatDateTime(DateUtils.reminderDate('2026-12-20', 3, 9, 0, now)))
        .assertEqual('2027-01-01 09:00');
      expect(DateUtils.formatDateTime(DateUtils.reminderDate('2026-12-20', 3, 13, 0, now)))
        .assertEqual('2026-12-31 13:00');
    });

    it('matchesSpecificBeforeGeneral', 0, () => {
      expect(PlantVisuals.artKeyFromText('多肉', '仙人掌')).assertEqual('cactus');
      expect(PlantVisuals.artLabelFromText('小花', '蝴蝶兰')).assertEqual('蝴蝶兰插画');
      expect(PlantVisuals.artKeyFromText('虎皮兰', '')).assertEqual('snake');
    });

    it('formatsAndParsesDate', 0, () => {
      let now: Date = new Date(2026, 11, 6, 14, 30, 0, 0);
      expect(DateUtils.pad2(3)).assertEqual('03');
      expect(DateUtils.formatDate(now)).assertEqual('2026-12-06');
      expect(DateUtils.formatDateTime(now)).assertEqual('2026-12-06 14:30');
      let parsed: Date = DateUtils.parseDate('2026-12-06');
      expect(parsed.getFullYear()).assertEqual(2026);
      expect(parsed.getMonth()).assertEqual(11);
      expect(parsed.getDate()).assertEqual(6);
    });

    it('calculatesWateringSchedule', 0, () => {
      let now: Date = new Date(2026, 11, 6, 10, 0, 0, 0);
      expect(DateUtils.daysSince('2026-12-01', now)).assertEqual(5);
      expect(DateUtils.isDueForWatering('2026-11-30', 7, now)).assertEqual(false);
      expect(DateUtils.isDueForWatering('2026-11-29', 7, now)).assertEqual(true);
      expect(DateUtils.isDueForWatering('2026-12-06', 0, now)).assertEqual(true);
      expect(DateUtils.daysUntilWatering('2026-12-05', 3, now)).assertEqual(2);
      expect(DateUtils.formatDate(DateUtils.nextWateringDate('2026-12-05', 3))).assertEqual('2026-12-08');
    });

    it('formatsRelativeTimeAndGreeting', 0, () => {
      let now: Date = new Date(2026, 11, 6, 10, 0, 0, 0);
      expect(DateUtils.relativeTime('2026-12-06T09:05:00', now)).assertEqual('今天 09:05');
      expect(DateUtils.relativeTime('2026-12-05T18:20:00', now)).assertEqual('昨天 18:20');
      expect(DateUtils.relativeTime('2026-12-01T08:00:00', now)).assertEqual('5 天前');
      expect(DateUtils.greeting(new Date(2026, 11, 6, 8, 0, 0, 0))).assertEqual('早上好');
      expect(DateUtils.greeting(new Date(2026, 11, 6, 20, 0, 0, 0))).assertEqual('晚上好');
    });
  });

  describe('StatsUtils', () => {
    it('countsDuePlantsAndSummary', 0, () => {
      let now: Date = new Date(2026, 11, 6, 10, 0, 0, 0);
      let plants: Plant[] = [
        makePlant(1, '龟背竹', '2026-12-03', 7),
        makePlant(2, '薄荷', '2026-11-28', 7),
        makePlant(3, '桃蛋', '2026-12-01', 3)
      ];
      let records: CareRecord[] = [
        makeRecord(1, '2026-12-05T09:00:00.000Z'),
        makeRecord(2, '2026-12-01T10:00:00.000Z'),
        makeRecord(3, '2026-11-20T10:00:00.000Z'),
        makeRecord(4, 'not-a-date')
      ];
      expect(StatsUtils.countDuePlants(plants, now)).assertEqual(2);
      let stats = StatsUtils.calculate(plants, records, now);
      expect(stats.plantCount).assertEqual(3);
      expect(stats.dueCount).assertEqual(2);
      expect(stats.records7Days).assertEqual(2);
      expect(stats.completionRate).assertEqual(33);
      expect(stats.recentActivity.length > 0).assertEqual(true);
    });

    it('buildsSevenDayChart', 0, () => {
      let now: Date = new Date(2026, 11, 6, 10, 0, 0, 0);
      let records: CareRecord[] = [
        makeRecord(1, '2026-12-01T10:00:00.000Z'),
        makeRecord(2, '2026-12-05T10:00:00.000Z'),
        makeRecord(3, '2026-12-05T11:00:00.000Z')
      ];
      let days = StatsUtils.buildLast7Days(records, now);
      expect(days.length).assertEqual(7);
      expect(days[0].date).assertEqual('2026-11-30');
      expect(days[6].date).assertEqual('2026-12-06');
      expect(days[1].count).assertEqual(1);
      expect(days[5].count).assertEqual(2);
    });
  });

  describe('TipParser', () => {
    it('parsesValidPayload', 0, () => {
      let jsonText: string = '{"tips":[{"id":1,"title":"浇水","content":"见干见湿","tag":"浇水"},' +
        '{"title":"光照","content":"散射光"}]}';
      let result = TipParser.parse(jsonText);
      expect(result.success).assertEqual(true);
      expect(result.tips.length).assertEqual(2);
      expect(result.tips[0].tag).assertEqual('浇水');
      expect(result.tips[1].tag).assertEqual('养护');
      let roundTrip = TipParser.parse(TipParser.stringify(result.tips));
      expect(roundTrip.success).assertEqual(true);
      expect(roundTrip.tips.length).assertEqual(2);
    });

    it('rejectsInvalidPayload', 0, () => {
      expect(TipParser.parse('').success).assertEqual(false);
      expect(TipParser.parse('not json').success).assertEqual(false);
      expect(TipParser.parse('{"items":[]}').success).assertEqual(false);
      expect(TipParser.parse('{"tips":[{"title":"","content":""}]}').success).assertEqual(false);
    });
  });

  describe('PlantVisuals', () => {
    it('matchesIllustrationByPlantNameAndSpecies', 0, () => {
      expect(PlantVisuals.artKeyFromText('仙人掌', '')).assertEqual('cactus');
      expect(PlantVisuals.artKeyFromText('虎尾兰', '')).assertEqual('snake');
      expect(PlantVisuals.artKeyFromText('芦荟', '')).assertEqual('aloe');
      expect(PlantVisuals.artKeyFromText('蝴蝶兰', '')).assertEqual('orchid');
      expect(PlantVisuals.artKeyFromText('龟背竹', '天南星科')).assertEqual('monstera');
      expect(PlantVisuals.artKeyFromText('Mint tea', '薄荷')).assertEqual('mint');
      expect(PlantVisuals.artKeyFromText('桃蛋', '景天科')).assertEqual('succulent');
      expect(PlantVisuals.artKeyFromText('绿萝', '')).assertEqual('pothos');
      expect(PlantVisuals.artKeyFromText('波士顿蕨', '')).assertEqual('fern');
      expect(PlantVisuals.artKeyFromText('茉莉', '')).assertEqual('flower');
      expect(PlantVisuals.artKeyFromText('未知植物', '')).assertEqual('generic');
    });

    it('providesReadableIllustrationLabels', 0, () => {
      expect(PlantVisuals.artLabelFromText('龟背竹', '')).assertEqual('龟背竹插画');
      expect(PlantVisuals.artLabelFromText('薄荷', '')).assertEqual('薄荷插画');
      expect(PlantVisuals.artLabelFromText('桃蛋', '')).assertEqual('多肉插画');
      expect(PlantVisuals.artLabelFromText('未知植物', '')).assertEqual('幼苗插画');
    });
  });
}
