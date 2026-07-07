import { promptAction, router } from '@kit.ArkUI';
import { ApiService } from '../../api/ApiService';
import { AlertEvents, AlertStatusChangedData } from '../../common/AlertEvents';
import { Auth } from '../../common/Auth';
import { Config } from '../../common/Config';
import { Session } from '../../common/Session';
import { AlertRecord, Elderly, Labels } from '../../model/Types';
import { HomeBar, LogoutFooter } from '../../components/NavBar';

/**
 * 家人端首页：展示绑定老人、未处理预警数量与最近异常事件。
 */
@Entry
@Component
struct FamilyHome {
  private elderlyId: number = Session.getElderlyId();
  private timerId: number = -1;
  private lastMaxAlertId: number = 0;
  private initialized: boolean = false;
  private readonly onStatusChanged = (data: AlertStatusChangedData): void => {
    this.applyStatusChange(data);
  };
  @State elderlyName: string = Session.getElderlyName();
  @State unhandledCount: number = 0;
  @State recentAlerts: AlertRecord[] = [];

  aboutToAppear(): void {
    if (!Auth.requireFamily()) {
      return;
    }
    this.elderlyId = Session.getElderlyId();
    this.elderlyName = Session.getElderlyName();
    AlertEvents.onStatusChanged(this.onStatusChanged);
    this.loadElderly();
    this.refresh();
    this.startPolling();
  }

  aboutToDisappear(): void {
    this.stopPolling();
  }

  onPageShow(): void {
    if (Session.isFamily()) {
      this.refresh();
      this.startPolling();
    }
  }

  startPolling(): void {
    if (this.timerId !== -1) {
      return;
    }
    this.timerId = setInterval(() => {
      this.refresh();
    }, Config.ALERT_POLL_INTERVAL);
  }

  stopPolling(): void {
    if (this.timerId !== -1) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  applyStatusChange(data: AlertStatusChangedData): void {
    const next: AlertRecord[] = this.recentAlerts.map((alert: AlertRecord) => {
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
    this.recentAlerts = next;
    if (data.status === 'unhandled') {
      this.unhandledCount += 1;
    } else {
      this.unhandledCount = Math.max(0, this.unhandledCount - 1);
    }
  }

  async loadElderly(): Promise<void> {
    try {
      const list: Elderly[] = await ApiService.listElderly();
      const target: Elderly | undefined = list.find((e) => e.id === this.elderlyId);
      if (target) {
        this.elderlyName = target.name;
      }
    } catch (err) {
      promptAction.showToast({ message: (err as Error).message });
    }
  }

  async refresh(): Promise<void> {
    try {
      const alerts: AlertRecord[] = await ApiService.listAlerts(this.elderlyId);
      this.recentAlerts = alerts.slice(0, 8);
      this.unhandledCount = alerts.filter((a) => a.status === 'unhandled').length;
      this.detectNewAlert(alerts);
    } catch (err) {
    }
  }

  detectNewAlert(alerts: AlertRecord[]): void {
    const maxId: number = alerts.reduce((m, a) => Math.max(m, a.id), 0);
    if (this.initialized && maxId > this.lastMaxAlertId) {
      const newest: AlertRecord | undefined = alerts.find((a) => a.id === maxId);
      if (newest) {
        promptAction.showToast({
          message: `新预警：${Labels.alertType(newest.alertType)} - ${newest.message ?? ''}`,
          duration: 3000
        });
      }
    }
    this.lastMaxAlertId = maxId;
    this.initialized = true;
  }

  build() {
    Column() {
      HomeBar(`家人端 · ${Session.getPersonName()}`)

      Scroll() {
        Column({ space: 20 }) {
          Row() {
            Column({ space: 6 }) {
              Text(`看护对象：${this.elderlyName}`)
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor('#ffffff')
              Text('仅显示该老人的预警信息')
                .fontSize(16)
                .fontColor('#e3f2fd')
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Column({ space: 2 }) {
              Text(this.unhandledCount.toString())
                .fontSize(40)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.unhandledCount > 0 ? '#ffcdd2' : '#ffffff')
              Text('待处理')
                .fontSize(16)
                .fontColor('#e3f2fd')
            }
          }
          .width('100%')
          .padding(24)
          .borderRadius(16)
          .backgroundColor('#1565c0')

          Button('查看全部预警记录')
            .width('100%')
            .height(72)
            .fontSize(22)
            .backgroundColor('#1565c0')
            .onClick(() => {
              router.pushUrl({ url: 'pages/family/AlertList' });
            })

          Text('最近异常事件')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .width('100%')
            .margin({ top: 8 })

          if (this.recentAlerts.length === 0) {
            Text('暂无异常事件')
              .fontSize(18)
              .fontColor('#999999')
              .margin({ top: 12 })
          } else {
            ForEach(this.recentAlerts, (alert: AlertRecord) => {
              Row() {
                Column({ space: 4 }) {
                  Row({ space: 8 }) {
                    Text(Labels.alertType(alert.alertType))
                      .fontSize(20)
                      .fontWeight(FontWeight.Bold)
                    if (alert.riskLevel === 'high') {
                      Text('高风险')
                        .fontSize(14)
                        .fontColor('#ffffff')
                        .backgroundColor('#c62828')
                        .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                        .borderRadius(6)
                    }
                  }
                  Text(alert.message ?? '')
                    .fontSize(15)
                    .fontColor('#666666')
                  Text(alert.triggerTime ?? '')
                    .fontSize(13)
                    .fontColor('#aaaaaa')
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Text(Labels.status(alert.status))
                  .fontSize(16)
                  .fontColor(alert.status === 'unhandled' ? '#c62828' : '#2e7d32')
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#ffffff')
              .borderRadius(12)
              .margin({ bottom: 10 })
              .onClick(() => {
                router.pushUrl({ url: 'pages/family/AlertDetail', params: { alertId: alert.id } });
              })
            }, (alert: AlertRecord) => `${alert.id}_${alert.status}`)
          }

          LogoutFooter()
        }
        .width('100%')
        .padding(20)
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }
}
