export class DatabaseSchema {
  static readonly PLANTS_TABLE: string = 'plants';
  static readonly CARE_RECORDS_TABLE: string = 'care_records';

  static readonly PLANT_COLUMNS: string[] = [
    'id', 'name', 'species', 'location', 'coverPath', 'wateringIntervalDays', 'lastWateredDate',
    'notes', 'reminderEnabled', 'reminderHour', 'reminderMinute', 'reminderId', 'createdAt'
  ];

  static readonly CARE_COLUMNS: string[] = ['id', 'plantId', 'careType', 'note', 'recordedAt'];

  static readonly CREATE_PLANTS: string =
    'CREATE TABLE IF NOT EXISTS plants (' +
      'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
      'name TEXT NOT NULL, ' +
      'species TEXT NOT NULL, ' +
      'location TEXT NOT NULL, ' +
      'coverPath TEXT NOT NULL, ' +
      'wateringIntervalDays INTEGER NOT NULL, ' +
      'lastWateredDate TEXT NOT NULL, ' +
      'notes TEXT NOT NULL, ' +
      'reminderEnabled INTEGER NOT NULL, ' +
      'reminderHour INTEGER NOT NULL, ' +
      'reminderMinute INTEGER NOT NULL, ' +
      'reminderId INTEGER NOT NULL, ' +
      'createdAt TEXT NOT NULL)';

  static readonly CREATE_CARE_RECORDS: string =
    'CREATE TABLE IF NOT EXISTS care_records (' +
      'id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
      'plantId INTEGER NOT NULL, ' +
      'careType TEXT NOT NULL, ' +
      'note TEXT NOT NULL, ' +
      'recordedAt TEXT NOT NULL)';
}
