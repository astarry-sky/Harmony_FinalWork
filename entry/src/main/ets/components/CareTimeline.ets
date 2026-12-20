import { AppConstants } from '../constants/AppConstants';
import { CareRecord } from '../model/CareRecord';
import { DateUtils } from '../utils/DateUtils';
import { StatsUtils } from '../utils/StatsUtils';
import { AppIcon } from './AppIcon';
import { EmptyState } from './EmptyState';

@Component
export struct CareTimeline {
  @Prop records: CareRecord[] = [];
  @Prop compact: boolean = false;

  build() {
    if (this.records.length === 0) {
      Column() {
        EmptyState({
          iconName: 'notebook',
          title: '还没有养护记录',
          description: '浇水、施肥、修剪或换盆后，都可以在这里留下记录。',
          actionText: ''
        })
      }
      .width('100%')
    } else {
      Column({ space: 0 }) {
        ForEach(this.records, (record: CareRecord, index: number) => {
          Row({ space: 12 }) {
            Column() {
              AppIcon({ name: StatsUtils.careTypeIcon(record.careType), iconSize: 20 })
              if (index < this.records.length - 1) {
                Divider()
                  .vertical(true)
                  .height(this.compact ? 28 : 40)
                  .strokeWidth(1)
                  .color(AppConstants.COLOR_LINE)
              }
            }
            .width(34)
            .alignItems(HorizontalAlign.Center)

            Column({ space: 4 }) {
              Row() {
                Text(StatsUtils.careTypeLabel(record.careType))
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(StatsUtils.careTypeColor(record.careType))
                Blank()
                Text(DateUtils.relativeTime(record.recordedAt))
                  .fontSize(11)
                  .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
              }
              .width('100%')

              Text(record.note.length > 0 ? record.note : '完成了一次' + StatsUtils.careTypeLabel(record.careType))
                .fontSize(12)
                .fontColor(AppConstants.COLOR_TEXT_SECONDARY)
                .lineHeight(18)
                .width('100%')
                .maxLines(this.compact ? 1 : 3)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .padding({ bottom: this.compact ? 12 : 18 })
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)
        }, (record: CareRecord) => record.id.toString())
      }
      .width('100%')
    }
  }
}
