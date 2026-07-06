import { promptAction } from '@kit.ArkUI';
import { ApiService } from '../../api/ApiService';
import { Elderly } from '../../model/Types';

/**
 * 老人信息管理：增删改查。表单为空时新增，选择某位老人后变为编辑。
 */
@Entry
@Component
struct ElderManage {
  @State elderlyList: Elderly[] = [];
  @State editingId: number = 0;
  @State name: string = '';
  @State age: string = '';
  @State gender: string = '';
  @State diseaseHistory: string = '';
  @State emergencyContact: string = '';
  @State phone: string = '';

  aboutToAppear(): void {
    this.loadList();
  }

  async loadList(): Promise<void> {
    try {
      this.elderlyList = await ApiService.listElderly();
    } catch (err) {
      promptAction.showToast({ message: (err as Error).message });
    }
  }

  resetForm(): void {
    this.editingId = 0;
    this.name = '';
    this.age = '';
    this.gender = '';
    this.diseaseHistory = '';
    this.emergencyContact = '';
    this.phone = '';
  }

  fillForm(elderly: Elderly): void {
    this.editingId = elderly.id ?? 0;
    this.name = elderly.name;
    this.age = elderly.age ? elderly.age.toString() : '';
    this.gender = elderly.gender ?? '';
    this.diseaseHistory = elderly.diseaseHistory ?? '';
    this.emergencyContact = elderly.emergencyContact ?? '';
    this.phone = elderly.phone ?? '';
  }

  async save(): Promise<void> {
    if (this.name.trim().length === 0) {
      promptAction.showToast({ message: '请输入老人姓名' });
      return;
    }
    const elderly: Elderly = {
      name: this.name.trim(),
      age: this.age.length > 0 ? Number.parseInt(this.age) : undefined,
      gender: this.gender,
      diseaseHistory: this.diseaseHistory,
      emergencyContact: this.emergencyContact,
      phone: this.phone
    };
    try {
      if (this.editingId > 0) {
        elderly.id = this.editingId;
        await ApiService.updateElderly(elderly);
        promptAction.showToast({ message: '已更新老人信息' });
      } else {
        await ApiService.addElderly(elderly);
        promptAction.showToast({ message: '已添加老人' });
      }
      this.resetForm();
      this.loadList();
    } catch (err) {
      promptAction.showToast({ message: (err as Error).message });
    }
  }

  async remove(id: number): Promise<void> {
    try {
      await ApiService.deleteElderly(id);
      promptAction.showToast({ message: '已删除' });
      if (this.editingId === id) {
        this.resetForm();
      }
      this.loadList();
    } catch (err) {
      promptAction.showToast({ message: (err as Error).message });
    }
  }

  build() {
    Scroll() {
      Column({ space: 16 }) {
        Text(this.editingId > 0 ? '编辑老人信息' : '添加老人信息')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .width('100%')

        this.FormField('姓名', this.name, (v) => { this.name = v; })
        this.FormField('年龄', this.age, (v) => { this.age = v; }, InputType.Number)
        this.FormField('性别', this.gender, (v) => { this.gender = v; })
        this.FormField('基础病史', this.diseaseHistory, (v) => { this.diseaseHistory = v; })
        this.FormField('紧急联系人', this.emergencyContact, (v) => { this.emergencyContact = v; })
        this.FormField('联系电话', this.phone, (v) => { this.phone = v; }, InputType.PhoneNumber)

        Row({ space: 12 }) {
          Button(this.editingId > 0 ? '保存修改' : '添加')
            .layoutWeight(1)
            .height(64)
            .fontSize(22)
            .backgroundColor('#2e7d32')
            .onClick(() => this.save())
          if (this.editingId > 0) {
            Button('取消编辑')
              .layoutWeight(1)
              .height(64)
              .fontSize(22)
              .backgroundColor('#9e9e9e')
              .onClick(() => this.resetForm())
          }
        }
        .width('100%')

        Text('老人列表')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .width('100%')
          .margin({ top: 12 })

        ForEach(this.elderlyList, (elderly: Elderly) => {
          Row() {
            Column({ space: 4 }) {
              Text(`${elderly.name}（${elderly.age ?? '--'}岁 ${elderly.gender ?? ''}）`)
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
              Text(`病史：${elderly.diseaseHistory ?? '无'} · 联系人：${elderly.emergencyContact ?? '无'}`)
                .fontSize(15)
                .fontColor('#666666')
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Button('编辑')
              .height(48)
              .fontSize(16)
              .backgroundColor('#1565c0')
              .margin({ right: 8 })
              .onClick(() => this.fillForm(elderly))
            Button('删除')
              .height(48)
              .fontSize(16)
              .backgroundColor('#c62828')
              .onClick(() => this.remove(elderly.id ?? 0))
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#ffffff')
          .borderRadius(12)
          .margin({ bottom: 10 })
        }, (elderly: Elderly) => (elderly.id ?? 0).toString())
      }
      .width('100%')
      .padding(20)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }

  @Builder
  FormField(label: string, value: string, onChange: (v: string) => void, type: InputType = InputType.Normal) {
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
