import { common } from '@kit.AbilityKit';
import { CameraService } from '../service/CameraService';
import { PermissionService } from '../service/PermissionService';
import { DatabaseManager } from '../database/DatabaseManager';
import { DateUtils } from '../utils/DateUtils';

interface EntryData {
  id: number;
  photo: string;
  body: string;
  stamp: string;
}

@Component
export struct GrowthJournal {
  @Prop plantId: number;
  @State entries: EntryData[] = [];
  @State body: string = '';
  @State photo: string = '';
  @State editing: boolean = false;
  @State busy: boolean = false;
  @State expanded: boolean = false;

  private context(): common.UIAbilityContext {
    return this.getUIContext().getHostContext() as common.UIAbilityContext;
  }

  aboutToAppear(): void {
    this.load();
  }

  private async load(): Promise<void> {
    try {
      let db = await DatabaseManager.getInstance().initialize(this.context());
      let rows = await db.querySql('SELECT id, photo, body, stamp FROM journal WHERE plantId=? ORDER BY id DESC',
        [this.plantId]);
      let entries: EntryData[] = [];
      try {
        while (rows.goToNextRow()) {
          entries.push({ id: rows.getLong(0), photo: rows.getString(1), body: rows.getString(2), stamp: rows.getString(3) });
        }
      } finally {
        rows.close();
      }
      this.entries = entries;
    } catch (error) {
      this.getUIContext().getPromptAction().showToast({ message: '日记读取失败' });
    }
  }

  private async pick(camera: boolean): Promise<void> {
    if (this.busy) {
      return;
    }
    this.busy = true;
    try {
      let context = this.context();
      if (camera && !await PermissionService.requestCamera(context)) {
        this.getUIContext().getPromptAction().showToast({ message: '未授权相机，可从相册选择' });
        return;
      }
      let path = camera ? await CameraService.takePhoto(context) : await CameraService.pickFromAlbum(context);
      if (path) {
        this.photo = path;
      }
    } catch (error) {
      this.getUIContext().getPromptAction().showToast({ message: '未添加照片' });
    } finally {
      this.busy = false;
    }
  }

  private async save(): Promise<void> {
    if (this.busy || (!this.photo && !this.body.trim())) {
      return;
    }
    this.busy = true;
    try {
      let db = await DatabaseManager.getInstance().initialize(this.context());
      await db.insert('journal', { plantId: this.plantId, body: this.body.trim(),
        photo: this.photo, stamp: DateUtils.formatDateTime(new Date()) });
      this.body = '';
      this.photo = '';
      this.editing = false;
      await this.load();
    } catch (error) {
      this.getUIContext().getPromptAction().showToast({ message: '日记未保存，请重试' });
    } finally {
      this.busy = false;
    }
  }

  build() {
    Column({ space: 12 }) {
      Row() {
        Text('成长日记').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#214831')
        Blank()
        Button(this.editing ? '收起' : '写日记').fontSize(13).height(32).backgroundColor('#397854')
          .onClick(() => { this.editing = !this.editing; })
      }.width('100%')
      if (this.editing) {
        TextArea({ placeholder: '今天有什么新变化？', text: this.body }).maxLength(400)
          .onChange((v: string) => { this.body = v; })
        if (this.photo.length > 0) {
          Image(this.photo).height(155).width('100%').borderRadius(12)
          Text('移除照片').onClick(() => { this.photo = ''; })
        }
        Row({ space: 16 }) {
          Text('拍照').fontColor('#397854').onClick(() => { this.pick(true); })
          Text('相册').fontColor('#397854').onClick(() => { this.pick(false); })
          Blank()
          Button('保存').backgroundColor('#397854').height(34)
            .enabled(!this.busy && (this.body.trim().length > 0 || this.photo.length > 0))
            .onClick(() => { this.save(); })
        }.width('100%')
      } else if (this.entries.length === 0) {
        Text('用一张照片或一句话，记录第一片新叶。').fontColor('#627966').fontSize(13)
      }
      ForEach(this.expanded ? this.entries : this.entries.slice(0, 2), (item: EntryData) => {
        Text(item.stamp).fontColor('#627966').fontSize(12)
        if (item.photo.length > 0) {
          Image(item.photo).width('100%').height(190).objectFit(ImageFit.Contain).borderRadius(12)
            .backgroundColor('#F1F6EE')
        }
        if (item.body.length > 0) {
          Text(item.body).fontColor('#214831').fontSize(15)
        }
      }, (item: EntryData) => item.id.toString())
      if (this.entries.length > 2) {
        Text(this.expanded ? '收起日记' : '查看全部日记').fontColor('#397854')
          .onClick(() => { this.expanded = !this.expanded; })
      }
    }.width('100%').alignItems(HorizontalAlign.Start).padding(16).backgroundColor('#FFFFFF').borderRadius(20)
  }
}
