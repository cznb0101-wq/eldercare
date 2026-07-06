import { router } from '@kit.ArkUI';
import { Session } from '../common/Session';
import { doLogout } from '../components/NavBar';

/**
 * 元服务首页：角色选择；若已有登录态则提示可继续进入或切换账号。
 */
@Entry
@Component
struct Index {
  @State hasSession: boolean = false;
  @State sessionLabel: string = '';

  aboutToAppear(): void {
    this.refreshSessionState();
  }

  onPageShow(): void {
    this.refreshSessionState();
  }

  refreshSessionState(): void {
    if (Session.restore()) {
      this.hasSession = true;
      if (Session.isElder()) {
        this.sessionLabel = `老人端 · ${Session.getElderlyName()}`;
      } else if (Session.isFamily()) {
        this.sessionLabel = `家人端 · ${Session.getPersonName()}（看护 ${Session.getElderlyName()}）`;
      } else {
        this.sessionLabel = '已登录';
      }
    } else {
      this.hasSession = false;
      this.sessionLabel = '';
    }
  }

  enterHome(): void {
    if (Session.isElder()) {
      router.replaceUrl({ url: 'pages/elder/ElderHome' });
    } else if (Session.isFamily()) {
      router.replaceUrl({ url: 'pages/family/FamilyHome' });
    }
  }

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
      .margin({ top: 60, bottom: 16 })

      if (this.hasSession) {
        Column({ space: 12 }) {
          Text('检测到已登录')
            .fontSize(18)
            .fontColor('#666666')
          Text(this.sessionLabel)
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1565c0')
            .textAlign(TextAlign.Center)

          Button('继续进入')
            .width('80%')
            .height(72)
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .backgroundColor('#1565c0')
            .onClick(() => this.enterHome())

          Button('切换账号')
            .width('80%')
            .height(64)
            .fontSize(20)
            .fontColor('#c62828')
            .backgroundColor('#ffebee')
            .onClick(() => {
              doLogout();
              this.hasSession = false;
              this.sessionLabel = '';
            })
        }
        .width('100%')
        .padding({ left: 20, right: 20 })
      } else {
        Column({ space: 12 }) {
          Text('请选择身份登录')
            .fontSize(20)
            .fontColor('#666666')
          Text('老人需先绑定家人手机号，家人凭该手机号登录后接收预警')
            .fontSize(14)
            .fontColor('#999999')
            .textAlign(TextAlign.Center)
            .padding({ left: 24, right: 24 })
        }

        Button('我是老人')
          .width('80%')
          .height(96)
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .backgroundColor('#2e7d32')
          .onClick(() => {
            router.pushUrl({ url: 'pages/auth/ElderLogin' });
          })

        Button('我是家人')
          .width('80%')
          .height(96)
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .backgroundColor('#1565c0')
          .onClick(() => {
            router.pushUrl({ url: 'pages/auth/FamilyLogin' });
          })
      }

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
