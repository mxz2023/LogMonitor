import { HashMap } from "@kit.ArkTS";

/**
 * 日志级别枚举
 */
export enum LogLevel {
  VERBOSE = "0",
  DEBUG = "1",
  INFO = "2",
  WARN = "3",
  ERROR = "4",
  FATAL = "5"
}


/**
 * 日志级别对应的颜色
 */
export let LogLevelColor:Record<LogLevel, string> = {
  [LogLevel.VERBOSE]: '#9E9E9E', // 灰色
  [LogLevel.DEBUG]: '#2196F3',  // 蓝色
  [LogLevel.INFO]: '#4CAF50',   // 绿色
  [LogLevel.WARN]: '#FF9800',   // 橙色
  [LogLevel.ERROR]: '#F44336',  // 红色
  [LogLevel.FATAL]: '#9C27B0'   // 紫色
}

/**
 * 日志级别对应的标签
 */
export const LogLevelTag:Record<LogLevel, string> = {
  [LogLevel.VERBOSE]: 'V',
  [LogLevel.DEBUG]: 'D',
  [LogLevel.INFO]: 'I',
  [LogLevel.WARN]: 'W',
  [LogLevel.ERROR]: 'E',
  [LogLevel.FATAL]: 'F'
}

/**
 * 日志项接口
 */
export interface LogItem {
  id: string;         // 唯一标识
  timestamp: number;  // 时间戳
  level: LogLevel;    // 日志级别
  tag: string;        // 日志标签
  module: string;     // 所属模块
  message: string;    // 日志内容
  details?: string;   // 详细信息（可选）
}

/**
 * 日志过滤条件
 */
export interface LogFilter {
  minLevel?: LogLevel;  // 最小日志级别
  modules?: string[];   // 模块过滤
  tags?: string[];      // 标签过滤
  keyword?: string;     // 关键词过滤
}

/**
 * 日志管理类
 */
export class LogManager {
  private static instance: LogManager;
  private logs: Array<LogItem> = [];
  private currentFilter: LogFilter = { minLevel: LogLevel.VERBOSE };
  private listeners: Array<(logs: Array<LogItem>) => void> = [];

  private constructor() {
    // 私有构造函数，防止外部直接创建实例
  }

  /**
   * 获取单例实例
   */
  public static getInstance(): LogManager {
    if (!LogManager.instance) {
      LogManager.instance = new LogManager();
    }
    return LogManager.instance;
  }

  /**
   * 添加日志
   * @param log 日志项
   */
  public addLog(log: LogItem): void {
    this.logs.push(log);
    this.notifyListeners();
  }

  /**
   * 清空日志
   */
  public clearLogs(): void {
    this.logs = [];
    this.notifyListeners();
  }

  /**
   * 设置过滤条件
   * @param filter 过滤条件
   */
  public setFilter(filter: LogFilter): void {
    this.currentFilter = filter;
    this.notifyListeners();
  }

  /**
   * 获取当前过滤条件
   */
  public getFilter(): LogFilter {
    return this.currentFilter;
  }

  /**
   * 获取过滤后的日志
   */
  public getFilteredLogs(): Array<LogItem> {
    return this.logs.filter(log => this.matchFilter(log));
  }

  /**
   * 添加日志变化监听器
   * @param listener 监听器函数
   */
  public addListener(listener: (logs: Array<LogItem>) => void): void {
    this.listeners.push(listener);
  }

  /**
   * 移除日志变化监听器
   * @param listener 监听器函数
   */
  public removeListener(listener: (logs: Array<LogItem>) => void): void {
    const index = this.listeners.indexOf(listener);
    if (index !== -1) {
      this.listeners.splice(index, 1);
    }
  }

  /**
   * 通知所有监听器
   */
  private notifyListeners(): void {
    const filteredLogs = this.getFilteredLogs();
    for (const listener of this.listeners) {
      listener(filteredLogs);
    }
  }

  /**
   * 判断日志是否匹配过滤条件
   * @param log 日志项
   */
  private matchFilter(log: LogItem): boolean {
    const filter = this.currentFilter;
    
    // 日志级别过滤
    if (filter.minLevel !== undefined && log.level < filter.minLevel) {
      return false;
    }
    
    // 模块过滤
    if (filter.modules && filter.modules.length > 0 && !filter.modules.includes(log.module)) {
      return false;
    }
    
    // 标签过滤
    if (filter.tags && filter.tags.length > 0 && !filter.tags.includes(log.tag)) {
      return false;
    }
    
    // 关键词过滤
    if (filter.keyword && filter.keyword.trim() !== '') {
      const keyword = filter.keyword.toLowerCase();
      const messageContainsKeyword = log.message.toLowerCase().includes(keyword);
      const detailsContainsKeyword = log.details ? log.details.toLowerCase().includes(keyword) : false;
      if (!messageContainsKeyword && !detailsContainsKeyword) {
        return false;
      }
    }
    
    return true;
  }
}