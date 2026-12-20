import { AppConstants } from '../constants/AppConstants';
import { AppIcon } from './AppIcon';

@Component
export struct EmptyState {
  @Prop iconName: string = 'empty-pot';
  @Prop title: string = '这里还没有内容';
  @Prop description: string = '添加你的第一盆植物，开始记录生长。';
  @Prop actionText: string = '';
  onAction: () => void = () => {
  };

  build() {
    Column({ space: 10 }) {
      Stack({ alignContent: Alignment.Center }) {
        Circle()
          .width(76)
          .height(76)
          .fill(AppConstants.COLOR_LIGHT_GREEN)
        AppIcon({ name: this.iconName, iconSize: 48 })
      }
      .width(84)
      .height(84)
      Text(this.title)
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppConstants.COLOR_TEXT)
      Text(this.description)
        .fontSize(13)
        .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
        .textAlign(TextAlign.Center)
        .lineHeight(20)
      if (this.actionText.length > 0) {
        Button(this.actionText)
          .height(38)
          .fontSize(13)
          .fontColor('#FFFFFF')
          .backgroundColor(AppConstants.COLOR_PRIMARY)
          .margin({ top: 6 })
          .onClick(() => {
            this.onAction();
          })
      }
    }
    .width('100%')
    .padding({ top: 36, bottom: 36, left: 24, right: 24 })
    .borderRadius(20)
    .backgroundColor('#FFFFFF')
  }
}
