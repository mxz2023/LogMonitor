import { LogFilter, LogLevel, LogManager } from '../model/LogModel';
import { LogCollector } from 'entry/src/main/ets/pages/LogCollector';

@Component
export struct LogFilterComponent {
  @State private filter: LogFilter = { minLevel: LogLevel.VERBOSE };
  @State private showFilterPanel: boolean = false;
  @State private availableModules: string[] = [];
  @State private availableTags: string[] = [];
  @State private selectedModules: string[] = [];
  @State private selectedTags: string[] = [];
  @State private keyword: string = '';
  @State private selectedLevel: LogLevel = LogLevel.VERBOSE;
  
  private logManager: LogManager = LogManager.getInstance();
  private logCollector: LogCollector = LogCollector.getInstance();

  aboutToAppear() {
    // 获取当前过滤条件
    this.filter = this.logManager.getFilter();
    this.selectedLevel = this.filter.minLevel || LogLevel.VERBOSE;
    this.selectedModules = this.filter.modules || [];
    this.selectedTags = this.filter.tags || [];
    this.keyword = this.filter.keyword || '';
    
    // 获取可用的模块和标签列表
    // 在实际应用中，这些应该从日志收集器中获取
    this.availableModules = [
      'UI', 'Network', 'Database', 'Bluetooth', 'Location', 'Media', 'System'
    ];
    
    this.availableTags = [
      'Activity', 'Service', 'Fragment', 'View', 'Controller', 'Model', 'API'
    ];
  }

  build() {
    Column() {
      Row() {
        // 过滤器按钮
        Button({ type: ButtonType.Normal }) {
          Row() {
            Image($r('app.media.ic_filter'))
              .width(20)
              .height(20)
            Text('过滤')
              .fontSize(14)
              .margin({ left: 4 })
          }
        }
        .height(36)
        .backgroundColor('#f0f0f0')
        .onClick(() => {
          this.showFilterPanel = !this.showFilterPanel;
        })

        // 搜索框
        TextInput({ placeholder: '搜索日志...', text: this.keyword })
          .height(36)
          .backgroundColor('#f0f0f0')
          .borderRadius(18)
          .padding({ left: 12, right: 12 })
          .margin({ left: 8 })
          .layoutWeight(1)
          .onChange((value: string) => {
            this.keyword = value;
            this.applyFilter();
          })

        // 清空按钮
        Button({ type: ButtonType.Normal }) {
          Image($r('app.media.ic_clear'))
            .width(20)
            .height(20)
        }
        .height(36)
        .backgroundColor('#f0f0f0')
        .margin({ left: 8 })
        .onClick(() => {
          this.logCollector.clearLogs();
        })

        // 开始/停止按钮
        Toggle({ type: ToggleType.Switch, isOn: true })
          .margin({ left: 8 })
          .onChange((isOn: boolean) => {
            if (isOn) {
              this.logCollector.startCollecting();
            } else {
              this.logCollector.stopCollecting();
            }
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })

      // 过滤面板（可折叠）
      if (this.showFilterPanel) {
        Column() {
          // 日志级别选择
          Text('日志级别')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 8, bottom: 8 })

          Row() {
            ForEach([LogLevel.VERBOSE, LogLevel.DEBUG, LogLevel.INFO, LogLevel.WARN, LogLevel.ERROR, LogLevel.FATAL], (level: LogLevel) => {
              Button({ type: ButtonType.Capsule }) {
                Text(this.getLevelName(level))
                  .fontSize(12)
                  .fontColor(this.selectedLevel <= level ? Color.White : '#333333')
              }
              .backgroundColor(this.selectedLevel <= level ? this.getLevelColor(level) : '#f0f0f0')
              .height(28)
              .margin({ right: 8 })
              .onClick(() => {
                this.selectedLevel = level;
                this.applyFilter();
              })
            })
          }
          .width('100%')
          .margin({ bottom: 16 })

          // 模块选择
          Text('模块')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 8, bottom: 8 })

          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(this.availableModules, (module: string) => {
              Button({ type: ButtonType.Capsule }) {
                Text(module)
                  .fontSize(12)
                  .fontColor(this.selectedModules.includes(module) ? Color.White : '#333333')
              }
              .backgroundColor(this.selectedModules.includes(module) ? '#2196F3' : '#f0f0f0')
              .height(28)
              .margin({ right: 8, bottom: 8 })
              .onClick(() => {
                if (this.selectedModules.includes(module)) {
                  this.selectedModules = this.selectedModules.filter(m => m !== module);
                } else {
                  this.selectedModules.push(module);
                }
                this.applyFilter();
              })
            })
          }
          .width('100%')
          .margin({ bottom: 16 })

          // 标签选择
          Text('标签')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 8, bottom: 8 })

          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(this.availableTags, (tag: string) => {
              Button({ type: ButtonType.Capsule }) {
                Text(tag)
                  .fontSize(12)
                  .fontColor(this.selectedTags.includes(tag) ? Color.White : '#333333')
              }
              .backgroundColor(this.selectedTags.includes(tag) ? '#2196F3' : '#f0f0f0')
              .height(28)
              .margin({ right: 8, bottom: 8 })
              .onClick(() => {
                if (this.selectedTags.includes(tag)) {
                  this.selectedTags = this.selectedTags.filter(t => t !== tag);
                } else {
                  this.selectedTags.push(tag);
                }
                this.applyFilter();
              })
            })
          }
          .width('100%')
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#f9f9f9')
        .borderRadius(8)
      }
    }
    .width('100%')
  }

  /**
   * 应用过滤条件
   */
  private applyFilter(): void {
    const newFilter: LogFilter = {
      minLevel: this.selectedLevel,
      keyword: this.keyword,
      modules: this.selectedModules.length > 0 ? this.selectedModules : undefined,
      tags: this.selectedTags.length > 0 ? this.selectedTags : undefined
    };
    
    this.logManager.setFilter(newFilter);
  }

  /**
   * 获取日志级别名称
   */
  private getLevelName(level: LogLevel): string {
    switch (level) {
      case LogLevel.VERBOSE: return 'VERBOSE';
      case LogLevel.DEBUG: return 'DEBUG';
      case LogLevel.INFO: return 'INFO';
      case LogLevel.WARN: return 'WARN';
      case LogLevel.ERROR: return 'ERROR';
      case LogLevel.FATAL: return 'FATAL';
      default: return '';
    }
  }

  /**
   * 获取日志级别颜色
   */
  private getLevelColor(level: LogLevel): string {
    switch (level) {
      case LogLevel.VERBOSE: return '#9E9E9E';
      case LogLevel.DEBUG: return '#2196F3';
      case LogLevel.INFO: return '#4CAF50';
      case LogLevel.WARN: return '#FF9800';
      case LogLevel.ERROR: return '#F44336';
      case LogLevel.FATAL: return '#9C27B0';
      default: return '#000000';
    }
  }
}