import { AppConstants } from '../constants/AppConstants';

@Component
export struct PlantCover {
  @Prop @Watch('onCoverPathChanged') coverPath: string = '';
  @Prop artKey: string = 'generic';
  @Prop coverHeight: number = 140;
  @Prop radius: number = 18;
  @State private imageFailed: boolean = false;
  @State private artScale: number = 1;
  @State private artOffsetY: number = 0;

  onCoverPathChanged(): void {
    this.imageFailed = false;
  }

  aboutToAppear(): void {
    animateTo({
      duration: 2800,
      curve: Curve.EaseInOut,
      iterations: -1,
      playMode: PlayMode.Alternate
    }, () => {
      this.artScale = 1.025;
      this.artOffsetY = -3;
    });
  }

  private artSource(): Resource {
    if (this.artKey === 'cactus') {
      return $r('app.media.plant_art_cactus');
    }
    if (this.artKey === 'snake') {
      return $r('app.media.plant_art_snake');
    }
    if (this.artKey === 'aloe') {
      return $r('app.media.plant_art_aloe');
    }
    if (this.artKey === 'orchid') {
      return $r('app.media.plant_art_orchid');
    }
    if (this.artKey === 'monstera') {
      return $r('app.media.plant_art_monstera');
    }
    if (this.artKey === 'mint') {
      return $r('app.media.plant_art_mint');
    }
    if (this.artKey === 'succulent') {
      return $r('app.media.plant_art_succulent');
    }
    if (this.artKey === 'pothos') {
      return $r('app.media.plant_art_pothos');
    }
    if (this.artKey === 'fern') {
      return $r('app.media.plant_art_fern');
    }
    if (this.artKey === 'flower') {
      return $r('app.media.plant_art_flower');
    }
    return $r('app.media.plant_art_generic');
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Circle()
        .width(this.coverHeight * 0.82)
        .height(this.coverHeight * 0.82)
        .fill('#42FFFFFF')
        .position({ x: this.coverHeight * 0.38, y: -this.coverHeight * 0.38 })
      Circle()
        .width(this.coverHeight * 0.48)
        .height(this.coverHeight * 0.48)
        .fill('#28FFFFFF')
        .position({ x: -this.coverHeight * 0.12, y: this.coverHeight * 0.64 })

      if (this.coverPath.length > 0 && !this.imageFailed) {
        Image(this.coverPath)
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
          .onError(() => {
            this.imageFailed = true;
          })
      } else {
        Image(this.artSource())
          .width('92%')
          .height('92%')
          .objectFit(ImageFit.Contain)
          .scale({ x: this.artScale, y: this.artScale })
          .translate({ y: this.artOffsetY })
          .draggable(false)
      }
    }
    .width('100%')
    .height(this.coverHeight)
    .borderRadius(this.radius)
    .clip(true)
    .backgroundColor(AppConstants.COLOR_LIGHT_GREEN)
    .linearGradient({
      angle: 145,
      colors: [['#EDF4E8', 0], ['#DDEBD8', 0.58], ['#D2E4D0', 1]]
    })
  }
}
