import { CareCalendar } from '../components/CareCalendar';
import { common } from '@kit.AbilityKit';
import { AppHeader } from '../components/AppHeader';
import { AppIcon } from '../components/AppIcon';
import { BottomTabBar } from '../components/BottomTabBar';
import { StatTile } from '../components/StatTile';
import { AppConstants } from '../constants/AppConstants';
import { CareRecord, CareStats, DailyCareCount } from '../model/CareRecord';
import { Plant } from '../model/Plant';
import { CareRecordRepository } from '../repository/CareRecordRepository';
import { PlantRepository } from '../repository/PlantRepository';
import { DateUtils } from '../utils/DateUtils';
import { StatsUtils } from '../utils/StatsUtils';

@Entry
@Component
struct Statistics {
  @State plants: Plant[] = [];
  @State records: CareRecord[] = [];
  @State dailyCounts: DailyCareCount[] = [];
  @State loading: boolean = true;
  @State stats: CareStats = {
    plantCount: 0,
    dueCount: 0,
    records7Days: 0,
    completionRate: 0,
    recentActivity: ''
  };

  onPageShow(): void {
    this.loadData();
  }

  private context(): common.UIAbilityContext {
    return this.getUIContext().getHostContext() as common.UIAbilityContext;
  }

  async loadData(): Promise<void> {
    try {
      let plantRepo: PlantRepository = new PlantRepository(this.context());
      let recordRepo: CareRecordRepository = new CareRecordRepository(this.context());
      this.plants = await plantRepo.listAll();
      this.records = await recordRepo.listAll();
      this.stats = StatsUtils.calculate(this.plants, this.records);
      this.dailyCounts = StatsUtils.buildLast7Days(this.records);
    } catch (error) {
      this.getUIContext().getPromptAction().showToast({ message: '统计数据加载失败' });
    } finally {
      this.loading = false;
    }
  }

  private maxCount(): number {
    let max: number = 1;
    this.dailyCounts.forEach((item: DailyCareCount) => {
      if (item.count > max) {
        max = item.count;
      }
    });
    return max;
  }

  private barHeight(count: number): number {
    if (count === 0) {
      return 6;
    }
    return 16 + Math.round((count / this.maxCount()) * 82);
  }

  private plantName(plantId: number): string {
    for (let i: number = 0; i < this.plants.length; i++) {
      if (this.plants[i].id === plantId) {
        return this.plants[i].name;
      }
    }
    return '植物';
  }

  private recentRecords(): CareRecord[] {
    return this.records.length > 5 ? this.records.slice(0, 5) : this.records;
  }

  @Builder
  chart() {
    Column({ space: 13 }) {
      Row() {
        Column({ space: 2 }) {
          Text('近 7 天养护次数')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppConstants.COLOR_TEXT)
          Text('每天完成记录后，柱状图会自动更新')
            .fontSize(10)
            .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Text(this.stats.records7Days.toString() + ' 次')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.COLOR_PRIMARY)
      }
      .width('100%')

      Row() {
        ForEach(this.dailyCounts, (item: DailyCareCount) => {
          Column({ space: 6 }) {
            Text(item.count.toString())
              .fontSize(10)
              .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
            Column() {
              Column()
                .width(18)
                .height(this.barHeight(item.count))
                .borderRadius(9)
                .backgroundColor(item.count > 0 ? AppConstants.COLOR_PRIMARY : '#DDE7DB')
            }
            .height(102)
            .justifyContent(FlexAlign.End)
            Text(item.label)
              .fontSize(10)
              .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
          }
          .layoutWeight(1)
        }, (item: DailyCareCount) => item.date)
      }
      .width('100%')
      .alignItems(VerticalAlign.Bottom)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(21)
  }

  @Builder
  recentPanel() {
    Column({ space: 10 }) {
      Row() {
        Text('最近养护')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.COLOR_TEXT)
        Blank()
        Text(this.stats.recentActivity)
          .fontSize(10)
          .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
          .maxLines(1)
      }
      .width('100%')

      if (this.recentRecords().length === 0) {
        Text('暂无养护记录，完成一次浇水后会显示在这里。')
          .fontSize(12)
          .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
          .width('100%')
          .padding({ top: 12, bottom: 12 })
      } else {
        ForEach(this.recentRecords(), (record: CareRecord) => {
          Row({ space: 10 }) {
            Stack({ alignContent: Alignment.Center }) {
              AppIcon({ name: StatsUtils.careTypeIcon(record.careType), iconSize: 19 })
            }
              .width(34)
              .height(34)
              .backgroundColor('#F3F6F1')
              .borderRadius(11)
            Column({ space: 2 }) {
              Text(this.plantName(record.plantId) + ' · ' + StatsUtils.careTypeLabel(record.careType))
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppConstants.COLOR_TEXT)
              Text(record.note.length > 0 ? record.note : '完成养护')
                .fontSize(10)
                .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            Text(DateUtils.relativeTime(record.recordedAt))
              .fontSize(10)
              .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
          }
          .width('100%')
          .padding({ top: 7, bottom: 7 })
        }, (record: CareRecord) => record.id.toString())
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(21)
  }

  build() {
    Column() {
      AppHeader({
        title: '养护统计',
        subtitle: '养护日历和近期记录'
      })

      if (this.loading) {
        Column() {
          LoadingProgress()
            .width(38)
            .height(38)
            .color(AppConstants.COLOR_PRIMARY)
        }
        .layoutWeight(1)
        .width('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 14 }) {
            Column({ space: 13 }) {
              Row() {
                Column({ space: 3 }) {
                  Text('当前无需浇水占比')
                    .fontSize(12)
                    .fontColor('#DFF0D9')
                  Text(this.stats.completionRate.toString() + '%')
                    .fontSize(38)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#FFFFFF')
                }
                .alignItems(HorizontalAlign.Start)
                Blank()
                Column({ space: 2 }) {
                  AppIcon({ name: 'leaf-light', iconSize: 42 })
                  Text(this.stats.dueCount === 0 ? '全部植物状态良好' : '还有 ' + this.stats.dueCount.toString() + ' 盆待浇水')
                    .fontSize(10)
                    .fontColor('#E7F2E2')
                }
                .alignItems(HorizontalAlign.End)
              }
              .width('100%')

              Progress({ value: this.stats.completionRate, total: 100, type: ProgressType.Linear })
                .width('100%')
                .height(7)
                .color('#FFFFFF')
                .backgroundColor('#33FFFFFF')
                .borderRadius(4)
            }
            .width('100%')
            .padding(20)
            .borderRadius(23)
            .linearGradient({
              angle: 135,
              colors: [[AppConstants.COLOR_PRIMARY_DARK, 0], [AppConstants.COLOR_PRIMARY, 1]]
            })

            Row({ space: 8 }) {
              StatTile({
                label: '植物总数',
                value: this.stats.plantCount.toString(),
                unit: '盆',
                iconName: 'empty-pot',
                tint: '#DEEBDD'
              })
              StatTile({
                label: '待浇水',
                value: this.stats.dueCount.toString(),
                unit: '盆',
                iconName: 'water',
                tint: '#DDE8F1'
              })
            }
            .width('100%')

            Row({ space: 8 }) {
              StatTile({
                label: '7 天养护记录',
                value: this.stats.records7Days.toString(),
                unit: '次',
                iconName: 'notebook',
                tint: '#E8E2D3'
              })
              StatTile({
                label: '无需浇水占比',
                value: this.stats.completionRate.toString(),
                unit: '%',
                iconName: 'check',
                tint: '#E3E7E1'
              })
            }
            .width('100%')

            CareCalendar({ plants: this.plants, records: this.records })
            this.chart()
            this.recentPanel()
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 4, bottom: 26 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }

      BottomTabBar({ activeTab: 'stats' })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppConstants.COLOR_BG)
  }
}
