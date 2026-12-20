import { AppConstants } from '../constants/AppConstants';
import { Plant } from '../model/Plant';
import { DateUtils } from '../utils/DateUtils';
import { PlantVisuals } from '../utils/PlantVisuals';
import { AppIcon } from './AppIcon';
import { PlantCover } from './PlantCover';

@Component
export struct PlantCard {
  @Prop plant: Plant;
  onOpen: (plant: Plant) => void = () => {
  };
  onWater: (plant: Plant) => void = () => {
  };
  @State private cardOpacity: number = 0;
  @State private cardOffset: number = 14;
  @State private cardScale: number = 1;

  aboutToAppear(): void {
    animateTo({ duration: 300, curve: Curve.EaseOut }, () => {
      this.cardOpacity = 1;
      this.cardOffset = 0;
    });
  }

  private due(): boolean {
    return DateUtils.isDueForWatering(this.plant.lastWateredDate, this.plant.wateringIntervalDays);
  }

  private statusText(): string {
    if (this.due()) {
      return '今天该浇水';
    }
    let days: number = DateUtils.daysUntilWatering(this.plant.lastWateredDate, this.plant.wateringIntervalDays);
    return days.toString() + ' 天后浇水';
  }

  build() {
    Column({ space: 10 }) {
      Stack({ alignContent: Alignment.TopEnd }) {
        PlantCover({
          coverPath: this.plant.coverPath,
          artKey: PlantVisuals.artKey(this.plant),
          coverHeight: 124,
          radius: 17
        })
        Text(this.statusText())
          .fontSize(10)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.due() ? '#FFFFFF' : AppConstants.COLOR_PRIMARY_DARK)
          .padding({ left: 9, right: 9, top: 5, bottom: 5 })
          .backgroundColor(this.due() ? AppConstants.COLOR_WARNING : '#EAF4E7')
          .borderRadius(12)
          .margin(8)
      }
      .width('100%')

      Column({ space: 3 }) {
        Text(this.plant.name)
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppConstants.COLOR_TEXT)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.plant.location + ' · ' + this.plant.species)
          .fontSize(11)
          .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')

      Row() {
        Row({ space: 1 }) {
          Text('详情')
            .fontSize(12)
            .fontColor(AppConstants.COLOR_PRIMARY)
            .fontWeight(FontWeight.Medium)
          AppIcon({ name: 'chevron', iconSize: 11 })
        }
          .onClick(() => {
            this.onOpen(this.plant);
          })
        Blank()
        Row({ space: 3 }) {
          AppIcon({ name: 'water-light', iconSize: 13 })
          Text('浇水')
            .fontSize(12)
            .fontColor('#FFFFFF')
            .fontWeight(FontWeight.Medium)
        }
        .padding({ left: 10, right: 10, top: 6, bottom: 6 })
        .backgroundColor(AppConstants.COLOR_PRIMARY)
        .borderRadius(13)
        .onClick(() => {
          this.onWater(this.plant);
        })
      }
      .width('100%')
    }
    .padding(10)
    .backgroundColor('#FFFFFF')
    .borderRadius(20)
    .shadow({ radius: 14, color: '#0D1E3A2B', offsetX: 0, offsetY: 5 })
    .opacity(this.cardOpacity)
    .translate({ y: this.cardOffset })
    .scale({ x: this.cardScale, y: this.cardScale })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        animateTo({ duration: 120, curve: Curve.EaseOut }, () => {
          this.cardScale = 0.985;
        });
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        animateTo({ duration: 180, curve: Curve.EaseOut }, () => {
          this.cardScale = 1;
        });
      }
    })
  }
}
