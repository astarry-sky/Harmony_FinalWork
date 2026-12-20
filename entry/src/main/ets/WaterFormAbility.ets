import { FormExtensionAbility, formBindingData } from '@kit.FormKit';
import { Want } from '@kit.AbilityKit';
import { PlantRepository } from './repository/PlantRepository';
import { WidgetService } from './service/WidgetService';

export default class WaterFormAbility extends FormExtensionAbility {
  onAddForm(want: Want): formBindingData.FormBindingData {
    let id = want.parameters?.['ohos.extra.param.key.form_identity'];
    if (id !== undefined) {
      this.onUpdateForm(id.toString());
    }
    return formBindingData.createFormBindingData({ title: '今日养护', detail: '打开植物角' });
  }

  onUpdateForm(formId: string): void {
    new PlantRepository(this.context).listAll().then(plants => WidgetService.refresh(plants, formId))
      .catch(() => { console.warn('PlantToday data unavailable'); });
  }
}
