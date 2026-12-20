import { bundleManager, common } from '@kit.AbilityKit';
import { AppHeader } from '../components/AppHeader';
import { AppIcon } from '../components/AppIcon';
import { BottomTabBar } from '../components/BottomTabBar';
import { AppConstants } from '../constants/AppConstants';
import { SettingsRepository } from '../repository/SettingsRepository';
import { PermissionService } from '../service/PermissionService';
import { ReminderService } from '../service/ReminderService';
import { VibrationService } from '../service/VibrationService';

@Entry
@Component
struct Settings {
  @StorageLink('vibrationEnabled') vibrationEnabled: boolean = true;
  @State notificationEnabled: boolean = false;
  @State notificationChecking: boolean = true;
  @State testSending: boolean = false;

  @State version: string = '';

  onPageShow(): void {
    try {
      this.version = bundleManager.getBundleInfoForSelfSync(bundleManager.BundleFlag.GET_BUNDLE_INFO_DEFAULT).versionName;
    } catch (error) {
      this.version = '';
    }
    this.refreshNotificationStatus();
  }

  private context(): common.UIAbilityContext {
    return this.getUIContext().getHostContext() as common.UIAbilityContext;
  }

  async refreshNotificationStatus(): Promise<void> {
    this.notificationChecking = true;
    this.notificationEnabled = await PermissionService.isNotificationEnabled();
    this.notificationChecking = false;
  }

  async toggleVibration(enabled: boolean): Promise<void> {
    this.vibrationEnabled = enabled;
    let repo: SettingsRepository = new SettingsRepository(this.context());
    await repo.setVibrationEnabled(enabled);
    if (enabled) {
      await VibrationService.vibrate(this.context(), 60);
    }
    this.getUIContext().getPromptAction().showToast({
      message: enabled ? '已开启操作振动反馈' : '已关闭操作振动反馈'
    });
  }

  async requestNotification(): Promise<void> {
    let enabled: boolean = await PermissionService.requestNotification(this.context());
    this.notificationEnabled = enabled;
    let repo: SettingsRepository = new SettingsRepository(this.context());
    await repo.setNotificationEnabled(enabled);
    this.getUIContext().getPromptAction().showToast({
      message: enabled ? '通知权限已开启' : '通知权限未开启，系统提醒将无法展示'
    });
  }

  async sendTestReminder(): Promise<void> {
    if (this.testSending) {
      return;
    }
    this.testSending = true;
    let published: boolean = await ReminderService.publishTestReminder(this.context());
    this.testSending = false;
    this.getUIContext().getPromptAction().showToast({
      message: published ? '测试提醒已创建，约 5 秒后出现' : '测试提醒创建失败，请检查通知权限'
    });
    await this.refreshNotificationStatus();
  }

  @Builder
  settingRow(iconName: string, title: string, subtitle: string) {
    Row({ space: 12 }) {
      Stack({ alignContent: Alignment.Center }) {
        AppIcon({ name: iconName, iconSize: 20 })
      }
        .width(38)
        .height(38)
        .backgroundColor('#F1F5EE')
        .borderRadius(12)
      Column({ space: 3 }) {
        Text(title)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppConstants.COLOR_TEXT)
        Text(subtitle)
          .fontSize(10)
          .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
  }

  build() {
    Column() {
      AppHeader({
        title: '设置'
      })

      Scroll() {
        Column({ space: 14 }) {
          Row({ space: 12 }) {
            Image($r('app.media.app_icon'))
              .width(54)
              .height(54)
              .borderRadius(15)
            Column({ space: 3 }) {
              Text('植记 PlantLog')
                .fontSize(17)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppConstants.COLOR_TEXT)
              Text(this.version ? '版本 ' + this.version : '植记')
                .fontSize(10)
                .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(21)

          Column({ space: 15 }) {
            Text('提醒与反馈')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppConstants.COLOR_TEXT)
              .width('100%')

            Row({ space: 8 }) {
              Row() {
                this.settingRow('bell', '通知权限', '浇水提醒与测试通知需要此权限')
              }
              .layoutWeight(1)
              Text(this.notificationChecking ? '检查中' : (this.notificationEnabled ? '已开启' : '未开启'))
                .fontSize(10)
                .fontColor(this.notificationEnabled ? AppConstants.COLOR_PRIMARY : '#B06A2C')
                .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                .backgroundColor(this.notificationEnabled ? AppConstants.COLOR_LIGHT_GREEN :
                  AppConstants.COLOR_SOFT_YELLOW)
                .borderRadius(10)
            }
            .width('100%')
            .onClick(() => {
              this.requestNotification();
            })

            Row({ space: 8 }) {
              Row() {
                this.settingRow('vibration', '振动反馈', '保存养护记录时振动')
              }
              .layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.vibrationEnabled })
                .selectedColor(AppConstants.COLOR_PRIMARY)
                .onChange((enabled: boolean) => {
                  this.toggleVibration(enabled);
                })
            }
            .width('100%')

            Button(this.testSending ? '正在创建…' : '测试提醒（5 秒后发送）')
              .width('100%')
              .height(42)
              .fontSize(12)
              .fontColor(AppConstants.COLOR_PRIMARY_DARK)
              .backgroundColor('#EDF4EA')
              .enabled(!this.testSending)
              .onClick(() => {
                this.sendTestReminder();
              })
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(21)

          Column({ space: 14 }) {
            Text('数据与权限')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppConstants.COLOR_TEXT)
              .width('100%')

            this.settingRow('database', '本机存储', '植物、成长日记与养护记录保存在本机')
            Divider().color(AppConstants.COLOR_LINE)
            this.settingRow('gallery', '照片', '可从相册选择，也可以拍照添加')
            Divider().color(AppConstants.COLOR_LINE)
            this.settingRow('device', '联网', '更新养护知识时使用网络，离线时可查看本地内容')
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(21)


        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 4, bottom: 26 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      BottomTabBar({ activeTab: 'settings' })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppConstants.COLOR_BG)
  }
}
