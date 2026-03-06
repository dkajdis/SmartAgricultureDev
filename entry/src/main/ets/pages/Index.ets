import { ApiService } from '../services/ApiService';
import { HistoryPoint, LatestData } from '../models/Types';

@Entry
@Component
struct Index {
  @State serverUrl: string = 'http://10.79.224.232:8000';
  @State deviceId: string = 'esp32-01';
  @State loading: boolean = false;
  @State errorText: string = '';
  @State controlText: string = '';
  @State latest: LatestData = {
    device_id: 'esp32-01',
    ts: '',
    is_online: false
  };
  @State history: HistoryPoint[] = [];

  private pollTimer: number = -1;

  aboutToAppear(): void {
    this.refreshAll();
    this.pollTimer = setInterval(() => {
      this.refreshAll();
    }, 3000) as number;
  }

  aboutToDisappear(): void {
    if (this.pollTimer !== -1) {
      clearInterval(this.pollTimer);
      this.pollTimer = -1;
    }
  }

  private async refreshAll(): Promise<void> {
    if (this.loading) {
      return;
    }
    this.loading = true;
    this.errorText = '';
    try {
      this.latest = await ApiService.getLatest(this.serverUrl, this.deviceId);
      this.history = await ApiService.getHistory(this.serverUrl, this.deviceId, 20);
    } catch (e) {
      this.errorText = `Load failed: ${JSON.stringify(e)}`;
    } finally {
      this.loading = false;
    }
  }

  private async sendControl(cmd: string, value: string): Promise<void> {
    this.controlText = '';
    try {
      const result = await ApiService.sendControl(this.serverUrl, this.deviceId, cmd, value);
      this.controlText = `Control ${result.status}: ${result.request_id}`;
    } catch (e) {
      this.controlText = `Control failed: ${JSON.stringify(e)}`;
    }
  }

  private formatNum(value?: number): string {
    if (value === undefined || value === null) {
      return '--';
    }
    return `${value}`;
  }

  build() {
    Scroll() {
      Column({ space: 10 }) {
        Text('Smart Agriculture Dashboard')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)

        TextInput({ text: this.serverUrl, placeholder: 'Backend URL' })
          .onChange((val: string) => {
            this.serverUrl = val.trim();
          })

        TextInput({ text: this.deviceId, placeholder: 'Device ID' })
          .onChange((val: string) => {
            this.deviceId = val.trim();
          })

        Row({ space: 8 }) {
          Button('Refresh')
            .onClick(() => {
              this.refreshAll();
            })

          Button('Pump ON')
            .onClick(() => {
              this.sendControl('pump', 'on');
            })

          Button('Pump OFF')
            .onClick(() => {
              this.sendControl('pump', 'off');
            })
        }

        Text(`Online: ${this.latest.is_online ? 'YES' : 'NO'}`)
        Text(`Temp: ${this.formatNum(this.latest.temp)}`)
        Text(`Humidity: ${this.formatNum(this.latest.humi)}`)
        Text(`Light: ${this.formatNum(this.latest.light)}`)
        Text(`CO2: ${this.formatNum(this.latest.co2)}`)
        Text(`Latest TS: ${this.latest.ts || '--'}`)

        if (this.errorText) {
          Text(this.errorText)
            .fontColor(Color.Red)
        }

        if (this.controlText) {
          Text(this.controlText)
            .fontColor(0xff006600)
        }

        Text('History')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)

        ForEach(this.history, (item: HistoryPoint) => {
          Text(
            `${item.ts} | T:${this.formatNum(item.temp)} H:${this.formatNum(item.humi)} L:${this.formatNum(item.light)} C:${this.formatNum(item.co2)}`
          )
            .fontSize(12)
        }, (item: HistoryPoint) => item.ts)
      }
      .width('100%')
      .padding(16)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
  }
}

