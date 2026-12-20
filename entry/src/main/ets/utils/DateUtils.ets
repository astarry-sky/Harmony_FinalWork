export class DateUtils {
  static pad2(value: number): string {
    return value < 10 ? '0' + value.toString() : value.toString();
  }

  static startOfDay(date: Date): Date {
    return new Date(date.getFullYear(), date.getMonth(), date.getDate(), 0, 0, 0, 0);
  }

  static formatDate(date: Date): string {
    return date.getFullYear().toString() + '-' + DateUtils.pad2(date.getMonth() + 1) + '-' +
      DateUtils.pad2(date.getDate());
  }

  static formatDateTime(date: Date): string {
    return DateUtils.formatDate(date) + ' ' + DateUtils.pad2(date.getHours()) + ':' +
      DateUtils.pad2(date.getMinutes());
  }

  static parseDate(dateText: string): Date {
    let parts: string[] = dateText.split('-');
    if (parts.length < 3) {
      return new Date(0);
    }
    let year: number = Number(parts[0]);
    let month: number = Number(parts[1]);
    let day: number = Number(parts[2]);
    return new Date(year, month - 1, day, 0, 0, 0, 0);
  }

  static addDays(date: Date, days: number): Date {
    let result: Date = new Date(date.getTime());
    result.setDate(result.getDate() + days);
    return result;
  }

  static daysAgoString(days: number, now: Date = new Date()): string {
    return DateUtils.formatDate(DateUtils.addDays(now, -days));
  }

  static dateTimeDaysAgo(days: number, hour: number, minute: number, now: Date = new Date()): string {
    let date: Date = DateUtils.addDays(now, -days);
    date.setHours(hour, minute, 0, 0);
    return date.toISOString();
  }

  static daysSince(dateText: string, now: Date = new Date()): number {
    let target: Date = DateUtils.parseDate(dateText);
    let today: Date = DateUtils.startOfDay(now);
    let diff: number = today.getTime() - target.getTime();
    return Math.floor(diff / (24 * 60 * 60 * 1000));
  }

  static isDueForWatering(lastWateredDate: string, intervalDays: number, now: Date = new Date()): boolean {
    if (intervalDays <= 0) {
      return true;
    }
    return DateUtils.daysSince(lastWateredDate, now) >= intervalDays;
  }

  static daysUntilWatering(lastWateredDate: string, intervalDays: number, now: Date = new Date()): number {
    let left: number = intervalDays - DateUtils.daysSince(lastWateredDate, now);
    return left > 0 ? left : 0;
  }

  static nextWateringDate(lastWateredDate: string, intervalDays: number): Date {
    return DateUtils.addDays(DateUtils.parseDate(lastWateredDate), intervalDays);
  }

  static reminderDate(last: string, interval: number, hour: number, minute: number, now: Date): Date {
    let due = DateUtils.nextWateringDate(last, interval);
    let target = due > now ? due : new Date(now.getTime());
    target.setHours(hour, minute, 0, 0);
    return target <= now ? DateUtils.addDays(target, 1) : target;
  }

  static formatMonthDay(dateText: string): string {
    let date: Date = new Date(dateText);
    if (isNaN(date.getTime())) {
      let parsed: Date = DateUtils.parseDate(dateText);
      return (parsed.getMonth() + 1).toString() + '月' + parsed.getDate().toString() + '日';
    }
    return (date.getMonth() + 1).toString() + '月' + date.getDate().toString() + '日';
  }

  static formatTime(dateText: string): string {
    let date: Date = new Date(dateText);
    if (isNaN(date.getTime())) {
      return '';
    }
    return DateUtils.pad2(date.getHours()) + ':' + DateUtils.pad2(date.getMinutes());
  }

  static relativeTime(dateText: string, now: Date = new Date()): string {
    let date: Date = new Date(dateText);
    if (isNaN(date.getTime())) {
      return dateText;
    }
    let diffDays: number = Math.floor((DateUtils.startOfDay(now).getTime() -
      DateUtils.startOfDay(date).getTime()) / (24 * 60 * 60 * 1000));
    if (diffDays <= 0) {
      return '今天 ' + DateUtils.formatTime(dateText);
    }
    if (diffDays === 1) {
      return '昨天 ' + DateUtils.formatTime(dateText);
    }
    return diffDays.toString() + ' 天前';
  }

  static greeting(now: Date = new Date()): string {
    let hour: number = now.getHours();
    if (hour < 6) {
      return '夜深了';
    }
    if (hour < 11) {
      return '早上好';
    }
    if (hour < 14) {
      return '中午好';
    }
    if (hour < 18) {
      return '下午好';
    }
    return '晚上好';
  }

  static weekdayLabel(date: Date): string {
    let names: string[] = ['日', '一', '二', '三', '四', '五', '六'];
    return names[date.getDay()];
  }
}
