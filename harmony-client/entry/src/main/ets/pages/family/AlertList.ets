import { promptAction, router } from '@kit.ArkUI';
import { ApiService } from '../../api/ApiService';
import { AlertRecord, Labels } from '../../model/Types';

interface FilterOption {
  label: string;
  value: string;
}

/**
 * 预警记录列表：支持按事件类型与处理状态筛选。
 */
@Entry
@Component
struct AlertList {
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
    this.load();
  }

  onPageShow(): void {
    this.load();
  }

  async load(): Promise<void> {
    try {
      this.alerts = await ApiService.listAlerts(undefined, this.typeFilter, this.statusFilter);
    } catch (err) {
      promptAction.showToast({ message: (err as Error).message });
    }
  }

  build() {
    Column({ space: 12 }) {
      Text('预警记录')
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .width('100%')
        .padding({ left: 20, top: 16 })

      // 类型筛选
      Row({ space: 8 }) {
        ForEach(this.typeOptions, (opt: FilterOption) => {
          this.FilterChip(opt.label, this.typeFilter === opt.value, () => {
            this.typeFilter = opt.value;
            this.load();
          })
        }, (opt: FilterOption) => 'type_' + opt.value)
      }
      .width('100%')
      .padding({ left: 20, right: 20 })

      // 状态筛选
      Row({ space: 8 }) {
        ForEach(this.statusOptions, (opt: FilterOption) => {
          this.FilterChip(opt.label, this.statusFilter === opt.value, () => {
            this.statusFilter = opt.value;
            this.load();
          })
        }, (opt: FilterOption) => 'status_' + opt.value)
      }
      .width('100%')
      .padding({ left: 20, right: 20 })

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
              router.pushUrl({ url: 'pages/family/AlertDetail', params: { alert: alert } });
            })
          }
        }, (alert: AlertRecord) => alert.id.toString())
      }
      .layoutWeight(1)
      .width('100%')
      .padding({ left: 20, right: 20, bottom: 20 })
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
