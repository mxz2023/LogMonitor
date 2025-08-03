import hilog from '@ohos.hilog';
import { LogItem, LogLevel, LogManager } from './LogModel';

/**
 * 日志收集器类
 * 负责从系统收集日志并添加到日志管理器中
 */
export class LogCollector {
  private static instance: LogCollector;
  private isRunning: boolean = false;
  private logManager: LogManager;
  private mockLogInterval: number = -1; // 模拟日志生成的定时器ID
  
  // 模拟的模块列表
  private modules: string[] = [
    'UI', 'Network', 'Database', 'Bluetooth', 'Location', 'Media', 'System'
  ];
  
  // 模拟的标签列表
  private tags: string[] = [
    'Activity', 'Service', 'Fragment', 'View', 'Controller', 'Model', 'API'
  ];

  private constructor() {
    this.logManager = LogManager.getInstance();
  }

  /**
   * 获取单例实例
   */
  public static getInstance(): LogCollector {
    if (!LogCollector.instance) {
      LogCollector.instance = new LogCollector();
    }
    return LogCollector.instance;
  }

  /**
   * 开始收集日志
   */
  public startCollecting(): void {
    if (this.isRunning) {
      return;
    }
    
    this.isRunning = true;
    
    // 在实际应用中，这里应该调用系统API来获取日志
    // 由于鸿蒙系统限制，我们这里使用模拟数据进行演示
    this.startMockLogGeneration();
  }

  /**
   * 停止收集日志
   */
  public stopCollecting(): void {
    if (!this.isRunning) {
      return;
    }
    
    this.isRunning = false;
    
    // 停止模拟日志生成
    this.stopMockLogGeneration();
  }

  /**
   * 清空日志
   */
  public clearLogs(): void {
    this.logManager.clearLogs();
  }

  /**
   * 开始生成模拟日志
   * 注意：这只是为了演示，实际应用中应该从系统获取真实日志
   */
  private startMockLogGeneration(): void {
    // 每秒生成1-3条随机日志
    this.mockLogInterval = setInterval(() => {
      const count = Math.floor(Math.random() * 3) + 1;
      for (let i = 0; i < count; i++) {
        this.generateMockLog();
      }
    }, 1000);
  }

  /**
   * 停止生成模拟日志
   */
  private stopMockLogGeneration(): void {
    if (this.mockLogInterval !== -1) {
      clearInterval(this.mockLogInterval);
      this.mockLogInterval = -1;
    }
  }

  /**
   * 生成一条模拟日志
   */
  private generateMockLog(): void {
    const level = Math.floor(Math.random() * 6).toString() as LogLevel; // 随机日志级别
    const moduleIndex = Math.floor(Math.random() * this.modules.length);
    const tagIndex = Math.floor(Math.random() * this.tags.length);
    
    const module = this.modules[moduleIndex];
    const tag = this.tags[tagIndex];
    
    // 根据不同级别生成不同类型的日志消息
    let message = '';
    let details = '';
    
    switch (level) {
      case LogLevel.VERBOSE:
        message = `详细信息: ${module}模块正在执行常规操作`;
        details = `执行时间: ${new Date().toISOString()}`;
        break;
      case LogLevel.DEBUG:
        message = `调试信息: ${module}模块的${tag}组件状态更新`;
        details = `当前状态: { active: true, count: ${Math.floor(Math.random() * 100)} }`;
        break;
      case LogLevel.INFO:
        message = `${module}模块成功完成${tag}操作`;
        details = `操作ID: ${this.generateRandomId()}`;
        break;
      case LogLevel.WARN:
        message = `警告: ${module}模块的${tag}组件资源使用率高`;
        details = `当前使用率: ${70 + Math.floor(Math.random() * 20)}%`;
        break;
      case LogLevel.ERROR:
        message = `错误: ${module}模块的${tag}组件遇到异常`;
        details = `异常信息: Error: 操作失败，错误代码: ${Math.floor(Math.random() * 1000)}`;
        break;
      case LogLevel.FATAL:
        message = `严重错误: ${module}系统崩溃`;
        details = `崩溃原因: 内存溢出，堆栈信息: ${this.generateRandomStackTrace()}`;
        break;
    }
    
    const logItem: LogItem = {
      id: this.generateRandomId(),
      timestamp: Date.now(),
      level: level,
      tag: tag,
      module: module,
      message: message,
      details: details
    };
    
    this.logManager.addLog(logItem);
  }

  /**
   * 生成随机ID
   */
  private generateRandomId(): string {
    return Math.random().toString(36).substring(2, 15);
  }

  /**
   * 生成随机堆栈信息
   */
  private generateRandomStackTrace(): string {
    const methods = ['process', 'execute', 'render', 'update', 'initialize', 'loadData', 'connect'];
    const classes = ['Controller', 'Service', 'Manager', 'Provider', 'Factory', 'Builder'];
    
    let stackTrace = '';
    const depth = 3 + Math.floor(Math.random() * 3);
    
    for (let i = 0; i < depth; i++) {
      const methodIndex = Math.floor(Math.random() * methods.length);
      const classIndex = Math.floor(Math.random() * classes.length);
      const lineNumber = 100 + Math.floor(Math.random() * 900);
      
      stackTrace += `at ${this.modules[Math.floor(Math.random() * this.modules.length)]}.${classes[classIndex]}.${methods[methodIndex]}(${classes[classIndex]}.ets:${lineNumber})\n`;
    }
    
    return stackTrace;
  }
}