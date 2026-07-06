import { promptAction } from '@kit.ArkUI';
import { ApiService } from '../../api/ApiService';
import { Auth } from '../../common/Auth';
import { Session } from '../../common/Session';
import { HeartRateRecord, Labels } from '../../model/Types';
import { NavBar } from '../../components/NavBar';

/**
 * 心率录入页：手动/快捷输入心率，展示风险判断结果与最近记录。
 */
@Entry
@Component
struct HeartRateInput {
  private elderlyId: number = Session.getElderlyId();
  @State inputValue: string = '';
  @State resultText: string = '';
  @State resultColor: string = '#2e7d32';
  @State records: HeartRateRecord[] = [];

  aboutToAppear(): void {
    if (!Auth.requireElder()) {
      return;
    }
    this.elderlyId = Session.getElderlyId();
    this.loadRecords();
  }

  async loadRecords(): Promise<void> {
    try {
      this.records = await ApiService.listHeartRate(this.elderlyId);
    } catch (err) {
      promptAction.showToast({ message: (err as Error).message });
    }
  }

  async submit(value: number): Promise<void> {
    if (!value || value <= 0 || value > 300) {
      promptAction.showToast({ message: '请输入合理的心率数值（1-300）' });
      return;
    }
    try {
      const record: HeartRateRecord = await ApiService.addHeartRate({
        elderlyId: this.elderlyId,
        heartRate: value
      });
      this.resultText = record.message ?? '';
      this.resultColor = record.riskLevel === 'normal' ? '#2e7d32' : '#c62828';
      this.inputValue = '';
      this.loadRecords();
    } catch (err) {
      promptAction.showToast({ message: (err as Error).message });
    }
  }

  build() {
    Column() {
      NavBar('心率录入')

      Scroll() {
        Column({ space: 20 }) {
          TextInput({ placeholder: '请输入心率（bpm）', text: this.inputValue })
            .type(InputType.Number)
            .fontSize(24)
            .height(64)
            .onChange((value: string) => {
              this.inputValue = value;
            })

          Button('提交心率')
            .width('100%')
            .height(72)
            .fontSize(24)
            .backgroundColor('#1565c0')
            .onClick(() => this.submit(Number.parseInt(this.inputValue)))

          Row({ space: 12 }) {
            this.QuickButton(75)
            this.QuickButton(110)
            this.QuickButton(128)
            this.QuickButton(45)
          }
          .width('100%')

          if (this.resultText.length > 0) {
            Text(this.resultText)
              .fontSize(20)
              .fontColor(this.resultColor)
              .padding(16)
              .width('100%')
              .backgroundColor('#ffffff')
              .borderRadius(12)
          }

          Text('最近心率记录')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .width('100%')
            .margin({ top: 8 })

          ForEach(this.records, (record: HeartRateRecord) => {
            Row() {
              Text(`${record.heartRate} bpm`)
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .layoutWeight(1)
              Text(Labels.risk(record.riskLevel))
                .fontSize(18)
                .fontColor(record.riskLevel === 'normal' ? '#2e7d32' : '#c62828')
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#ffffff')
            .borderRadius(12)
            .margin({ bottom: 10 })
          }, (record: HeartRateRecord) => (record.id ?? 0).toString())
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
  QuickButton(value: number) {
    Button(value.toString())
      .layoutWeight(1)
      .height(60)
      .fontSize(20)
      .backgroundColor('#eeeeee')
      .fontColor('#333333')
      .onClick(() => this.submit(value))
  }
}
