import { WidgetService } from '../service/WidgetService';
import { CareService } from '../service/CareService';
import { common } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { AppHeader } from '../components/AppHeader';
import { AppIcon } from '../components/AppIcon';
import { BottomTabBar } from '../components/BottomTabBar';
import { EmptyState } from '../components/EmptyState';
import { PlantCard } from '../components/PlantCard';
import { StatTile } from '../components/StatTile';
import { AppConstants, CareTypeConstants, RouteConstants } from '../constants/AppConstants';
import { LOCAL_TIPS } from '../constants/LocalTips';
import { CareRecord, CareStats } from '../model/CareRecord';
import { Plant } from '../model/Plant';
import { CareRecordRepository } from '../repository/CareRecordRepository';
import { PlantRepository } from '../repository/PlantRepository';
import { VibrationService } from '../service/VibrationService';
import { DateUtils } from '../utils/DateUtils';
import { StatsUtils } from '../utils/StatsUtils';

@Entry
@Component
struct Index {
  @State plants: Plant[] = [];
  @State records: CareRecord[] = [];
  @State loading: boolean = true;
  @State private heroScale: number = 1;
  @State stats: CareStats = {
    plantCount: 0,
    dueCount: 0,
    records7Days: 0,
    completionRate: 0,
    recentActivity: ''
  };
  @StorageLink('lastTipTitle') cachedTipTitle: string = '';
  @StorageLink('lastTipContent') cachedTipContent: string = '';
  @StorageLink('lastTipTag') cachedTipTag: string = '';

  aboutToAppear(): void {
    animateTo({
      duration: 3200,
      curve: Curve.EaseInOut,
      iterations: -1,
      playMode: PlayMode.Alternate
    }, () => {
      this.heroScale = 1.045;
    });
  }

  onPageShow(): void {
    this.loadData();
  }

  async loadData(): Promise<void> {
    let context: common.UIAbilityContext =
      this.getUIContext().getHostContext() as common.UIAbilityContext;
    try {
      let plantRepo: PlantRepository = new PlantRepository(context);
      let recordRepo: CareRecordRepository = new CareRecordRepository(context);
      this.plants = await plantRepo.listAll();
      this.records = await recordRepo.listAll();
      this.stats = StatsUtils.calculate(this.plants, this.records);
      WidgetService.refresh(this.plants);
    } catch (error) {
      this.getUIContext().getPromptAction().showToast({ message: '数据加载失败，请稍后重试' });
    } finally {
      this.loading = false;
    }
  }

  duePlants(): Plant[] {
    return this.plants.filter((plant: Plant) =>
      DateUtils.isDueForWatering(plant.lastWateredDate, plant.wateringIntervalDays));
  }

  tipTitle(): string {
    return this.cachedTipTitle.length > 0 ? this.cachedTipTitle : LOCAL_TIPS[0].title;
  }

  tipContent(): string {
    return this.cachedTipContent.length > 0 ? this.cachedTipContent : LOCAL_TIPS[0].content;
  }

  tipTag(): string {
    return this.cachedTipTag.length > 0 ? this.cachedTipTag : LOCAL_TIPS[0].tag;
  }

  openPlant(plant: Plant): void {
    router.pushUrl({ url: RouteConstants.PLANT_DETAIL, params: { plantId: plant.id } });
  }

  openAdd(): void {
    router.pushUrl({ url: RouteConstants.PLANT_EDIT });
  }

  @State query: string = '';

  private matches(): Plant[] {
    let term = this.query.trim().toLowerCase();
    return this.plants.filter((p: Plant) => (p.name + ' ' + p.species + ' ' + p.location).toLowerCase().includes(term));
  }

  async waterPlant(plant: Plant): Promise<void> {
    let context: common.UIAbilityContext =
      this.getUIContext().getHostContext() as common.UIAbilityContext;
    try {
      let warning = await CareService.save(context, plant.id, CareTypeConstants.WATER, '首页快捷浇水');
      if (warning.length > 0) {
        this.getUIContext().getPromptAction().showToast({ message: warning });
        await this.loadData();
        return;
      }
      await VibrationService.vibrate(context);
      this.getUIContext().getPromptAction().showToast({ message: '已为「' + plant.name + '」记录浇水' });
      await this.loadData();
    } catch (error) {
      this.getUIContext().getPromptAction().showToast({ message: '浇水记录保存失败' });
    }
  }

  @Builder
  heroPanel() {
    Column({ space: 14 }) {
      Row() {
        Column({ space: 4 }) {
          Text(DateUtils.formatDate(new Date()))
            .fontSize(13)
            .fontColor('#DFF0D9')
          Text(this.plants.length.toString() + ' 盆植物')
            .fontSize(26)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
        Stack({ alignContent: Alignment.Center }) {
          Circle()
            .width(90)
            .height(90)
            .fill('#1EFFFFFF')
          Image($r('app.media.plant_art_generic'))
            .width(88)
            .height(88)
            .objectFit(ImageFit.Contain)
            .scale({ x: this.heroScale, y: this.heroScale })
            .draggable(false)
        }
        .width(94)
        .height(94)
      }
      .width('100%')

      Row({ space: 10 }) {
        Column({ space: 2 }) {
          Text(this.stats.dueCount.toString())
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
          Text('今日待浇水')
            .fontSize(11)
            .fontColor('#DFF0D9')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Divider()
          .vertical(true)
          .height(34)
          .color('#55FFFFFF')

        Column({ space: 2 }) {
          Text(this.stats.completionRate.toString() + '%')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
          Text('无需浇水占比')
            .fontSize(11)
            .fontColor('#DFF0D9')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')
      .padding(14)
      .backgroundColor('#24FFFFFF')
      .borderRadius(15)
    }
    .width('100%')
    .padding(20)
    .borderRadius(24)
    .linearGradient({
      angle: 135,
      colors: [[AppConstants.COLOR_PRIMARY_DARK, 0], [AppConstants.COLOR_PRIMARY, 0.55], ['#5B9E68', 1]]
    })
  }

  @Builder
  tipPanel() {
    Column({ space: 9 }) {
      Row() {
        Row({ space: 6 }) {
          AppIcon({ name: 'tip', iconSize: 16 })
          Text('今日养护贴士')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppConstants.COLOR_TEXT)
        }
        Blank()
        Text(this.tipTag())
          .fontSize(10)
          .fontColor(AppConstants.COLOR_PRIMARY_DARK)
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .backgroundColor(AppConstants.COLOR_LIGHT_GREEN)
          .borderRadius(10)
      }
      .width('100%')

      Text(this.tipTitle())
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppConstants.COLOR_TEXT)
        .width('100%')
      Text(this.tipContent())
        .fontSize(12)
        .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
        .lineHeight(19)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
      Row({ space: 2 }) {
        Text('查看更多养护知识')
          .fontSize(11)
          .fontColor(AppConstants.COLOR_PRIMARY)
        AppIcon({ name: 'chevron', iconSize: 11 })
      }
      .width('100%')
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(20)
    .onClick(() => {
      router.pushUrl({ url: RouteConstants.KNOWLEDGE });
    })
  }

  @Builder
  sectionTitle() {
    Row() {
      Text('植物角')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppConstants.COLOR_TEXT)
      Text(this.plants.length.toString())
        .fontSize(11)
        .fontColor(AppConstants.COLOR_PRIMARY)
        .padding({ left: 7, right: 7, top: 3, bottom: 3 })
        .backgroundColor(AppConstants.COLOR_LIGHT_GREEN)
        .borderRadius(9)
        .margin({ left: 7 })
      Blank()
      Row({ space: 3 }) {
        AppIcon({ name: 'add', iconSize: 15 })
        Text('添加')
          .fontSize(12)
          .fontColor(AppConstants.COLOR_PRIMARY)
      }
        .onClick(() => {
          this.openAdd();
        })
    }
    .width('100%')
  }

  build() {
    Column() {
      AppHeader({
        title: '植记',
        subtitle: DateUtils.greeting(),
        actionText: '新植物',
        actionIcon: 'add',
        onAction: () => {
          this.openAdd();
        }
      })

      Scroll() {
        Column({ space: 16 }) {
          this.heroPanel()

          Row({ space: 8 }) {
            StatTile({
              label: '我的植物',
              value: this.stats.plantCount.toString(),
              unit: '盆',
              iconName: 'empty-pot',
              tint: '#DEEBDD'
            })
            StatTile({
              label: '7 天养护',
              value: this.stats.records7Days.toString(),
              unit: '次',
              iconName: 'notebook',
              tint: '#E8E2D3'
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

          this.tipPanel()

          this.sectionTitle()

          if (this.loading) {
            Column({ space: 10 }) {
              LoadingProgress()
                .width(36)
                .height(36)
                .color(AppConstants.COLOR_PRIMARY)
              Text('正在读取植物数据…')
                .fontSize(12)
                .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
            }
            .width('100%')
            .padding(36)
          } else if (this.plants.length === 0) {
            EmptyState({
              iconName: 'empty-pot',
              title: '植物角还是空的',
              description: '添加第一盆植物，设置浇水周期并开始记录。',
              actionText: '添加植物',
              onAction: () => {
                this.openAdd();
              }
            })
          } else {
            Search({ placeholder: '搜索名称、品种或位置', value: this.query })
              .backgroundColor('#FFFFFF').onChange((value: string) => { this.query = value; })
            if (this.matches().length === 0) {
              Text('没有匹配的植物').fontColor('#627966')
            }
            Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
              ForEach(this.matches(), (plant: Plant) => {
                Column() {
                  PlantCard({
                    plant: plant,
                    onOpen: (item: Plant) => {
                      this.openPlant(item);
                    },
                    onWater: (item: Plant) => {
                      this.waterPlant(item);
                    }
                  })
                }
                .width('48.5%')
                .margin({ bottom: 14 })
              }, (plant: Plant) => plant.id.toString())
            }
            .width('100%')
          }

          if (this.duePlants().length > 0) {
            Column({ space: 8 }) {
              Text('今天需要特别照顾')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppConstants.COLOR_TEXT)
                .width('100%')
              ForEach(this.duePlants(), (plant: Plant) => {
                Row({ space: 10 }) {
                  AppIcon({ name: 'water', iconSize: 20 })
                  Column({ space: 2 }) {
                    Text(plant.name)
                      .fontSize(13)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(AppConstants.COLOR_TEXT)
                    Text('已 ' + DateUtils.daysSince(plant.lastWateredDate).toString() + ' 天未浇水')
                      .fontSize(11)
                      .fontColor(AppConstants.COLOR_WARNING)
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                  Text('去浇水')
                    .fontSize(11)
                    .fontColor('#FFFFFF')
                    .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                    .backgroundColor(AppConstants.COLOR_WARNING)
                    .borderRadius(12)
                    .onClick(() => {
                      this.waterPlant(plant);
                    })
                }
                .width('100%')
                .padding(12)
                .backgroundColor(AppConstants.COLOR_SOFT_YELLOW)
                .borderRadius(15)
              }, (plant: Plant) => plant.id.toString())
            }
            .width('100%')
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 4, bottom: 24 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      BottomTabBar({ activeTab: 'home' })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppConstants.COLOR_BG)
  }
}
