import { router } from '@kit.ArkUI';
import { AppConstants, RouteConstants } from '../constants/AppConstants';
import { AppIcon } from './AppIcon';

interface TabItem {
  key: string;
  label: string;
  iconBase: string;
  route: string;
}

@Component
export struct BottomTabBar {
  @Prop activeTab: string = 'home';

  private tabs: TabItem[] = [
    { key: 'home', label: '首页', iconBase: 'home', route: RouteConstants.HOME },
    { key: 'stats', label: '统计', iconBase: 'stats', route: RouteConstants.STATISTICS },
    { key: 'knowledge', label: '知识', iconBase: 'knowledge', route: RouteConstants.KNOWLEDGE },
    { key: 'settings', label: '设置', iconBase: 'settings', route: RouteConstants.SETTINGS }
  ];

  build() {
    Row() {
      ForEach(this.tabs, (item: TabItem) => {
        Column({ space: 3 }) {
          Stack({ alignContent: Alignment.Center }) {
            AppIcon({
              name: this.activeTab === item.key ? item.iconBase + '-active' : item.iconBase + '-inactive',
              iconSize: 23
            })
          }
          .height(26)
          .scale({
            x: this.activeTab === item.key ? 1.08 : 1,
            y: this.activeTab === item.key ? 1.08 : 1
          })
          .translate({ y: this.activeTab === item.key ? -1 : 0 })
          .animation({ duration: 200, curve: Curve.EaseOut })
          Text(item.label)
            .fontSize(11)
            .fontWeight(this.activeTab === item.key ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(this.activeTab === item.key ? AppConstants.COLOR_PRIMARY :
              AppConstants.COLOR_TEXT_SECONDARY)
        }
        .layoutWeight(1)
        .height(54)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          if (this.activeTab !== item.key) {
            router.replaceUrl({ url: item.route });
          }
        })
      }, (item: TabItem) => item.key)
    }
    .width('100%')
    .padding({ left: 8, right: 8, top: 4, bottom: 8 })
    .backgroundColor('#FFFFFF')
    .border({ width: { top: 0.5 }, color: AppConstants.COLOR_LINE })
  }
}
