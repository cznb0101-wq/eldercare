import { http } from '@kit.NetworkKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { Config } from '../common/Config';
import { ApiResponse } from '../model/Types';

/**
 * 封装 @kit.NetworkKit 的 HTTP 请求，统一解析后端 { code, message, data } 结构。
 * 出错时抛出 Error，由页面捕获并 Toast 提示，避免页面崩溃。
 */
export class HttpClient {
  private static buildUrl(path: string, params?: Record<string, string | number>): string {
    let url = Config.BASE_URL + path;
    if (params) {
      const parts: string[] = [];
      Object.keys(params).forEach((key) => {
        const value = params[key];
        if (value !== undefined && value !== null) {
          parts.push(`${key}=${encodeURIComponent(String(value))}`);
        }
      });
      if (parts.length > 0) {
        url += '?' + parts.join('&');
      }
    }
    return url;
  }

  private static async request<T>(url: string, method: http.RequestMethod, body?: object): Promise<T> {
    const request = http.createHttp();
    try {
      const options: http.HttpRequestOptions = {
        method: method,
        header: { 'Content-Type': 'application/json' },
        connectTimeout: 8000,
        readTimeout: 8000
      };
      if (body !== undefined) {
        options.extraData = JSON.stringify(body);
      }
      const response = await request.request(url, options);
      if (response.responseCode !== 200) {
        throw new Error(`网络错误（HTTP ${response.responseCode}）`);
      }
      const parsed = JSON.parse(response.result as string) as ApiResponse<T>;
      if (parsed.code !== 200) {
        throw new Error(parsed.message || '请求失败');
      }
      return parsed.data;
    } catch (err) {
      const e = err as BusinessError;
      throw new Error(e.message || '网络请求失败，请检查后端服务');
    } finally {
      request.destroy();
    }
  }

  static get<T>(path: string, params?: Record<string, string | number>): Promise<T> {
    return HttpClient.request<T>(HttpClient.buildUrl(path, params), http.RequestMethod.GET);
  }

  static post<T>(path: string, body: object): Promise<T> {
    return HttpClient.request<T>(HttpClient.buildUrl(path), http.RequestMethod.POST, body);
  }
}
