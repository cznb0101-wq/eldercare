import { emitter } from '@kit.BasicServicesKit';

export const ALERT_STATUS_CHANGED_EVENT: number = 10001;

export interface AlertStatusChangedData {
  alertId: number;
  status: string;
  isFalseAlarm?: boolean;
}

/** 跨页面通知预警状态已变更（详情页 → 列表/首页）。 */
export class AlertEvents {
  static notifyStatusChanged(data: AlertStatusChangedData): void {
    emitter.emit({ eventId: ALERT_STATUS_CHANGED_EVENT }, { data: data });
  }

  static onStatusChanged(handler: (data: AlertStatusChangedData) => void): void {
    emitter.on({ eventId: ALERT_STATUS_CHANGED_EVENT }, (eventData: emitter.EventData) => {
      if (eventData.data !== undefined) {
        handler(eventData.data as AlertStatusChangedData);
      }
    });
  }
}
