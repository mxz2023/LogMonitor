import { LogItemComponent } from '../components/LogItem';
import { LogFilterComponent } from '../components/LogFilter';
import { LogItem, LogManager } from '../model/LogModel';
import { LogCollector } from 'entry/src/main/ets/pages/LogCollector';
import { MyDataSource } from '../common/MyDataSource';

@Entry
@ComponentV2
export struct Index {
  private logDataSource: MyDataSource<LogItem> = new MyDataSource();
  private logManager: LogManager = LogManager.getInstance();
  private logCollector: LogCollector = LogCollector.getInstance();
  private logListener: (logs: Array<LogItem>) => void = () =>{ };

  aboutToAppear() {
    // 创建日志变化监听器
    this.logListener = (logs: Array<LogItem>) => {
      this.logDataSource.pushDataList(logs)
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
        LazyForEach(this.logDataSource, (log: LogItem) => {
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