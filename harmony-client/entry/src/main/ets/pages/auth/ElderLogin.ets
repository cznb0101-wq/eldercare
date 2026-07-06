import { promptAction, router } from '@kit.ArkUI';
import { ApiService } from '../../api/ApiService';
import { Session } from '../../common/Session';
import { Elderly } from '../../model/Types';
import { NavBar } from '../../components/NavBar';

/**
 * 老人登录：姓名 + 手机号匹配档案；无档案时可注册新老人。
 */
@Entry
@Component
struct ElderLogin {
  @State name: string = '';
  @State phone: string = '';
  @State loading: boolean = false;

  async login(): Promise<void> {
    const nm: string = this.name.trim();
    const ph: string = this.phone.trim();
    if (nm.length === 0) {
      promptAction.showToast({ message: '请输入姓名' });
      return;
    }
    if (ph.length === 0) {
      promptAction.showToast({ message: '请输入手机号' });
      return;
    }
    this.loading = true;
    try {
      const list: Elderly[] = await ApiService.listElderly();
      const target: Elderly | undefined =
        list.find((e) => e.name === nm && e.phone === ph);
      if (!target || target.id === undefined) {
        promptAction.showToast({ message: '姓名或手机号不匹配，请检查或注册新老人' });
        return;
      }
      Session.loginElder(target.id, target.name);
      router.replaceUrl({ url: 'pages/elder/ElderHome' });
    } catch (err) {
      promptAction.showToast({ message: (err as Error).message });
    } finally {
      this.loading = false;
    }
  }

  async register(): Promise<void> {
    const nm: string = this.name.trim();
    const ph: string = this.phone.trim();
    if (nm.length === 0) {
      promptAction.showToast({ message: '请输入姓名' });
      return;
    }
    if (ph.length === 0) {
      promptAction.showToast({ message: '请输入手机号' });
      return;
    }
    this.loading = true;
    try {
      const created: Elderly = await ApiService.addElderly({ name: nm, phone: ph });
      if (created.id === undefined) {
        promptAction.showToast({ message: '注册失败，请重试' });
        return;
      }
      Session.loginElder(created.id, created.name);
      promptAction.showToast({ message: '注册成功，请前往「绑定家人」添加家人' });
      router.replaceUrl({ url: 'pages/elder/ElderHome' });
    } catch (err) {
      promptAction.showToast({ message: (err as Error).message });
    } finally {
      this.loading = false;
    }
  }

  build() {
    Column() {
      NavBar('老人登录')

      Scroll() {
        Column({ space: 20 }) {
          Column({ space: 6 }) {
            Text('老人端')
              .fontSize(18)
              .fontColor('#888888')
            Text('登录 / 注册')
              .fontSize(30)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2e7d32')
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .margin({ top: 20, bottom: 12 })

          this.Field('姓名', '请输入姓名', this.name, (v) => { this.name = v; })
          this.Field('手机号', '用于登录验证', this.phone,
            (v) => { this.phone = v; }, InputType.PhoneNumber)

          Button(this.loading ? '登录中…' : '登录')
            .width('100%')
            .height(72)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .backgroundColor('#2e7d32')
            .enabled(!this.loading)
            .margin({ top: 12 })
            .onClick(() => this.login())

          Button('注册为新老人')
            .width('100%')
            .height(64)
            .fontSize(20)
            .fontColor('#2e7d32')
            .backgroundColor('#e8f5e9')
            .enabled(!this.loading)
            .onClick(() => this.register())

          Text('登录后请在「绑定家人」中添加家人手机号。家人凭该手机号登录家人端，即可接收您的心率、跌倒、求助等预警。')
            .fontSize(14)
            .fontColor('#999999')
            .margin({ top: 16 })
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
  Field(label: string, placeholder: string, value: string,
        onChange: (v: string) => void, type: InputType = InputType.Normal) {
    Column({ space: 6 }) {
      Text(label)
        .fontSize(16)
        .fontColor('#666666')
        .width('100%')
      TextInput({ text: value, placeholder: placeholder })
        .type(type)
        .fontSize(20)
        .height(60)
        .backgroundColor('#ffffff')
        .onChange(onChange)
    }
    .width('100%')
  }
}
