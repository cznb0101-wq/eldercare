/**
 * 全局配置。
 *
 * 模拟器访问本机后端使用 http://10.0.2.2:8080；
 * 真机调试请改成开发机的局域网 IP，例如 http://192.168.1.100:8080。
 */
export class Config {
  static readonly BASE_URL: string = 'http://10.0.2.2:8080';
  /** 演示用默认老人 ID（种子数据中的张爷爷）。 */
  static readonly DEFAULT_ELDERLY_ID: number = 1;
  /** 家人端轮询预警的间隔（毫秒），用于模拟跨设备实时提醒。 */
  static readonly ALERT_POLL_INTERVAL: number = 10000;
}
