import { Plant } from '../model/Plant';
import { CareRecord } from '../model/CareRecord';
import { DateUtils } from '../utils/DateUtils';
import { StatsUtils } from '../utils/StatsUtils';

@Component
export struct CareCalendar {
  @Prop plants: Plant[];
  @Prop records: CareRecord[];
  @State selected: string = DateUtils.formatDate(new Date());
  private week: string[] = ['一', '二', '三', '四', '五', '六', '日'];

  private move(delta: number): void {
    let day = DateUtils.parseDate(this.selected);
    this.selected = DateUtils.formatDate(new Date(day.getFullYear(), day.getMonth() + delta, 1));
  }

  private cells(): string[] {
    let day = DateUtils.parseDate(this.selected);
    let first = new Date(day.getFullYear(), day.getMonth(), 1);
    let offset = (first.getDay() + 6) % 7;
    let count = new Date(day.getFullYear(), day.getMonth() + 1, 0).getDate();
    let cells: string[] = [];
    for (let i = -offset; i < count; i++) {
      cells.push(i < 0 ? '' : DateUtils.formatDate(DateUtils.addDays(first, i)));
    }
    return cells;
  }

  private events(): Map<string, string[]> {
    let result = new Map<string, string[]>();
    let names = new Map<number, string>();
    this.plants.forEach((p: Plant) => {
      names.set(p.id, p.name);
      let next = DateUtils.formatDate(DateUtils.nextWateringDate(p.lastWateredDate, p.wateringIntervalDays));
      let today = DateUtils.formatDate(new Date());
      let key = next < today ? today : next;
      let items: string[] = result.get(key) ?? [];
      items.push(p.name + (next < today ? ' · 已逾期' : ' · 计划浇水'));
      result.set(key, items);
    });
    this.records.forEach((record: CareRecord) => {
      let key = DateUtils.formatDate(new Date(record.recordedAt));
      let items: string[] = result.get(key) ?? [];
      items.push((names.get(record.plantId) ?? '植物') + ' · ' + StatsUtils.careTypeLabel(record.careType) +
        (record.note ? '  ' + record.note : ''));
      result.set(key, items);
    });
    return result;
  }

  @Builder
  grid(events: Map<string, string[]>) {
    Flex({ wrap: FlexWrap.Wrap }) {
      ForEach(this.week, (label: string) => {
        Text(label).fontSize(12).fontColor('#65816B').width('14.28%').textAlign(TextAlign.Center)
      })
      ForEach(this.cells(), (day: string) => {
        Column() {
          Text(day.slice(8)).fontSize(14).fontColor(day === this.selected ? '#FFFFFF' : '#214831')
          Circle().width(5).height(5).fill(day === this.selected ? '#FFFFFF' : '#397854')
            .opacity(events.has(day) ? 1 : 0)
        }.width('14.28%').height(39).justifyContent(FlexAlign.Center).borderRadius(14)
          .backgroundColor(day === this.selected ? '#397854' : Color.Transparent)
          .onClick(() => { if (day) { this.selected = day; } })
      }, (day: string, index: number) => day + index.toString() + this.selected + events.has(day).toString())
    }.width('100%')
    Text(this.selected + '  ·  ' + (events.has(this.selected) ? '养护记录与计划' : '暂无记录或计划'))
      .fontColor('#627966').fontSize(13)
    ForEach(events.get(this.selected) ?? [], (line: string) => {
      Text(line).fontSize(14).fontColor('#214831')
    }, (line: string, index: number) => line + index.toString())
  }

  build() {
    Column({ space: 10 }) {
      Row({ space: 12 }) {
        Text('养护日历').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#214831')
        Blank()
        Text('‹').fontSize(25).padding(5).onClick(() => { this.move(-1); })
        Text(this.selected.slice(0, 7)).fontSize(14)
        Text('›').fontSize(25).padding(5).onClick(() => { this.move(1); })
      }.width('100%')
      this.grid(this.events())
      Text('圆点表示记录或下次浇水计划 · 回到今天').fontSize(12).fontColor('#397854')
        .onClick(() => { this.selected = DateUtils.formatDate(new Date()); })
    }.width('100%').padding(16).alignItems(HorizontalAlign.Start).backgroundColor('#FFFFFF').borderRadius(20)
  }
}
