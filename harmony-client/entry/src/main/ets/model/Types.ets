/**
 * 与后端接口对应的数据模型。字段命名与后端 JSON 保持一致。
 */

export interface ApiResponse<T> {
  code: number;
  message: string;
  data: T;
}

export interface Elderly {
  id?: number;
  name: string;
  age?: number;
  gender?: string;
  diseaseHistory?: string;
  emergencyContact?: string;
  phone?: string;
  remark?: string;
  createdTime?: string;
}

export interface FamilyBind {
  id?: number;
  elderlyId: number;
  familyName: string;
  familyPhone?: string;
  relation?: string;
  bindTime?: string;
}

export interface HeartRateRecord {
  id?: number;
  elderlyId: number;
  heartRate: number;
  riskLevel?: string;
  message?: string;
  recordTime?: string;
}

export interface AlertRecord {
  id: number;
  elderlyId: number;
  alertType: string;
  riskLevel?: string;
  message?: string;
  status: string;
  isFalseAlarm?: boolean;
  triggerTime?: string;
}

export interface HelpRequest {
  id?: number;
  elderlyId: number;
  message?: string;
  location?: string;
  status?: string;
  requestTime?: string;
}

export interface HeartRateAddParams {
  elderlyId: number;
  heartRate: number;
  lowThreshold?: number;
  highThreshold?: number;
}

export interface HelpRequestParams {
  elderlyId: number;
  message?: string;
  location?: string;
}

export interface AlertStatusUpdateParams {
  alertId: number;
  status: string;
  isFalseAlarm?: boolean;
}

export interface IdParam {
  id: number;
}

/** 预警类型与状态的中文展示映射。 */
export class Labels {
  static alertType(type: string): string {
    if (type === 'fall') {
      return '跌倒预警';
    }
    if (type === 'heart_rate') {
      return '心率异常';
    }
    if (type === 'help') {
      return '一键求助';
    }
    return type;
  }

  static status(status: string): string {
    if (status === 'unhandled') {
      return '未处理';
    }
    if (status === 'contacted') {
      return '已联系';
    }
    if (status === 'handled') {
      return '已处理';
    }
    if (status === 'false_alarm') {
      return '误报';
    }
    return status;
  }

  static risk(level?: string): string {
    if (level === 'high') {
      return '高风险';
    }
    if (level === 'medium') {
      return '中风险';
    }
    if (level === 'low') {
      return '低风险';
    }
    if (level === 'normal') {
      return '正常';
    }
    return level ?? '';
  }
}
