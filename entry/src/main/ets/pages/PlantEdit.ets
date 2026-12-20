import { common } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { AppHeader } from '../components/AppHeader';
import { AppIcon } from '../components/AppIcon';
import { PlantCover } from '../components/PlantCover';
import { AppConstants } from '../constants/AppConstants';
import { Plant, PlantRouteParams } from '../model/Plant';
import { PlantRepository } from '../repository/PlantRepository';
import { CameraService } from '../service/CameraService';
import { PermissionService } from '../service/PermissionService';
import { ReminderService } from '../service/ReminderService';
import { DateUtils } from '../utils/DateUtils';
import { PlantVisuals } from '../utils/PlantVisuals';

function makeHourOptions(): SelectOption[] {
  let options: SelectOption[] = [];
  for (let hour: number = 0; hour < 24; hour++) {
    options.push({ value: DateUtils.pad2(hour) + ' 时' });
  }
  return options;
}

function makeMinuteOptions(): SelectOption[] {
  let options: SelectOption[] = [];
  let values: number[] = [0, 15, 30, 45];
  for (let i: number = 0; i < values.length; i++) {
    options.push({ value: DateUtils.pad2(values[i]) + ' 分' });
  }
  return options;
}

@Entry
@Component
struct PlantEdit {
  @State plantId: number = -1;
  @State name: string = '';
  @State species: string = '';
  @State location: string = '';
  @State coverPath: string = '';
  @State intervalText: string = '5';
  @State notes: string = '';
  @State reminderEnabled: boolean = false;
  @State reminderHour: number = 9;
  @State reminderMinute: number = 0;
  @State reminderId: number = 0;
  @State createdAt: string = '';
  @State lastWateredDate: string = '';
  @State saving: boolean = false;
  @State loading: boolean = true;
  @State errorText: string = '';

  private hourOptions: SelectOption[] = makeHourOptions();
  private minuteOptions: SelectOption[] = makeMinuteOptions();

  aboutToAppear(): void {
    this.initializeForm();
  }

  private context(): common.UIAbilityContext {
    return this.getUIContext().getHostContext() as common.UIAbilityContext;
  }

  async initializeForm(): Promise<void> {
    let params: PlantRouteParams = router.getParams() as PlantRouteParams;
    if (params !== undefined && params !== null && params.plantId !== undefined) {
      this.plantId = params.plantId;
    }
    let now: Date = new Date();
    this.lastWateredDate = DateUtils.formatDate(now);
    this.createdAt = now.toISOString();
    if (this.plantId > 0) {
      try {
        let repo: PlantRepository = new PlantRepository(this.context());
        let plant: Plant | null = await repo.findById(this.plantId);
        if (plant !== null) {
          this.name = plant.name;
          this.species = plant.species;
          this.location = plant.location;
          this.coverPath = plant.coverPath;
          this.intervalText = plant.wateringIntervalDays.toString();
          this.notes = plant.notes;
          this.reminderEnabled = plant.reminderEnabled;
          this.reminderHour = plant.reminderHour;
          this.reminderMinute = plant.reminderMinute;
          this.reminderId = plant.reminderId;
          this.createdAt = plant.createdAt;
          this.lastWateredDate = plant.lastWateredDate;
        }
      } catch (error) {
        this.getUIContext().getPromptAction().showToast({ message: '植物信息读取失败' });
      }
    }
    this.loading = false;
  }

  async takePhoto(): Promise<void> {
    let context: common.UIAbilityContext = this.context();
    let granted: boolean = await PermissionService.requestCamera(context);
    if (!granted) {
      this.getUIContext().getPromptAction().showToast({
        message: '相机权限未授权，可点击右侧“相册”选择封面'
      });
      return;
    }
    try {
      let path: string = await CameraService.takePhoto(context);
      if (path.length > 0) {
        this.coverPath = path;
        this.getUIContext().getPromptAction().showToast({ message: '封面已更新' });
      }
    } catch (error) {
      this.getUIContext().getPromptAction().showToast({ message: '相机不可用，请改用相册选择' });
    }
  }

  async pickAlbum(): Promise<void> {
    try {
      let path: string = await CameraService.pickFromAlbum(this.context());
      if (path.length > 0) {
        this.coverPath = path;
        this.getUIContext().getPromptAction().showToast({ message: '封面已更新' });
      }
    } catch (error) {
      this.getUIContext().getPromptAction().showToast({ message: '图片选择失败' });
    }
  }

  validate(): boolean {
    if (this.name.trim().length === 0) {
      this.errorText = '请填写植物名称';
      return false;
    }
    if (this.location.trim().length === 0) {
      this.errorText = '请填写摆放位置';
      return false;
    }
    let interval: number = Number(this.intervalText);
    if (!Number.isInteger(interval) || interval < 1 || interval > 90) {
      this.errorText = '浇水周期需为 1 到 90 的整数天数';
      return false;
    }
    this.errorText = '';
    return true;
  }

  async save(): Promise<void> {
    if (this.saving || !this.validate()) {
      return;
    }
    this.saving = true;
    let context: common.UIAbilityContext = this.context();
    try {
      let repo: PlantRepository = new PlantRepository(context);
      let oldId = this.reminderId;
      let isNew = this.plantId <= 0;
      let plant: Plant = {
        id: this.plantId,
        name: this.name.trim(),
        species: this.species.trim().length > 0 ? this.species.trim() : '未填写品种',
        location: this.location.trim(),
        coverPath: this.coverPath,
        wateringIntervalDays: Number(this.intervalText),
        lastWateredDate: this.lastWateredDate,
        notes: this.notes.trim(),
        reminderEnabled: false,
        reminderHour: this.reminderHour,
        reminderMinute: this.reminderMinute,
        reminderId: 0,
        createdAt: this.createdAt
      };

      if (isNew) {
        plant.id = await repo.insert(plant);
        this.plantId = plant.id;
      }
      let message = isNew ? '植物已加入植物角' : '植物档案已保存';
      if (this.reminderEnabled) {
        let next = await ReminderService.createWateringReminder(plant, context);
        if (next > 0) {
          plant.reminderEnabled = true;
          plant.reminderId = next;
          message = '已保存，下次浇水提醒已安排';
        } else {
          message = '档案已保存，提醒创建失败，请检查权限';
        }
      }
      try {
        await repo.update(plant);
      } catch (error) {
        await ReminderService.cancelReminder(plant.reminderId);
        throw new Error('档案更新失败');
      }
      if (oldId !== plant.reminderId) {
        await ReminderService.cancelReminder(oldId);
      }
      this.getUIContext().getPromptAction().showToast({ message: message });
      router.back();
    } catch (error) {
      this.errorText = '保存失败，请稍后重试';
    } finally {
      this.saving = false;
    }
  }

  @Builder
  labelText(text: string, required: boolean) {
    Row({ space: 3 }) {
      Text(text)
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppConstants.COLOR_TEXT)
      if (required) {
        Text('*')
          .fontSize(13)
          .fontColor('#C84B4B')
      }
    }
    .width('100%')
    .margin({ bottom: 7 })
  }

  @Builder
  formCard() {
    Column({ space: 15 }) {
      Column() {
        this.labelText('植物名称', true)
        TextInput({ text: this.name, placeholder: '例如：龟背竹' })
          .height(46)
          .fontSize(14)
          .backgroundColor('#F6F8F4')
          .borderRadius(13)
          .padding({ left: 13, right: 13 })
          .onChange((value: string) => {
            this.name = value;
          })
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')

      Column() {
        this.labelText('品种 / 科属', false)
        TextInput({ text: this.species, placeholder: '例如：天南星科 · 龟背竹' })
          .height(46)
          .fontSize(14)
          .backgroundColor('#F6F8F4')
          .borderRadius(13)
          .padding({ left: 13, right: 13 })
          .onChange((value: string) => {
            this.species = value;
          })
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')

      Column() {
        this.labelText('摆放位置', true)
        TextInput({ text: this.location, placeholder: '例如：客厅飘窗' })
          .height(46)
          .fontSize(14)
          .backgroundColor('#F6F8F4')
          .borderRadius(13)
          .padding({ left: 13, right: 13 })
          .onChange((value: string) => {
            this.location = value;
          })
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')

      Column() {
        this.labelText('浇水周期（天）', true)
        TextInput({ text: this.intervalText, placeholder: '1 - 90' })
          .type(InputType.Number)
          .height(46)
          .fontSize(14)
          .backgroundColor('#F6F8F4')
          .borderRadius(13)
          .padding({ left: 13, right: 13 })
          .onChange((value: string) => {
            this.intervalText = value;
          })
        Row({ space: 8 }) {
          ForEach(['2', '5', '7', '14'], (days: string) => {
            Text(days + ' 天')
              .fontSize(11)
              .fontColor(this.intervalText === days ? '#FFFFFF' : AppConstants.COLOR_PRIMARY)
              .padding({ left: 11, right: 11, top: 6, bottom: 6 })
              .backgroundColor(this.intervalText === days ? AppConstants.COLOR_PRIMARY : '#EEF5EB')
              .borderRadius(12)
              .onClick(() => {
                this.intervalText = days;
              })
          }, (days: string) => days)
        }
        .width('100%')
        .margin({ top: 8 })
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')

      Column() {
        this.labelText('养护备注', false)
        TextArea({ text: this.notes, placeholder: '记录光照、土壤、叶片状态或注意事项…' })
          .height(94)
          .fontSize(13)
          .backgroundColor('#F6F8F4')
          .borderRadius(13)
          .padding(12)
          .onChange((value: string) => {
            this.notes = value;
          })
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(21)
  }

  @Builder
  reminderCard() {
    Column({ space: 13 }) {
      Row() {
        Column({ space: 2 }) {
          Text('按周期浇水提醒')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppConstants.COLOR_TEXT)
          Text('到期提醒一次，浇水后自动安排下一次')
            .fontSize(11)
            .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Toggle({ type: ToggleType.Switch, isOn: this.reminderEnabled })
          .selectedColor(AppConstants.COLOR_PRIMARY)
          .onChange((enabled: boolean) => {
            this.reminderEnabled = enabled;
          })
      }
      .width('100%')

      if (this.reminderEnabled) {
        Row({ space: 10 }) {
          Column({ space: 5 }) {
            Text('提醒时间')
              .fontSize(11)
              .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
            Select(this.hourOptions)
              .selected(this.reminderHour)
              .value(DateUtils.pad2(this.reminderHour) + ' 时')
              .height(40)
              .font({ size: 13 })
              .backgroundColor('#F6F8F4')
              .onSelect((index: number) => {
                this.reminderHour = index;
              })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Column({ space: 5 }) {
            Text('分钟')
              .fontSize(11)
              .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
            Select(this.minuteOptions)
              .selected(this.reminderMinute / 15)
              .value(DateUtils.pad2(this.reminderMinute) + ' 分')
              .height(40)
              .font({ size: 13 })
              .backgroundColor('#F6F8F4')
              .onSelect((index: number) => {
                this.reminderMinute = index * 15;
              })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('100%')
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
        title: this.plantId > 0 ? '编辑植物' : '添加植物',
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
          Column({ space: 14 }) {
            Column({ space: 10 }) {
              Text('植物封面')
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppConstants.COLOR_TEXT)
                .width('100%')
              PlantCover({
                coverPath: this.coverPath,
                artKey: PlantVisuals.artKeyFromText(this.name, this.species),
                coverHeight: 185,
                radius: 19
              })
              Row({ space: 5 }) {
                AppIcon({ name: 'leaf', iconSize: 14 })
                Text(this.coverPath.length > 0 ? '当前使用你上传的照片' :
                  '未上传照片 · 已匹配' + PlantVisuals.artLabelFromText(this.name, this.species))
                  .fontSize(10)
                  .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
              }
              .width('100%')
              Row({ space: 10 }) {
                Row({ space: 5 }) {
                  AppIcon({ name: 'camera', iconSize: 16 })
                  Text('相机拍摄')
                    .fontSize(12)
                    .fontColor(AppConstants.COLOR_TEXT)
                }
                .layoutWeight(1)
                .height(40)
                .justifyContent(FlexAlign.Center)
                .backgroundColor('#EEF5EB')
                .borderRadius(13)
                .onClick(() => {
                  this.takePhoto();
                })

                Row({ space: 5 }) {
                  AppIcon({ name: 'gallery', iconSize: 16 })
                  Text('相册选择')
                    .fontSize(12)
                    .fontColor(AppConstants.COLOR_TEXT)
                }
                .layoutWeight(1)
                .height(40)
                .justifyContent(FlexAlign.Center)
                .backgroundColor('#EEF5EB')
                .borderRadius(13)
                .onClick(() => {
                  this.pickAlbum();
                })

                if (this.coverPath.length > 0) {
                  Text('移除')
                    .fontSize(12)
                    .fontColor('#B05252')
                    .height(40)
                    .padding({ left: 10, right: 10 })
                    .onClick(() => {
                      this.coverPath = '';
                    })
                }
              }
              .width('100%')
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(21)

            this.formCard()
            this.reminderCard()

            if (this.errorText.length > 0) {
              Text(this.errorText)
                .fontSize(12)
                .fontColor('#C84B4B')
                .width('100%')
                .padding({ left: 4 })
            }
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 4, bottom: 18 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)

        Row({ space: 12 }) {
          Button('取消')
            .layoutWeight(1)
            .height(48)
            .fontColor(AppConstants.COLOR_TEXT)
            .backgroundColor('#E9EEE7')
            .onClick(() => {
              router.back();
            })
          Button(this.saving ? '正在保存…' : '保存植物')
            .layoutWeight(1.7)
            .height(48)
            .fontColor('#FFFFFF')
            .backgroundColor(this.saving ? '#8EB39A' : AppConstants.COLOR_PRIMARY)
            .enabled(!this.saving)
            .onClick(() => {
              this.save();
            })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 10, bottom: 12 })
        .backgroundColor('#FFFFFF')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppConstants.COLOR_BG)
  }
}
