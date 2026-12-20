let storage = new LocalStorage();

@Entry(storage)
@Component
struct PlantToday {
  @LocalStorageProp('title') title: string = '今日养护';
  @LocalStorageProp('detail') detail: string = '打开植物角';

  build() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Image($r('app.media.plant_art_aloe')).width(56).height(56).margin(6)
      Column({ space: 6 }) {
        Text('植记').fontColor('#52775E').fontSize(14)
        Blank()
        Text(this.title).fontSize(19).fontWeight(FontWeight.Bold).fontColor('#214831')
        Text(this.detail).fontSize(12).fontColor('#4B7053').maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
      }.width('100%').height('100%').padding(16).alignItems(HorizontalAlign.Start)
    }.width('100%').height('100%').backgroundColor('#E7F1DE')
    .onClick(() => {
      postCardAction(this, { action: 'router', abilityName: 'EntryAbility' })
    })
  }
}
