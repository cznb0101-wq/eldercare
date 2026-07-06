import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

const STORE_NAME = 'eldercare_session';

/** 持久化的登录态数据结构。 */
export interface SessionData {
  role: string;
  elderlyId: number;
  elderlyName: string;
  personName: string;
}

/**
 * 登录态本地持久化，应用重启后可恢复会话。
 */
export class SessionStore {
  private static context: common.UIAbilityContext | null = null;

  static init(ctx: common.UIAbilityContext): void {
    SessionStore.context = ctx;
  }

  private static getStore(): preferences.Preferences | null {
    const ctx: common.UIAbilityContext | null = SessionStore.context;
    if (ctx === null) {
      return null;
    }
    try {
      const options: preferences.Options = { name: STORE_NAME };
      return preferences.getPreferencesSync(ctx, options);
    } catch (e) {
      return null;
    }
  }

  static save(role: string, elderlyId: number, elderlyName: string, personName: string): void {
    const store: preferences.Preferences | null = SessionStore.getStore();
    if (store === null) {
      return;
    }
    try {
      store.putSync('role', role);
      store.putSync('elderlyId', elderlyId);
      store.putSync('elderlyName', elderlyName);
      store.putSync('personName', personName);
      store.flushSync();
    } catch (e) {
    }
  }

  static clear(): void {
    const store: preferences.Preferences | null = SessionStore.getStore();
    if (store === null) {
      return;
    }
    try {
      store.deleteSync('role');
      store.deleteSync('elderlyId');
      store.deleteSync('elderlyName');
      store.deleteSync('personName');
      store.flushSync();
    } catch (e) {
    }
  }

  static load(): SessionData | null {
    const store: preferences.Preferences | null = SessionStore.getStore();
    if (store === null) {
      return null;
    }
    try {
      const role: string = store.getSync('role', '') as string;
      const elderlyId: number = store.getSync('elderlyId', 0) as number;
      if (role.length === 0 || elderlyId <= 0) {
        return null;
      }
      const data: SessionData = {
        role: role,
        elderlyId: elderlyId,
        elderlyName: store.getSync('elderlyName', '') as string,
        personName: store.getSync('personName', '') as string
      };
      return data;
    } catch (e) {
      return null;
    }
  }
}
