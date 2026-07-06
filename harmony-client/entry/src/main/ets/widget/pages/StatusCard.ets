/**
 * 万能服务卡片 UI。
 *
 * 卡片展示老人姓名、当前状态与最近心率，并提供进入元服务的入口。
 * 数据由 StatusCardFormAbility 通过 formBindingData 下发，卡片通过
 * @LocalStorageProp 读取。卡片运行在受限运行时中，不直接发起网络请求，
 * 点击后通过 postCardAction 唤起元服务主页面。
 */
@Entry
@Component
struct StatusCard {
  @LocalStorageProp('elderlyName') elderlyName: string = '张爷爷';
  @LocalStorageProp('statusText') statusText: string = '正常';
  @LocalStorageProp('statusColor') statusColor: string = '#2e7d32';
  @LocalStorageProp('heartRate') heartRate: string = '-- bpm';

  build() {
    Column({ space: 8 }) {
      Row() {
        Text('智能看护')
          .fontSize(14)
          .fontColor('#888888')
          .layoutWeight(1)
        Text(this.statusText)
          .fontSize(14)
          .fontColor('#ffffff')
          .backgroundColor(this.statusColor)
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .borderRadius(8)
      }
      .width('100%')

      Text(this.elderlyName)
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1a1a1a')

      Text(`最近心率：${this.heartRate}`)
        .fontSize(15)
        .fontColor('#555555')

      Blank()

      Button('打开看护')
        .width('100%')
        .height(36)
        .fontSize(15)
        .backgroundColor('#1565c0')
        .onClick(() => {
          postCardAction(this, {
            action: 'router',
            abilityName: 'EntryAbility',
            params: { targetPage: 'pages/Index' }
          });
        })
    }
    .width('100%')
    .height('100%')
    .padding(12)
    .backgroundColor('#ffffff')
  }
}
