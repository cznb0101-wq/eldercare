import { HttpClient } from './HttpClient';
import {
  AlertRecord,
  AlertStatusUpdateParams,
  Elderly,
  FamilyBind,
  HeartRateAddParams,
  HeartRateRecord,
  HelpRequest,
  HelpRequestParams,
  IdParam
} from '../model/Types';

/**
 * 后端 13 个 REST 接口的统一调用入口。
 */
export class ApiService {
  // ===== 老人信息 =====
  static listElderly(): Promise<Elderly[]> {
    return HttpClient.get<Elderly[]>('/api/elderly/list');
  }

  static addElderly(elderly: Elderly): Promise<Elderly> {
    return HttpClient.post<Elderly>('/api/elderly/add', elderly);
  }

  static updateElderly(elderly: Elderly): Promise<Elderly> {
    return HttpClient.post<Elderly>('/api/elderly/update', elderly);
  }

  static deleteElderly(id: number): Promise<void> {
    const param: IdParam = { id: id };
    return HttpClient.post<void>('/api/elderly/delete', param);
  }

  // ===== 心率 =====
  static addHeartRate(params: HeartRateAddParams): Promise<HeartRateRecord> {
    return HttpClient.post<HeartRateRecord>('/api/heart-rate/add', params);
  }

  static listHeartRate(elderlyId: number): Promise<HeartRateRecord[]> {
    const params: Record<string, string | number> = {};
    params.elderlyId = elderlyId;
    return HttpClient.get<HeartRateRecord[]>('/api/heart-rate/list', params);
  }

  // ===== 预警 =====
  static listAlerts(elderlyId?: number, alertType?: string, status?: string): Promise<AlertRecord[]> {
    const params: Record<string, string | number> = {};
    if (elderlyId !== undefined) {
      params.elderlyId = elderlyId;
    }
    if (alertType) {
      params.alertType = alertType;
    }
    if (status) {
      params.status = status;
    }
    return HttpClient.get<AlertRecord[]>('/api/alert/list', params);
  }

  static updateAlertStatus(params: AlertStatusUpdateParams): Promise<AlertRecord> {
    return HttpClient.post<AlertRecord>('/api/alert/update-status', params);
  }

  // ===== 一键求助 =====
  static requestHelp(params: HelpRequestParams): Promise<HelpRequest> {
    return HttpClient.post<HelpRequest>('/api/help/request', params);
  }

  static listHelp(elderlyId?: number): Promise<HelpRequest[]> {
    const params: Record<string, string | number> = {};
    if (elderlyId !== undefined) {
      params.elderlyId = elderlyId;
    }
    return HttpClient.get<HelpRequest[]>('/api/help/list', params);
  }

  // ===== 家人绑定 =====
  static addFamilyBind(bind: FamilyBind): Promise<FamilyBind> {
    return HttpClient.post<FamilyBind>('/api/family-bind/add', bind);
  }

  static listFamilyBind(elderlyId?: number): Promise<FamilyBind[]> {
    const params: Record<string, string | number> = {};
    if (elderlyId !== undefined) {
      params.elderlyId = elderlyId;
    }
    return HttpClient.get<FamilyBind[]>('/api/family-bind/list', params);
  }
}
