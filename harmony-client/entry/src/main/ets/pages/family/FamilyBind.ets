import { promptAction } from '@kit.ArkUI';
import { ApiService } from '../../api/ApiService';
import { Config } from '../../common/Config';
import { FamilyBind } from '../../model/Types';

/**
 * 家人绑定页：为老人添加家人绑定关系并展示已绑定家人列表。
 */
@Entry
@Component
struct FamilyBindPage {
  private elderlyId: number = Config.DEFAULT_ELDERLY_ID;
  @State binds: FamilyBind[] = [];
  @State familyName: string = '';
  @State familyPhone: string = '';
  @State relation: string = '';

  aboutToAppear(): void {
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
    try {
      await ApiService.addFamilyBind({
        elderlyId: this.elderlyId,
        familyName: this.familyName.trim(),
        familyPhone: this.familyPhone,
        relation: this.relation
      });
      promptAction.showToast({ message: '绑定成功' });
      this.familyName = '';
      this.familyPhone = '';
      this.relation = '';
      this.load();
    } catch (err) {
      promptAction.showToast({ message: (err as Error).message });
    }
  }

  build() {
    Scroll() {
      Column({ space: 16 }) {
        Text('家人绑定')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .width('100%')

        this.Field('家人姓名', this.familyName, (v) => { this.familyName = v; })
        this.Field('联系电话', this.familyPhone, (v) => { this.familyPhone = v; }, InputType.PhoneNumber)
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
          Text('暂无绑定家人')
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
                Text(bind.familyPhone ?? '')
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
