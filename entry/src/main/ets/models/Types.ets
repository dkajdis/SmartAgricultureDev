export interface LatestData {
  device_id: string;
  ts: string;
  temp?: number;
  humi?: number;
  light?: number;
  co2?: number;
  last_seen?: string;
  is_online: boolean;
}

export interface DeviceItem {
  device_id: string;
  last_seen?: string;
  is_online: boolean;
}

export interface HistoryPoint {
  ts: string;
  temp?: number;
  humi?: number;
  light?: number;
  co2?: number;
}

export interface ControlResult {
  request_id: string;
  topic: string;
  status: string;
}

