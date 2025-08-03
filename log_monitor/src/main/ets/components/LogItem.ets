import { LogItem as LogItemModel, LogLevelColor, LogLevelTag } from '../model/LogModel';

@Component
export struct LogItemComponent {
  @Prop log: LogItemModel;
  @State isExpanded: boolean = false;

  build() {
    Column() {
      Row() {
        // 日志级别标签
        Text(LogLevelTag[this.log.level])
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(LogLevelColor[this.log.level])
          .backgroundColor(Color.Transparent)
          .width(24)
          .height(24)
          .textAlign(TextAlign.Center)
          .borderRadius(12)
          .border({ width: 1, color: LogLevelColor[this.log.level] })

        // 时间戳
        Text(this.formatTime(this.log.timestamp))
          .fontSize(12)
          .fontColor('#666666')
          .margin({ left: 8 })

        // 模块和标签
        Text(`[${this.log.module}][${this.log.tag}]`)
          .fontSize(12)
          .fontColor('#333333')
          .fontWeight(FontWeight.Bold)
          .margin({ left: 8 })

        Blank()

        // 展开/收起按钮
        if (this.log.details) {
          Image(this.isExpanded ? $r('app.media.ic_arrow_up') : $r('app.media.ic_arrow_down'))
            .width(20)
            .height(20)
            .onClick(() => {
              this.isExpanded = !this.isExpanded;
            })
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })

      // 日志消息
      Text(this.log.message)
        .fontSize(14)
        .fontColor('#333333')
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 8 })
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .maxLines(this.isExpanded ? 999 : 2)

      // 详细信息（展开时显示）
      if (this.isExpanded && this.log.details) {
        Text(this.log.details)
          .fontSize(12)
          .fontColor('#666666')
          .backgroundColor('#F5F5F5')
          .width('100%')
          .padding(16)
          .margin({ bottom: 8 })
      }
    }
    .width('100%')
    .borderRadius(8)
    .backgroundColor(Color.White)
    .margin({ bottom: 8 })
    .onClick(() => {
      if (this.log.details) {
        this.isExpanded = !this.isExpanded;
      }
    })
  }

  /**
   * 格式化时间戳为可读时间
   */
  private formatTime(timestamp: number): string {
    const date = new Date(timestamp);
    const hours = date.getHours().toString().padStart(2, '0');
    const minutes = date.getMinutes().toString().padStart(2, '0');
    const seconds = date.getSeconds().toString().padStart(2, '0');
    const milliseconds = date.getMilliseconds().toString().padStart(3, '0');
    return `${hours}:${minutes}:${seconds}.${milliseconds}`;
  }
}