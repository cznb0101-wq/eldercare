import { promptAction, router } from '@kit.ArkUI';
import { ApiService } from '../../api/ApiService';
import { Auth } from '../../common/Auth';
import { AlertRecord, Labels } from '../../model/Types';
import { NavBar } from '../../components/NavBar';

interface AlertDetailParams {
  alert: AlertRecord;
}

/**
 * 预警详情页：展示事件详情，提供处理操作。
 */
@Entry
@Component
struct AlertDetail {
  @State alert: AlertRecord | null = null;

  aboutToAppear(): void {
    if (!Auth.requireFamily()) {
      return;
    }
    const params = router.getParams() as AlertDetailParams;
    if (params && params.alert) {
      this.alert = params.alert;
    }
  }

  async updateStatus(status: string): Promise<void> {
    if (!this.alert) {
      return;
    }
    try {
      const updated: AlertRecord = await ApiService.updateAlertStatus({
        alertId: this.alert.id,
        status: status,
        isFalseAlarm: status === 'false_alarm'
      });
      this.alert = updated;
      promptAction.showToast({ message: '处理状态已更新为：' + Labels.status(status) });
    } catch (err) {
      promptAction.showToast({ message: (err as Error).message });
    }
  }

  build() {
    Column() {
      NavBar('预警详情')

      Scroll() {
        Column({ space: 16 }) {
          if (this.alert) {
            Column({ space: 14 }) {
              this.DetailRow('事件类型', Labels.alertType(this.alert.alertType))
              this.DetailRow('风险等级', Labels.risk(this.alert.riskLevel))
              this.DetailRow('处理状态', Labels.status(this.alert.status))
              this.DetailRow('触发时间', this.alert.triggerTime ?? '--')
              this.DetailRow('是否误报', this.alert.isFalseAlarm ? '是' : '否')
              Column({ space: 6 }) {
                Text('事件描述')
                  .fontSize(16)
                  .fontColor('#666666')
                Text(this.alert.message ?? '')
                  .fontSize(20)
                  .width('100%')
              }
              .alignItems(HorizontalAlign.Start)
              .width('100%')
            }
            .width('100%')
            .padding(20)
            .backgroundColor('#ffffff')
            .borderRadius(16)

            Text('处理操作')
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .width('100%')
              .margin({ top: 8 })

            Button('已联系')
              .width('100%')
              .height(64)
              .fontSize(22)
              .backgroundColor('#1565c0')
              .onClick(() => this.updateStatus('contacted'))
            Button('已处理')
              .width('100%')
              .height(64)
              .fontSize(22)
              .backgroundColor('#2e7d32')
              .onClick(() => this.updateStatus('handled'))
            Button('标记误报')
              .width('100%')
              .height(64)
              .fontSize(22)
              .backgroundColor('#9e9e9e')
              .onClick(() => this.updateStatus('false_alarm'))
          } else {
            Text('未获取到预警信息')
              .fontSize(20)
              .fontColor('#999999')
              .margin({ top: 40 })
          }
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
  DetailRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(18)
        .fontColor('#666666')
        .width(100)
      Text(value)
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
    }
    .width('100%')
  }
}
