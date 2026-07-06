import { promptAction, router } from '@kit.ArkUI';
import { ApiService } from '../../api/ApiService';
import { Auth } from '../../common/Auth';
import { Session } from '../../common/Session';
import { AlertRecord, HeartRateRecord, HelpRequest, Labels } from '../../model/Types';
import { HomeBar, LogoutFooter } from '../../components/NavBar';

/**
 * 老人端首页：突出大号 SOS 按钮、当前状态、最近心率与最近预警。
 */
@Entry
@Component
struct ElderHome {
  private elderlyId: number = Session.getElderlyId();
  @State statusText: string = '正常';
  @State statusColor: string = '#2e7d32';
  @State latestHeartRate: string = '--';
  @State recentAlerts: AlertRecord[] = [];
  @State loading: boolean = false;

  aboutToAppear(): void {
    if (!Auth.requireElder()) {
      return;
    }
    this.elderlyId = Session.getElderlyId();
    this.refresh();
  }

  onPageShow(): void {
    this.refresh();
  }

  async refresh(): Promise<void> {
    this.loading = true;
    try {
      const alerts: AlertRecord[] = await ApiService.listAlerts(this.elderlyId);
      this.recentAlerts = alerts.slice(0, 5);
      this.computeStatus(alerts);

      const records: HeartRateRecord[] = await ApiService.listHeartRate(this.elderlyId);
      if (records.length > 0) {
        this.latestHeartRate = `${records[0].heartRate} bpm`;
      }
    } catch (err) {
      promptAction.showToast({ message: (err as Error).message });
    } finally {
      this.loading = false;
    }
  }

  computeStatus(alerts: AlertRecord[]): void {
    const unhandled: AlertRecord[] = alerts.filter((a) => a.status === 'unhandled');
    if (unhandled.some((a) => a.alertType === 'fall')) {
      this.statusText = '疑似跌倒';
      this.statusColor = '#c62828';
    } else if (unhandled.some((a) => a.alertType === 'help')) {
      this.statusText = '求助中';
      this.statusColor = '#c62828';
    } else if (unhandled.some((a) => a.alertType === 'heart_rate')) {
      this.statusText = '心率异常';
      this.statusColor = '#ef6c00';
    } else {
      this.statusText = '正常';
      this.statusColor = '#2e7d32';
    }
  }

  async sendHelp(): Promise<void> {
    try {
      await ApiService.requestHelp({
        elderlyId: this.elderlyId,
        message: '老人主动发起求助',
        location: '模拟位置：客厅'
      });
      promptAction.showToast({ message: '已发起求助，正在通知家人' });
      this.refresh();
    } catch (err) {
      promptAction.showToast({ message: (err as Error).message });
    }
  }

  build() {
    Column() {
      HomeBar(`老人端 · ${Session.getElderlyName()}`)

      Scroll() {
      Column({ space: 20 }) {
        // 顶部状态卡
        Column({ space: 6 }) {
          Text('当前状态')
            .fontSize(20)
            .fontColor('#ffffff')
          Text(this.statusText)
            .fontSize(40)
            .fontWeight(FontWeight.Bold)
            .fontColor('#ffffff')
          Text(`最近心率：${this.latestHeartRate}`)
            .fontSize(20)
            .fontColor('#ffffff')
        }
        .width('100%')
        .padding(24)
        .borderRadius(16)
        .backgroundColor(this.statusColor)

        // 一键求助大按钮
        Button() {
          Column({ space: 4 }) {
            Text('SOS')
              .fontSize(48)
              .fontWeight(FontWeight.Bold)
              .fontColor('#ffffff')
            Text('一键求助')
              .fontSize(22)
              .fontColor('#ffffff')
          }
        }
        .width('100%')
        .height(180)
        .backgroundColor('#d32f2f')
        .borderRadius(20)
        .onClick(() => this.sendHelp())

        // 功能入口
        Row({ space: 12 }) {
          this.EntryButton('录入心率', '#1565c0', () => {
            router.pushUrl({ url: 'pages/elder/HeartRateInput' });
          })
          this.EntryButton('绑定家人', '#00897b', () => {
            router.pushUrl({ url: 'pages/family/FamilyBind' });
          })
          this.EntryButton('个人资料', '#5e35b1', () => {
            router.pushUrl({ url: 'pages/elder/ElderManage' });
          })
        }
        .width('100%')

        // 最近预警
        Text('最近预警')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .width('100%')
          .margin({ top: 8 })

        if (this.recentAlerts.length === 0) {
          Text('暂无预警记录')
            .fontSize(18)
            .fontColor('#999999')
            .margin({ top: 12 })
        } else {
          ForEach(this.recentAlerts, (alert: AlertRecord) => {
            Row() {
              Column({ space: 4 }) {
                Text(Labels.alertType(alert.alertType))
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                Text(alert.message ?? '')
                  .fontSize(16)
                  .fontColor('#666666')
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
          }, (alert: AlertRecord) => alert.id.toString())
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

  @Builder
  EntryButton(label: string, color: string, action: () => void) {
    Button(label)
      .layoutWeight(1)
      .height(80)
      .fontSize(20)
      .backgroundColor(color)
      .onClick(action)
  }
}
