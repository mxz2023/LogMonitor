import { LogFilterComponent } from "log_monitor/src/main/ets/components/LogFilter";
import { LogItemComponent } from "log_monitor/src/main/ets/components/LogItem";
import { LogCollector } from "log_monitor/src/main/ets/model/LogCollector";
import { LogItem, LogManager } from "log_monitor/src/main/ets/model/LogModel";

@Entry
@Component
export struct Index {
  @State logs: Array<LogItem> = [];
  private logManager: LogManager = LogManager.getInstance();
  private logCollector: LogCollector = LogCollector.getInstance();
  private logListener: (logs: Array<LogItem>) => void = () =>{ };

  aboutToAppear() {
    // 创建日志变化监听器
    this.logListener = (logs: Array<LogItem>) => {
      this.logs = logs;
    };

    // 添加监听器
    this.logManager.addListener(this.logListener);

    // 开始收集日志
    this.logCollector.startCollecting();
  }

  aboutToDisappear() {
    // 移除监听器
    this.logManager.removeListener(this.logListener);

    // 停止收集日志
    this.logCollector.stopCollecting();
  }

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Text('日志监控器')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#FFFFFF')

      // 过滤器组件
      LogFilterComponent()
        .width('100%')

      // 日志列表
      List() {
        ForEach(this.logs, (log: LogItem) => {
          ListItem() {
            LogItemComponent({ log: log })
          }
        }, (log: LogItem) => log.id)
      }
      .width('100%')
      .layoutWeight(1)
      .padding(16)
      .backgroundColor('#F5F5F5')
      .divider({ strokeWidth: 1, color: '#EEEEEE', startMargin: 16, endMargin: 16 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}