import { CareService } from '../service/CareService';
import { common } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { AppHeader } from '../components/AppHeader';
import { AppIcon } from '../components/AppIcon';
import { CareTimeline } from '../components/CareTimeline';
import { AppConstants, CareTypeConstants } from '../constants/AppConstants';
import { CareRecord } from '../model/CareRecord';
import { CareRecordRouteParams, Plant } from '../model/Plant';
import { CareRecordRepository } from '../repository/CareRecordRepository';
import { PlantRepository } from '../repository/PlantRepository';
import { VibrationService } from '../service/VibrationService';
import { DateUtils } from '../utils/DateUtils';

interface CareTypeOption {
  key: string;
  label: string;
  iconName: string;
  background: string;
}

@Entry
@Component
struct CareRecords {
  @State plantId: number = -1;
  @State plantName: string = '植物';
  @State records: CareRecord[] = [];
  @State selectedType: string = CareTypeConstants.WATER;
  @State note: string = '';
  @State saving: boolean = false;
  @State loading: boolean = true;
  private options: CareTypeOption[] = [
    { key: CareTypeConstants.WATER, label: '浇水', iconName: 'water', background: '#E4F0F3' },
    { key: CareTypeConstants.FERTILIZE, label: '施肥', iconName: 'fertilize', background: '#FFF0DC' },
    { key: CareTypeConstants.PRUNE, label: '修剪', iconName: 'prune', background: '#F0E8F5' },
    { key: CareTypeConstants.REPOT, label: '换盆', iconName: 'repot', background: '#EAF1E4' }
  ];

  aboutToAppear(): void {
    this.loadData();
  }

  private context(): common.UIAbilityContext {
    return this.getUIContext().getHostContext() as common.UIAbilityContext;
  }

  async loadData(): Promise<void> {
    let params: CareRecordRouteParams = router.getParams() as CareRecordRouteParams;
    if (params === undefined || params === null || params.plantId === undefined) {
      this.getUIContext().getPromptAction().showToast({ message: '缺少植物参数' });
      router.back();
      return;
    }
    this.plantId = params.plantId;
    try {
      let plantRepo: PlantRepository = new PlantRepository(this.context());
      let recordRepo: CareRecordRepository = new CareRecordRepository(this.context());
      let plant: Plant | null = await plantRepo.findById(this.plantId);
      if (plant !== null) {
        this.plantName = plant.name;
      }
      this.records = await recordRepo.listByPlant(this.plantId);
    } catch (error) {
      this.getUIContext().getPromptAction().showToast({ message: '养护记录加载失败' });
    } finally {
      this.loading = false;
    }
  }

  async saveRecord(): Promise<void> {
    if (this.saving || this.plantId < 0) {
      return;
    }
    this.saving = true;
    try {
      let warning = await CareService.save(this.context(), this.plantId, this.selectedType, this.note.trim());
      if (warning.length > 0) {
        this.getUIContext().getPromptAction().showToast({ message: warning });
        await this.loadData();
        return;
      }
      await VibrationService.vibrate(this.context());
      this.note = '';
      this.getUIContext().getPromptAction().showToast({ message: '养护记录已保存' });
      await this.loadData();
    } catch (error) {
      this.getUIContext().getPromptAction().showToast({ message: '保存失败，请重试' });
    } finally {
      this.saving = false;
    }
  }

  @Builder
  typeOption(option: CareTypeOption) {
    Column({ space: 5 }) {
      AppIcon({ name: option.iconName, iconSize: 24 })
      Text(option.label)
        .fontSize(12)
        .fontWeight(this.selectedType === option.key ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.selectedType === option.key ? AppConstants.COLOR_PRIMARY_DARK :
          AppConstants.COLOR_TEXT_SECONDARY)
    }
    .layoutWeight(1)
    .height(72)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.selectedType === option.key ? option.background : '#F6F8F4')
    .border({
      width: this.selectedType === option.key ? 1.5 : 0,
      color: AppConstants.COLOR_PRIMARY
    })
    .borderRadius(16)
    .onClick(() => {
      this.selectedType = option.key;
    })
  }

  build() {
    Column() {
      AppHeader({
        title: '养护记录',
        subtitle: this.plantName,
        showBack: true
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
          Column({ space: 15 }) {
            Column({ space: 14 }) {
              Row() {
                Text('今天做了什么？')
                  .fontSize(17)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppConstants.COLOR_TEXT)
                Blank()
                Text(DateUtils.formatMonthDay(new Date().toISOString()))
                  .fontSize(11)
                  .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
              }
              .width('100%')

              Row({ space: 8 }) {
                ForEach(this.options, (option: CareTypeOption) => {
                  this.typeOption(option)
                }, (option: CareTypeOption) => option.key)
              }
              .width('100%')

              TextArea({ text: this.note, placeholder: '补充备注，例如：浇透水 / 剪去黄叶 / 换到 12cm 花盆…' })
                .height(90)
                .fontSize(13)
                .backgroundColor('#F6F8F4')
                .borderRadius(14)
                .padding(12)
                .onChange((value: string) => {
                  this.note = value;
                })

              Button(this.saving ? '正在保存…' : '保存这条记录')
                .width('100%')
                .height(46)
                .fontSize(14)
                .fontColor('#FFFFFF')
                .backgroundColor(this.saving ? '#8EB39A' : AppConstants.COLOR_PRIMARY)
                .enabled(!this.saving)
                .onClick(() => {
                  this.saveRecord();
                })
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(21)

            Row() {
              Text('历史记录')
                .fontSize(17)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppConstants.COLOR_TEXT)
              Blank()
              Text(this.records.length.toString() + ' 条')
                .fontSize(11)
                .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
            }
            .width('100%')

            Column() {
              CareTimeline({ records: this.records })
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 16, bottom: 2 })
            .backgroundColor('#FFFFFF')
            .borderRadius(21)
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
