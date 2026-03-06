import http from '@ohos.net.http';
import { ControlResult, HistoryPoint, LatestData } from '../models/Types';

const JSON_HEADERS: Record<string, string> = {
  'Content-Type': 'application/json'
};

function parseBody(data: http.HttpResponse): Object {
  const body: string = data.result as string;
  return JSON.parse(body) as Object;
}

function ensureSuccess(code: number): void {
  if (code < 200 || code >= 300) {
    throw new Error(`HTTP ${code}`);
  }
}

export class ApiService {
  static async getLatest(baseUrl: string, deviceId: string): Promise<LatestData> {
    const client = http.createHttp();
    try {
      const result = await client.request(`${baseUrl}/api/latest?device_id=${deviceId}`, {
        method: http.RequestMethod.GET,
        expectDataType: http.HttpDataType.STRING
      });
      ensureSuccess(result.responseCode);
      return parseBody(result) as LatestData;
    } finally {
      client.destroy();
    }
  }

  static async getHistory(baseUrl: string, deviceId: string, limit: number = 60): Promise<HistoryPoint[]> {
    const client = http.createHttp();
    try {
      const result = await client.request(
        `${baseUrl}/api/history?device_id=${deviceId}&limit=${limit}`,
        {
          method: http.RequestMethod.GET,
          expectDataType: http.HttpDataType.STRING
        }
      );
      ensureSuccess(result.responseCode);
      return parseBody(result) as HistoryPoint[];
    } finally {
      client.destroy();
    }
  }

  static async sendControl(
    baseUrl: string,
    deviceId: string,
    cmd: string,
    value: string | number | boolean
  ): Promise<ControlResult> {
    const client = http.createHttp();
    try {
      const result = await client.request(`${baseUrl}/api/control`, {
        method: http.RequestMethod.POST,
        header: JSON_HEADERS,
        extraData: JSON.stringify({
          device_id: deviceId,
          cmd,
          value
        }),
        expectDataType: http.HttpDataType.STRING
      });
      ensureSuccess(result.responseCode);
      return parseBody(result) as ControlResult;
    } finally {
      client.destroy();
    }
  }
}
