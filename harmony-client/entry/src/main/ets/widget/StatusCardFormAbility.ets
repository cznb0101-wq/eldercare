import { formBindingData, formProvider, FormExtensionAbility, formInfo } from '@kit.FormKit';
import { Want } from '@kit.AbilityKit';

/**
 * 万能卡片的 FormExtensionAbility：负责卡片的创建与更新，
 * 通过 formBindingData 向卡片 UI 下发展示数据。
 *
 * 课程演示阶段下发默认状态数据；如需实时数据，可在此扩展为
 * 调用后端接口后再构建 bindingData（卡片扩展的网络能力受限，
 * 通常配合定时刷新或后台代理服务实现）。
 */
interface StatusCardData {
  elderlyName: string;
  statusText: string;
  statusColor: string;
  heartRate: string;
}

export default class StatusCardFormAbility extends FormExtensionAbility {
  onAddForm(want: Want): formBindingData.FormBindingData {
    return formBindingData.createFormBindingData(this.buildDemoData());
  }

  onUpdateForm(formId: string): void {
    const data = formBindingData.createFormBindingData(this.buildDemoData());
    formProvider.updateForm(formId, data).catch(() => {});
  }

  onCastToNormalForm(formId: string): void {
  }

  onChangeFormVisibility(newStatus: Record<string, number>): void {
  }

  onFormEvent(formId: string, message: string): void {
  }

  onRemoveForm(formId: string): void {
  }

  onAcquireFormState(want: Want): formInfo.FormState {
    return formInfo.FormState.READY;
  }

  private buildDemoData(): StatusCardData {
    const data: StatusCardData = {
      elderlyName: '张爷爷',
      statusText: '正常',
      statusColor: '#2e7d32',
      heartRate: '75 bpm'
    };
    return data;
  }
}
