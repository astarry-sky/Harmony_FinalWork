export interface Plant {
  id: number;
  name: string;
  species: string;
  location: string;
  coverPath: string;
  wateringIntervalDays: number;
  lastWateredDate: string;
  notes: string;
  reminderEnabled: boolean;
  reminderHour: number;
  reminderMinute: number;
  reminderId: number;
  createdAt: string;
}

export interface PlantRouteParams {
  plantId: number;
}

export interface CareRecordRouteParams {
  plantId: number;
}
