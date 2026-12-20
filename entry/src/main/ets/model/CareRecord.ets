export interface CareRecord {
  id: number;
  plantId: number;
  careType: string;
  note: string;
  recordedAt: string;
}

export interface CareRecordView {
  id: number;
  plantId: number;
  plantName: string;
  careType: string;
  note: string;
  recordedAt: string;
}

export interface DailyCareCount {
  date: string;
  label: string;
  count: number;
}

export interface CareStats {
  plantCount: number;
  dueCount: number;
  records7Days: number;
  completionRate: number;
  recentActivity: string;
}
