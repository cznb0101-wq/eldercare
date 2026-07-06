import { promptAction, router } from '@kit.ArkUI';
import { ApiService } from '../../api/ApiService';
import { Auth } from '../../common/Auth';
import { Session } from '../../common/Session';
import { FamilyBind } from '../../model/Types';
import { NavBar } from '../../components/NavBar';

/**
 * 家人绑定页：老人为本人添加家人，绑定后家人凭手机号登录家人端。
 */
@Entry
@Component
struct FamilyBindPage {
  private elderlyId: number = Session.getElderlyId();
  @State binds: FamilyBind[] = [];
  @State familyName: string = '';
  @State familyPhone: string = '';
  @State relation: string = '';

  aboutToAppear(): void {
    if (!Auth.requireElder()) {
      return;
    }
    this.elderlyId = Session.getElderlyId();
    this.load();
  }

  async load(): Promise<void> {
    try {
      this.binds = await ApiService.listFamilyBind(this.elderlyId);
    } catch (err) {
      promptAction.showToast({ message: (err as Error).message });
    }
  }

  async add(): Promise<void> {
    if (this.familyName.trim().length === 0) {
      promptAction.showToast({ message: '请输入家人姓名' });
      return;
    }
    if (this.familyPhone.trim().length === 0) {
      promptAction.showToast({ message: '请输入家人手机号（家人登录时使用）' });
      return;
    }
    try {
      await ApiService.addFamilyBind({
        elderlyId: this.elderlyId,
        familyName: this.familyName.trim(),
        familyPhone: this.familyPhone.trim(),
        relation: this.relation
      });
      promptAction.showToast({ message: '绑定成功，家人可用该手机号登录' });
      this.familyName = '';
      this.familyPhone = '';
      this.relation = '';
      this.load();
    } catch (err) {
      promptAction.showToast({ message: (err as Error).message });
    }
  }

  build() {
    Column() {
      NavBar('绑定家人')

      Scroll() {
        Column({ space: 16 }) {
          Text(`为「${Session.getElderlyName()}」绑定家人`)
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .width('100%')
          Text('绑定后，家人可用下方手机号在家人端登录，并接收您的预警信息')
            .fontSize(14)
            .fontColor('#999999')
            .width('100%')

          this.Field('家人姓名', this.familyName, (v) => { this.familyName = v; })
          this.Field('家人手机号', this.familyPhone, (v) => { this.familyPhone = v; }, InputType.PhoneNumber)
          this.Field('亲属关系', this.relation, (v) => { this.relation = v; })

          Button('添加绑定')
            .width('100%')
            .height(64)
            .fontSize(22)
            .backgroundColor('#5e35b1')
            .onClick(() => this.add())

          Text('已绑定家人')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .width('100%')
            .margin({ top: 12 })

          if (this.binds.length === 0) {
            Text('暂无绑定家人，请先添加')
              .fontSize(18)
              .fontColor('#999999')
              .margin({ top: 12 })
          } else {
            ForEach(this.binds, (bind: FamilyBind) => {
              Row() {
                Column({ space: 4 }) {
                  Text(`${bind.familyName}（${bind.relation ?? '家人'}）`)
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                  Text(`登录手机号：${bind.familyPhone ?? ''}`)
                    .fontSize(16)
                    .fontColor('#666666')
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#ffffff')
              .borderRadius(12)
              .margin({ bottom: 10 })
            }, (bind: FamilyBind) => (bind.id ?? 0).toString())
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
  Field(label: string, value: string, onChange: (v: string) => void, type: InputType = InputType.Normal) {
    Column({ space: 6 }) {
      Text(label)
        .fontSize(16)
        .fontColor('#666666')
        .width('100%')
      TextInput({ text: value })
        .type(type)
        .fontSize(20)
        .height(56)
        .onChange(onChange)
    }
    .width('100%')
  }
}
