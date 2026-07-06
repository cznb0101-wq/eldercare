import { promptAction } from '@kit.ArkUI';
import { ApiService } from '../../api/ApiService';
import { Auth } from '../../common/Auth';
import { Session } from '../../common/Session';
import { Elderly } from '../../model/Types';
import { NavBar } from '../../components/NavBar';

/**
 * 老人个人资料：仅编辑当前登录老人自己的档案信息。
 */
@Entry
@Component
struct ElderManage {
  private elderlyId: number = Session.getElderlyId();
  @State name: string = '';
  @State age: string = '';
  @State gender: string = '';
  @State diseaseHistory: string = '';
  @State emergencyContact: string = '';
  @State phone: string = '';
  @State loading: boolean = false;

  aboutToAppear(): void {
    if (!Auth.requireElder()) {
      return;
    }
    this.elderlyId = Session.getElderlyId();
    this.loadProfile();
  }

  async loadProfile(): Promise<void> {
    this.loading = true;
    try {
      const list: Elderly[] = await ApiService.listElderly();
      const me: Elderly | undefined = list.find((e) => e.id === this.elderlyId);
      if (me) {
        this.name = me.name;
        this.age = me.age ? me.age.toString() : '';
        this.gender = me.gender ?? '';
        this.diseaseHistory = me.diseaseHistory ?? '';
        this.emergencyContact = me.emergencyContact ?? '';
        this.phone = me.phone ?? '';
      }
    } catch (err) {
      promptAction.showToast({ message: (err as Error).message });
    } finally {
      this.loading = false;
    }
  }

  async save(): Promise<void> {
    if (this.name.trim().length === 0) {
      promptAction.showToast({ message: '请输入姓名' });
      return;
    }
    const elderly: Elderly = {
      id: this.elderlyId,
      name: this.name.trim(),
      age: this.age.length > 0 ? Number.parseInt(this.age) : undefined,
      gender: this.gender,
      diseaseHistory: this.diseaseHistory,
      emergencyContact: this.emergencyContact,
      phone: this.phone
    };
    try {
      await ApiService.updateElderly(elderly);
      Session.loginElder(this.elderlyId, elderly.name);
      promptAction.showToast({ message: '个人资料已保存' });
    } catch (err) {
      promptAction.showToast({ message: (err as Error).message });
    }
  }

  build() {
    Column() {
      NavBar('个人资料')

      Scroll() {
        Column({ space: 16 }) {
          Text(`编辑 ${Session.getElderlyName()} 的档案`)
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .width('100%')

          this.FormField('姓名', this.name, (v) => { this.name = v; })
          this.FormField('年龄', this.age, (v) => { this.age = v; }, InputType.Number)
          this.FormField('性别', this.gender, (v) => { this.gender = v; })
          this.FormField('基础病史', this.diseaseHistory, (v) => { this.diseaseHistory = v; })
          this.FormField('紧急联系人', this.emergencyContact, (v) => { this.emergencyContact = v; })
          this.FormField('联系电话', this.phone, (v) => { this.phone = v; }, InputType.PhoneNumber)

          Button(this.loading ? '加载中…' : '保存资料')
            .width('100%')
            .height(64)
            .fontSize(22)
            .backgroundColor('#2e7d32')
            .enabled(!this.loading)
            .onClick(() => this.save())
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
