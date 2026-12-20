import { router } from '@kit.ArkUI';
import { AppConstants } from '../constants/AppConstants';
import { AppIcon } from './AppIcon';

@Component
export struct AppHeader {
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop showBack: boolean = false;
  @Prop actionText: string = '';
  @Prop actionIcon: string = 'leaf';
  onAction: () => void = () => {
  };

  build() {
    Row({ space: 10 }) {
      if (this.showBack) {
        Stack({ alignContent: Alignment.Center }) {
          AppIcon({ name: 'back', iconSize: 24 })
        }
          .width(38)
          .height(40)
          .onClick(() => {
            router.back();
          })
      } else {
        Stack({ alignContent: Alignment.Center }) {
          AppIcon({ name: 'leaf', iconSize: 23 })
        }
        .width(40)
        .height(40)
        .borderRadius(13)
        .backgroundColor(AppConstants.COLOR_LIGHT_GREEN)
      }

      Column({ space: 2 }) {
        Text(this.title)
          .fontSize(this.showBack ? 20 : 24)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.COLOR_TEXT)
        if (this.subtitle.length > 0) {
          Text(this.subtitle)
            .fontSize(12)
            .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
            .maxLines(1)
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      if (this.actionText.length > 0) {
        Row({ space: 5 }) {
          AppIcon({ name: this.actionIcon, iconSize: 16 })
          Text(this.actionText)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppConstants.COLOR_PRIMARY)
        }
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .backgroundColor(AppConstants.COLOR_LIGHT_GREEN)
          .borderRadius(16)
          .onClick(() => {
            this.onAction();
          })
      }
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 12, bottom: 10 })
  }
}
