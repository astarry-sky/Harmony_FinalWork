import { formBindingData, formProvider } from '@kit.FormKit';
import { Plant } from '../model/Plant';
import { DateUtils } from '../utils/DateUtils';

export class WidgetService {
  static async refresh(plants: Plant[], id: string = ''): Promise<void> {
    try {
      let due = plants.filter((p: Plant) => DateUtils.isDueForWatering(p.lastWateredDate, p.wateringIntervalDays));
      let title = due.length > 0 ? due.length.toString() + ' 盆待浇水' : '今日无待办';
      let detail = due.length > 0 ? due.map((p: Plant) => p.name).join(' · ') : '打开植物角';
      let data = formBindingData.createFormBindingData({ title: title, detail: detail });
      if (id.length > 0) {
        await formProvider.updateForm(id, data);
      } else {
        let forms = await formProvider.getPublishedRunningFormInfos();
        for (let i = 0; i < forms.length; i++) {
          await formProvider.updateForm(forms[i].formId, data);
        }
      }
    } catch (error) {
      console.warn('PlantToday refresh unavailable');
    }
  }
}
