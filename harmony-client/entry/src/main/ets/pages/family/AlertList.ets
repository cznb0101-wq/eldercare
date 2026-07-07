import { promptAction, router } from '@kit.ArkUI';
import { ApiService } from '../../api/ApiService';
import { AlertEvents, AlertStatusChangedData } from '../../common/AlertEvents';
import { Auth } from '../../common/Auth';
import { Session } from '../../common/Session';
import { AlertRecord, Labels } from '../../model/Types';
import { NavBar } from '../../components/NavBar';

interface FilterOption {
  label: string;
  value: string;
}

/**
 * 预警记录列表：仅展示当前绑定老人的预警，支持类型与状态筛选。
 */
@Entry
@Component
struct AlertList {
  private elderlyId: number = Session.getElderlyId();
  private readonly onStatusChanged = (data: AlertStatusChangedData): void => {
    this.applyStatusChange(data);
  };
  @State elderlyName: string = Session.getElderlyName();
  @State alerts: AlertRecord[] = [];
  @State typeFilter: string = '';
  @State statusFilter: string = '';

  private typeOptions: FilterOption[] = [
    { label: '全部', value: '' },
    { label: '跌倒', value: 'fall' },
    { label: '心率', value: 'heart_rate' },
    { label: '求助', value: 'help' }
  ];
  private statusOptions: FilterOption[] = [
    { label: '全部', value: '' },
    { label: '未处理', value: 'unhandled' },
    { label: '已处理', value: 'handled' },
    { label: '误报', value: 'false_alarm' }
  ];

  aboutToAppear(): void {
    if (!Auth.requireFamily()) {
      return;
    }
    this.elderlyId = Session.getElderlyId();
    this.elderlyName = Session.getElderlyName();
    AlertEvents.onStatusChanged(this.onStatusChanged);
    this.load();
  }

  onPageShow(): void {
    if (Session.isFamily()) {
      this.load();
    }
  }

  applyStatusChange(data: AlertStatusChangedData): void {
    const next: AlertRecord[] = this.alerts.map((alert: AlertRecord) => {
      if (alert.id !== data.alertId) {
        return alert;
      }
      return {
        id: alert.id,
        elderlyId: alert.elderlyId,
        alertType: alert.alertType,
        riskLevel: alert.riskLevel,
        message: alert.message,
        status: data.status,
        isFalseAlarm: data.isFalseAlarm ?? alert.isFalseAlarm,
        triggerTime: alert.triggerTime
      };
    });
    if (this.statusFilter.length > 0 && data.status !== this.statusFilter) {
      this.alerts = next.filter((alert: AlertRecord) => alert.id !== data.alertId);
      return;
    }
    this.alerts = next;
  }

  async load(): Promise<void> {
    try {
      this.alerts = await ApiService.listAlerts(this.elderlyId, this.typeFilter, this.statusFilter);
    } catch (err) {
      promptAction.showToast({ message: (err as Error).message });
    }
  }

  build() {
    Column() {
      NavBar('预警记录')

      Text(`看护对象：${this.elderlyName}`)
        .fontSize(16)
        .fontColor('#666666')
        .width('100%')
        .padding({ left: 20, right: 20, top: 8 })

      Row({ space: 8 }) {
        ForEach(this.typeOptions, (opt: FilterOption) => {
          this.FilterChip(opt.label, this.typeFilter === opt.value, () => {
            this.typeFilter = opt.value;
            this.load();
          })
        }, (opt: FilterOption) => 'type_' + opt.value)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 12 })

      Row({ space: 8 }) {
        ForEach(this.statusOptions, (opt: FilterOption) => {
          this.FilterChip(opt.label, this.statusFilter === opt.value, () => {
            this.statusFilter = opt.value;
            this.load();
          })
        }, (opt: FilterOption) => 'status_' + opt.value)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 8 })

      if (this.alerts.length === 0) {
        Text('暂无预警记录')
          .fontSize(18)
          .fontColor('#999999')
          .margin({ top: 40 })
      } else {
        List({ space: 10 }) {
          ForEach(this.alerts, (alert: AlertRecord) => {
            ListItem() {
              Row() {
                Column({ space: 4 }) {
                  Text(Labels.alertType(alert.alertType))
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                  Text(alert.message ?? '')
                    .fontSize(15)
                    .fontColor('#666666')
                  Text(alert.triggerTime ?? '')
                    .fontSize(13)
                    .fontColor('#aaaaaa')
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Column({ space: 4 }) {
                  Text(Labels.risk(alert.riskLevel))
                    .fontSize(15)
                    .fontColor(alert.riskLevel === 'high' ? '#c62828' : '#ef6c00')
                  Text(Labels.status(alert.status))
                    .fontSize(15)
                    .fontColor(alert.status === 'unhandled' ? '#c62828' : '#2e7d32')
                }
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#ffffff')
              .borderRadius(12)
              .onClick(() => {
                router.pushUrl({ url: 'pages/family/AlertDetail', params: { alertId: alert.id } });
              })
            }
          }, (alert: AlertRecord) => `${alert.id}_${alert.status}`)
        }
        .layoutWeight(1)
        .width('100%')
        .padding({ left: 20, right: 20, top: 12, bottom: 20 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }

  @Builder
  FilterChip(label: string, active: boolean, action: () => void) {
    Text(label)
      .fontSize(16)
      .fontColor(active ? '#ffffff' : '#333333')
      .backgroundColor(active ? '#1565c0' : '#ffffff')
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .borderRadius(20)
      .onClick(action)
  }
}
