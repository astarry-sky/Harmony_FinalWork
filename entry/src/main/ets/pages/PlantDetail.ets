import { GrowthJournal } from '../components/GrowthJournal';
import { CareService } from '../service/CareService';
import { common } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { AppHeader } from '../components/AppHeader';
import { AppIcon } from '../components/AppIcon';
import { CareTimeline } from '../components/CareTimeline';
import { PlantCover } from '../components/PlantCover';
import { AppConstants, CareTypeConstants, RouteConstants } from '../constants/AppConstants';
import { CareRecord } from '../model/CareRecord';
import { Plant, PlantRouteParams } from '../model/Plant';
import { CareRecordRepository } from '../repository/CareRecordRepository';
import { PlantRepository } from '../repository/PlantRepository';
import { ReminderService } from '../service/ReminderService';
import { VibrationService } from '../service/VibrationService';
import { DateUtils } from '../utils/DateUtils';
import { PlantVisuals } from '../utils/PlantVisuals';

function emptyPlant(): Plant {
  return {
    id: -1,
    name: '',
    species: '',
    location: '',
    coverPath: '',
    wateringIntervalDays: 1,
    lastWateredDate: DateUtils.formatDate(new Date()),
    notes: '',
    reminderEnabled: false,
    reminderHour: 9,
    reminderMinute: 0,
    reminderId: 0,
    createdAt: new Date().toISOString()
  };
}

@Entry
@Component
struct PlantDetail {
  @State plantId: number = -1;
  @State plant: Plant = emptyPlant();
  @State records: CareRecord[] = [];
  @State loaded: boolean = false;
  private loadSequence: number = 0;

  aboutToAppear(): void {
    let params: PlantRouteParams = router.getParams() as PlantRouteParams;
    if (params !== undefined && params !== null && params.plantId !== undefined) {
      this.plantId = params.plantId;
    }
  }

  onPageShow(): void {
    this.loadData();
  }

  private context(): common.UIAbilityContext {
    return this.getUIContext().getHostContext() as common.UIAbilityContext;
  }

  async loadData(): Promise<void> {
    if (this.plantId < 0) {
      router.back();
      return;
    }
    this.loadSequence += 1;
    let sequence: number = this.loadSequence;
    try {
      let plantRepo: PlantRepository = new PlantRepository(this.context());
      let recordRepo: CareRecordRepository = new CareRecordRepository(this.context());
      let plant: Plant | null = await plantRepo.findById(this.plantId);
      let records: CareRecord[] = await recordRepo.listByPlant(this.plantId);
      if (sequence !== this.loadSequence) {
        return;
      }
      if (plant === null) {
        this.getUIContext().getPromptAction().showToast({ message: '植物不存在或已被删除' });
        router.back();
        return;
      }
      this.plant = plant;
      this.records = records;
      this.loaded = true;
    } catch (error) {
      this.getUIContext().getPromptAction().showToast({ message: '详情加载失败' });
    }
  }

  private isDue(): boolean {
    return DateUtils.isDueForWatering(this.plant.lastWateredDate, this.plant.wateringIntervalDays);
  }

  async waterNow(): Promise<void> {
    try {
      let warning = await CareService.save(this.context(), this.plant.id, CareTypeConstants.WATER, '从植物详情页完成浇水');
      if (warning.length > 0) {
        this.getUIContext().getPromptAction().showToast({ message: warning });
        await this.loadData();
        return;
      }
      await VibrationService.vibrate(this.context());
      this.getUIContext().getPromptAction().showToast({ message: '浇水完成，状态已更新' });
      await this.loadData();
    } catch (error) {
      this.getUIContext().getPromptAction().showToast({ message: '操作失败，请重试' });
    }
  }

  confirmDelete(): void {
    AlertDialog.show({
      title: '删除植物',
      message: '将同时删除「' + this.plant.name + '」的成长日记和全部养护记录，此操作不可恢复。',
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '确认删除',
        fontColor: '#C84B4B',
        action: () => {
          this.deletePlant();
        }
      }
    });
  }

  async deletePlant(): Promise<void> {
    try {
      await ReminderService.cancelReminder(this.plant.reminderId);
      let plantRepo: PlantRepository = new PlantRepository(this.context());
      let recordRepo: CareRecordRepository = new CareRecordRepository(this.context());
      await recordRepo.deleteByPlant(this.plant.id);
      await plantRepo.deleteById(this.plant.id);
      this.getUIContext().getPromptAction().showToast({ message: '植物已删除' });
      router.back();
    } catch (error) {
      this.getUIContext().getPromptAction().showToast({ message: '删除失败，请重试' });
    }
  }

  @Builder
  actionButton(iconName: string, label: string, background: string, action: () => void) {
    Column({ space: 6 }) {
      AppIcon({ name: iconName, iconSize: 22 })
      Text(label)
        .fontSize(11)
        .fontColor(AppConstants.COLOR_TEXT)
        .fontWeight(FontWeight.Medium)
    }
    .layoutWeight(1)
    .padding({ top: 12, bottom: 12 })
    .backgroundColor(background)
    .borderRadius(16)
    .onClick(() => {
      action();
    })
  }

  build() {
    Column() {
      AppHeader({
        title: '植物详情',
        showBack: true,
        actionText: '编辑',
        actionIcon: 'edit',
        onAction: () => {
          router.pushUrl({ url: RouteConstants.PLANT_EDIT, params: { plantId: this.plant.id } });
        }
      })

      if (!this.loaded) {
        Column({ space: 12 }) {
          LoadingProgress()
            .width(40)
            .height(40)
            .color(AppConstants.COLOR_PRIMARY)
          Text('正在打开植物档案…')
            .fontSize(13)
            .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
        }
        .layoutWeight(1)
        .width('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 16 }) {
            Stack({ alignContent: Alignment.BottomStart }) {
              PlantCover({
                coverPath: this.plant.coverPath,
                artKey: PlantVisuals.artKey(this.plant),
                coverHeight: 235,
                radius: 24
              })
              Row({ space: 8 }) {
                Text(this.isDue() ? '今天该浇水' : '养护状态良好')
                  .fontSize(11)
                  .fontColor('#FFFFFF')
                  .padding({ left: 11, right: 11, top: 6, bottom: 6 })
                  .backgroundColor(this.isDue() ? AppConstants.COLOR_WARNING : '#CC2F7D4D')
                  .borderRadius(13)
                Text(this.plant.location)
                  .fontSize(11)
                  .fontColor('#FFFFFF')
                  .padding({ left: 11, right: 11, top: 6, bottom: 6 })
                  .backgroundColor('#AA203128')
                  .borderRadius(13)
              }
              .padding(14)
            }
            .width('100%')

            Column({ space: 8 }) {
              Text(this.plant.name)
                .fontSize(27)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppConstants.COLOR_TEXT)
              Text(this.plant.species)
                .fontSize(13)
                .fontColor(AppConstants.COLOR_PRIMARY)
              if (this.plant.notes.length > 0) {
                Text(this.plant.notes)
                  .fontSize(12)
                  .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
                  .lineHeight(19)
                  .margin({ top: 3 })
              }
            }
            .alignItems(HorizontalAlign.Start)
            .width('100%')
            .padding({ left: 4, right: 4 })

            Row() {
              Column({ space: 3 }) {
                Text('浇水周期')
                  .fontSize(11)
                  .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
                Text(this.plant.wateringIntervalDays.toString() + ' 天')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppConstants.COLOR_TEXT)
                Text('浇水周期')
                  .fontSize(10)
                  .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Divider()
                .vertical(true)
                .height(42)
                .color(AppConstants.COLOR_LINE)
              Column({ space: 3 }) {
                Text('上次浇水')
                  .fontSize(11)
                  .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
                Text(DateUtils.formatMonthDay(this.plant.lastWateredDate))
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppConstants.COLOR_TEXT)
                Text(DateUtils.daysSince(this.plant.lastWateredDate).toString() + ' 天前')
                  .fontSize(10)
                  .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Divider()
                .vertical(true)
                .height(42)
                .color(AppConstants.COLOR_LINE)
              Column({ space: 3 }) {
                Text('下次浇水')
                  .fontSize(11)
                  .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
                Text(DateUtils.formatMonthDay(DateUtils.formatDate(
                  DateUtils.nextWateringDate(this.plant.lastWateredDate,
                    this.plant.wateringIntervalDays))))
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppConstants.COLOR_TEXT)
                Text(this.isDue() ? '已经到期' : '再等等')
                  .fontSize(10)
                  .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(20)

            Row({ space: 8 }) {
              this.actionButton('water', '浇水', '#E4F0E3', () => {
                this.waterNow();
              })
              this.actionButton('notebook', '记养护', '#FFF1DC', () => {
                router.pushUrl({ url: RouteConstants.CARE_RECORDS, params: { plantId: this.plant.id } });
              })
              this.actionButton('edit', '编辑', '#E7EDF5', () => {
                router.pushUrl({ url: RouteConstants.PLANT_EDIT, params: { plantId: this.plant.id } });
              })
              this.actionButton('delete', '删除', '#F8E9E9', () => {
                this.confirmDelete();
              })
            }
            .width('100%')

            if (this.plant.reminderEnabled) {
              Row({ space: 10 }) {
                AppIcon({ name: 'bell', iconSize: 21 })
                Column({ space: 2 }) {
                  Text('按周期浇水提醒')
                    .fontSize(13)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(AppConstants.COLOR_TEXT)
                  Text('到期日 ' + DateUtils.pad2(this.plant.reminderHour) + ':' +
                    DateUtils.pad2(this.plant.reminderMinute) + ' 提醒你检查土壤')
                    .fontSize(11)
                    .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
              }
              .width('100%')
              .padding(14)
              .backgroundColor(AppConstants.COLOR_SOFT_BLUE)
              .borderRadius(17)
            }

            GrowthJournal({ plantId: this.plant.id })

            Row() {
              Text('养护时间线')
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppConstants.COLOR_TEXT)
              Blank()
              Text(this.records.length.toString() + ' 条记录')
                .fontSize(11)
                .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
            }
            .width('100%')
            .padding({ top: 4 })

            Column() {
              CareTimeline({ records: this.records })
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 16, bottom: 2 })
            .backgroundColor('#FFFFFF')
            .borderRadius(20)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 4, bottom: 28 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppConstants.COLOR_BG)
  }
}
