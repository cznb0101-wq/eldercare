import { router } from '@kit.ArkUI';

/**
 * 元服务首页：角色选择，进入老人端或家人端。
 */
@Entry
@Component
struct Index {
  build() {
    Column({ space: 24 }) {
      Column({ space: 8 }) {
        Text('智能老人看护')
          .fontSize(34)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1a1a1a')
        Text('轻量化 · 即时提醒 · 安全看护')
          .fontSize(18)
          .fontColor('#888888')
      }
      .margin({ top: 80, bottom: 40 })

      Button('我是老人')
        .width('80%')
        .height(96)
        .fontSize(30)
        .fontWeight(FontWeight.Bold)
        .backgroundColor('#2e7d32')
        .onClick(() => {
          router.pushUrl({ url: 'pages/elder/ElderHome' });
        })

      Button('我是家人')
        .width('80%')
        .height(96)
        .fontSize(30)
        .fontWeight(FontWeight.Bold)
        .backgroundColor('#1565c0')
        .onClick(() => {
          router.pushUrl({ url: 'pages/family/FamilyHome' });
        })

      Blank()

      Text('课程实训作品 · 纯软件演示版')
        .fontSize(14)
        .fontColor('#bbbbbb')
        .margin({ bottom: 24 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
    .alignItems(HorizontalAlign.Center)
  }
}
