import { promptAction, router } from '@kit.ArkUI';
import { ApiService } from '../../api/ApiService';
import { Session } from '../../common/Session';
import { Elderly, FamilyBind } from '../../model/Types';
import { NavBar } from '../../components/NavBar';

/**
 * 家人登录：手机号匹配老人已建立的绑定关系。
 * 只有被绑定过的家人才能登录，且仅能看到对应老人的信息。
 */
@Entry
@Component
struct FamilyLogin {
  @State name: string = '';
  @State phone: string = '';
  @State loading: boolean = false;

  async login(): Promise<void> {
    const nm: string = this.name.trim();
    const ph: string = this.phone.trim();
    if (ph.length === 0) {
      promptAction.showToast({ message: '请输入老人绑定的手机号' });
      return;
    }
    this.loading = true;
    try {
      const binds: FamilyBind[] = await ApiService.listFamilyBind();
      const bind: FamilyBind | undefined =
        binds.find((b) => b.familyPhone === ph && (nm.length === 0 || b.familyName === nm));
      if (!bind) {
        promptAction.showToast({ message: '未找到绑定记录，请让老人在「绑定家人」中添加您的手机号' });
        return;
      }

      let elderlyName: string = '老人';
      try {
        const list: Elderly[] = await ApiService.listElderly();
        const e: Elderly | undefined = list.find((x) => x.id === bind.elderlyId);
        if (e) {
          elderlyName = e.name;
        }
      } catch (ignored) {
      }

      Session.loginFamily(bind.elderlyId, elderlyName, bind.familyName);
      promptAction.showToast({ message: `已登录，正在看护 ${elderlyName}` });
      router.replaceUrl({ url: 'pages/family/FamilyHome' });
    } catch (err) {
      promptAction.showToast({ message: (err as Error).message });
    } finally {
      this.loading = false;
    }
  }

  build() {
    Column() {
      NavBar('家人登录')

      Scroll() {
        Column({ space: 20 }) {
          Column({ space: 6 }) {
            Text('家人端')
              .fontSize(18)
              .fontColor('#888888')
            Text('登录')
              .fontSize(30)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1565c0')
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .margin({ top: 20, bottom: 12 })

          this.Field('姓名（可选）', '与绑定时一致', this.name, (v) => { this.name = v; })
          this.Field('手机号', '老人绑定时填写的手机号', this.phone,
            (v) => { this.phone = v; }, InputType.PhoneNumber)

          Button(this.loading ? '登录中…' : '登录')
            .width('100%')
            .height(72)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .backgroundColor('#1565c0')
            .enabled(!this.loading)
            .margin({ top: 12 })
            .onClick(() => this.login())

          Text('说明：需老人先在「绑定家人」中添加您的手机号。登录后您只能查看该老人的心率、跌倒、求助等预警，无法看到其他老人信息。')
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
