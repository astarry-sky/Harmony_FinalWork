import { AppConstants } from '../constants/AppConstants';
import { AppIcon } from './AppIcon';

@Component
export struct StatTile {
  @Prop label: string = '';
  @Prop value: string = '';
  @Prop unit: string = '';
  @Prop iconName: string = 'leaf';
  @Prop tint: string = AppConstants.COLOR_LIGHT_GREEN;

  build() {
    Column({ space: 5 }) {
      Row() {
        Stack({ alignContent: Alignment.Center }) {
          Circle()
            .width(30)
            .height(30)
            .fill(this.tint)
          AppIcon({ name: this.iconName, iconSize: 18 })
        }
        .width(30)
        .height(30)
        Blank()
        Text(this.label)
          .fontSize(12)
          .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
      }
      .width('100%')

      Row({ space: 2 }) {
        Text(this.value)
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.COLOR_TEXT)
        Text(this.unit)
          .fontSize(11)
          .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
          .margin({ top: 9 })
      }
      .width('100%')
    }
    .padding(14)
    .borderRadius(18)
    .backgroundColor('#FFFFFF')
    .border({ width: 1, color: this.tint })
    .layoutWeight(1)
  }
}
