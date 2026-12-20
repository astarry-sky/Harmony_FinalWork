import { common } from '@kit.AbilityKit';
import { AppHeader } from '../components/AppHeader';
import { AppIcon } from '../components/AppIcon';
import { BottomTabBar } from '../components/BottomTabBar';
import { AppConstants } from '../constants/AppConstants';
import { LOCAL_TIPS } from '../constants/LocalTips';
import { NetworkTip, TipLoadResult } from '../model/NetworkTip';
import { NetworkTipService } from '../service/NetworkTipService';

@Entry
@Component
struct Knowledge {
  @State tips: NetworkTip[] = LOCAL_TIPS;
  @State loading: boolean = false;
  @State offline: boolean = false;
  @State statusMessage: string = '打开页面后会自动尝试获取网络贴士';
  @StorageLink('lastTipTitle') cachedTipTitle: string = '';
  @StorageLink('lastTipContent') cachedTipContent: string = '';
  @StorageLink('lastTipTag') cachedTipTag: string = '';

  aboutToAppear(): void {
    this.refreshTips();
  }

  private context(): common.UIAbilityContext {
    return this.getUIContext().getHostContext() as common.UIAbilityContext;
  }

  async refreshTips(): Promise<void> {
    if (this.loading) {
      return;
    }
    this.loading = true;
    let result: TipLoadResult = await NetworkTipService.loadTips(this.context());
    this.tips = result.tips;
    this.offline = !result.success;
    this.statusMessage = result.message;
    if (result.success && result.tips.length > 0) {
      this.cachedTipTitle = result.tips[0].title;
      this.cachedTipContent = result.tips[0].content;
      this.cachedTipTag = result.tips[0].tag;
    }
    this.loading = false;
  }

  @Builder
  tipCard(tip: NetworkTip, index: number) {
    Column({ space: 9 }) {
      Row() {
        Text((index + 1).toString().padStart(2, '0'))
          .fontSize(11)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.COLOR_PRIMARY)
        Blank()
        Text(tip.tag)
          .fontSize(10)
          .fontColor(AppConstants.COLOR_PRIMARY_DARK)
          .padding({ left: 9, right: 9, top: 4, bottom: 4 })
          .backgroundColor(AppConstants.COLOR_LIGHT_GREEN)
          .borderRadius(10)
      }
      .width('100%')

      Text(tip.title)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppConstants.COLOR_TEXT)
        .width('100%')
      Text(tip.content)
        .fontSize(12)
        .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
        .lineHeight(20)
        .width('100%')
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(19)
  }

  build() {
    Column() {
      AppHeader({
        title: '养护知识',
        actionText: this.loading ? '加载中' : '刷新',
        actionIcon: 'refresh',
        onAction: () => {
          this.refreshTips();
        }
      })

      Scroll() {
        Column({ space: 14 }) {
          Column({ space: 12 }) {
            Row() {
              Column({ space: 4 }) {
                Text('让养护更简单一点')
                  .fontSize(22)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#FFFFFF')
                Text('每天读一条，植物会用自己的方式回应你')
                  .fontSize(11)
                  .fontColor('#E5F2E0')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Stack({ alignContent: Alignment.Center }) {
                Circle()
                  .width(72)
                  .height(72)
                  .fill('#24FFFFFF')
                AppIcon({ name: 'knowledge-active', iconSize: 42 })
              }
              .width(76)
              .height(76)
            }
            .width('100%')

            Row({ space: 8 }) {
              Row({ space: 5 }) {
                Circle()
                  .width(7)
                  .height(7)
                  .fill(this.offline ? '#E7A34B' : '#7ED18B')
                Text(this.offline ? '离线模式' : '网络已连接')
                  .fontSize(10)
                  .fontColor('#FFFFFF')
              }
              .padding({ left: 9, right: 9, top: 5, bottom: 5 })
              .backgroundColor('#24FFFFFF')
              .borderRadius(11)

              Text(this.statusMessage)
                .fontSize(10)
                .fontColor('#E5F2E0')
                .layoutWeight(1)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .width('100%')
          }
          .width('100%')
          .padding(20)
          .borderRadius(23)
          .linearGradient({
            angle: 135,
            colors: [[AppConstants.COLOR_PRIMARY_DARK, 0], ['#4E8F61', 1]]
          })

          if (this.offline) {
            Row({ space: 8 }) {
              AppIcon({ name: 'warning', iconSize: 16 })
              Text('当前无网络或远程数据不可用，以下为内置本地养护知识。')
                .fontSize(11)
                .fontColor('#8A642A')
                .layoutWeight(1)
            }
            .width('100%')
            .padding(13)
            .backgroundColor(AppConstants.COLOR_SOFT_YELLOW)
            .borderRadius(14)
          }

          Row() {
            Text('精选贴士')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppConstants.COLOR_TEXT)
            Blank()
            Text(this.loading ? '正在更新…' : this.tips.length.toString() + ' 条')
              .fontSize(11)
              .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
          }
          .width('100%')

          if (this.loading) {
            Row({ space: 10 }) {
              LoadingProgress()
                .width(26)
                .height(26)
                .color(AppConstants.COLOR_PRIMARY)
              Text('正在从 GitHub 获取最新贴士…')
                .fontSize(12)
                .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
          }

          ForEach(this.tips, (tip: NetworkTip, index: number) => {
            this.tipCard(tip, index)
          }, (tip: NetworkTip) => tip.id.toString())

          Column({ space: 7 }) {
            Text('提示')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppConstants.COLOR_TEXT)
            Text('网络贴士来源：GitHub 公开数据。请求前会检查默认网络，失败时自动回退到本地知识并提示当前无网络。')
              .fontSize(10)
              .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
              .lineHeight(17)
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(15)
          .backgroundColor('#EDF3EA')
          .borderRadius(16)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 4, bottom: 26 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      BottomTabBar({ activeTab: 'knowledge' })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppConstants.COLOR_BG)
  }
}
