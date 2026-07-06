import { router } from '@kit.ArkUI';
import { Session } from './Session';

/**
 * 页面级权限守卫：确保老人/家人只能访问各自端页面。
 */
export class Auth {
  static requireLogin(): boolean {
    if (!Session.isLoggedIn()) {
      router.replaceUrl({ url: 'pages/Index' });
      return false;
    }
    return true;
  }

  static requireElder(): boolean {
    if (!Auth.requireLogin()) {
      return false;
    }
    if (!Session.isElder()) {
      if (Session.isFamily()) {
        router.replaceUrl({ url: 'pages/family/FamilyHome' });
      } else {
        router.replaceUrl({ url: 'pages/Index' });
      }
      return false;
    }
    return true;
  }

  static requireFamily(): boolean {
    if (!Auth.requireLogin()) {
      return false;
    }
    if (!Session.isFamily()) {
      if (Session.isElder()) {
        router.replaceUrl({ url: 'pages/elder/ElderHome' });
      } else {
        router.replaceUrl({ url: 'pages/Index' });
      }
      return false;
    }
    return true;
  }
}
