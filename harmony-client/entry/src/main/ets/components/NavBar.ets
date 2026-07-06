import { router } from '@kit.ArkUI';
import { Session } from '../common/Session';

/**
 * 二级页面统一顶栏：左侧返回 + 标题。
 */
@Builder
export function NavBar(title: string) {
  Row() {
    Row({ space: 2 }) {
      Text('‹')
        .fontSize(30)
        .fontColor('#1565c0')
      Text('返回')
        .fontSize(17)
        .fontColor('#1565c0')
    }
    .padding({ left: 4, right: 12, top: 6, bottom: 6 })
    .onClick(() => {
      router.back();
    })

    Text(title)
      .fontSize(20)
      .fontWeight(FontWeight.Bold)
      .fontColor('#1a1a1a')
      .margin({ left: 8 })
      .layoutWeight(1)
  }
  .width('100%')
  .height(52)
  .padding({ left: 12, right: 16 })
  .alignItems(VerticalAlign.Center)
  .backgroundColor('#ffffff')
  .shadow({ radius: 4, color: '#11000000', offsetY: 2 })
}

/** 执行退出登录并回到角色选择页。 */
export function doLogout(): void {
  Session.logout();
  router.replaceUrl({ url: 'pages/Index' });
}

/**
 * 主页顶栏：标题 + 醒目的退出登录按钮。
 */
@Builder
export function HomeBar(title: string) {
  Row() {
    Text(title)
      .fontSize(18)
      .fontWeight(FontWeight.Bold)
      .fontColor('#1a1a1a')
      .maxLines(1)
      .textOverflow({ overflow: TextOverflow.Ellipsis })
      .layoutWeight(1)

    Button('退出登录')
      .fontSize(14)
      .fontColor('#ffffff')
      .backgroundColor('#c62828')
      .height(36)
      .padding({ left: 12, right: 12 })
      .onClick(() => {
        doLogout();
      })
  }
  .width('100%')
  .height(52)
  .padding({ left: 16, right: 12 })
  .alignItems(VerticalAlign.Center)
  .backgroundColor('#ffffff')
  .shadow({ radius: 4, color: '#11000000', offsetY: 2 })
}

/**
 * 页面底部切换账号按钮（主页备用入口）。
 */
@Builder
export function LogoutFooter() {
  Button('切换账号 / 退出登录')
    .width('100%')
    .height(56)
    .fontSize(18)
    .fontColor('#c62828')
    .backgroundColor('#ffebee')
    .margin({ top: 16, bottom: 24 })
    .onClick(() => {
      doLogout();
    })
}
