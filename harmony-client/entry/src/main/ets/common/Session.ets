import { SessionData, SessionStore } from './SessionStore';

/**
 * 全局登录会话（进程内单例 + 本地持久化）。
 *
 * 后端为纯软件演示版、无账号体系，因此登录状态保存在前端：
 *   - 老人登录后 elderlyId 为其本人档案 ID；
 *   - 家人登录后 elderlyId 为其绑定的老人 ID（决定家人能看到哪位老人的信息）。
 */
export class Session {
  private static role: string = '';
  private static elderlyId: number = 0;
  private static elderlyName: string = '';
  private static personName: string = '';

  static loginElder(elderlyId: number, name: string): void {
    Session.role = 'elder';
    Session.elderlyId = elderlyId;
    Session.elderlyName = name;
    Session.personName = name;
    SessionStore.save(Session.role, Session.elderlyId, Session.elderlyName, Session.personName);
  }

  static loginFamily(elderlyId: number, elderlyName: string, familyName: string): void {
    Session.role = 'family';
    Session.elderlyId = elderlyId;
    Session.elderlyName = elderlyName;
    Session.personName = familyName;
    SessionStore.save(Session.role, Session.elderlyId, Session.elderlyName, Session.personName);
  }

  static logout(): void {
    Session.role = '';
    Session.elderlyId = 0;
    Session.elderlyName = '';
    Session.personName = '';
    SessionStore.clear();
  }

  /** 从本地存储恢复登录态，成功返回 true。 */
  static restore(): boolean {
    const data: SessionData | null = SessionStore.load();
    if (data === null) {
      return false;
    }
    Session.role = data.role;
    Session.elderlyId = data.elderlyId;
    Session.elderlyName = data.elderlyName;
    Session.personName = data.personName;
    return Session.isLoggedIn();
  }

  static isLoggedIn(): boolean {
    return Session.role.length > 0 && Session.elderlyId > 0;
  }

  static isElder(): boolean {
    return Session.role === 'elder';
  }

  static isFamily(): boolean {
    return Session.role === 'family';
  }

  static getRole(): string {
    return Session.role;
  }

  static getElderlyId(): number {
    return Session.elderlyId;
  }

  static getElderlyName(): string {
    return Session.elderlyName;
  }

  static getPersonName(): string {
    return Session.personName;
  }
}
