import { relationalStore } from '@kit.ArkData';
import { AppConstants } from '../constants/AppConstants';
import { DatabaseSchema } from './DatabaseSchema';

export class DatabaseManager {
  private static instance: DatabaseManager = new DatabaseManager();
  private store: relationalStore.RdbStore | null = null;
  private opening: Promise<relationalStore.RdbStore> | null = null;

  static getInstance(): DatabaseManager {
    return DatabaseManager.instance;
  }

  initialize(context: Context): Promise<relationalStore.RdbStore> {
    if (this.store !== null) {
      return Promise.resolve(this.store);
    }
    if (this.opening !== null) {
      return this.opening;
    }
    this.opening = this.open(context);
    return this.opening;
  }

  private async open(context: Context): Promise<relationalStore.RdbStore> {
    try {
      let config: relationalStore.StoreConfig = {
        name: AppConstants.DB_NAME,
        securityLevel: relationalStore.SecurityLevel.S1
      };
      let store: relationalStore.RdbStore = await relationalStore.getRdbStore(context, config);
      await store.executeSql(DatabaseSchema.CREATE_PLANTS);
      await store.executeSql(DatabaseSchema.CREATE_CARE_RECORDS);
      await store.executeSql('CREATE TABLE IF NOT EXISTS journal (' +
        'id INTEGER PRIMARY KEY AUTOINCREMENT, plantId INTEGER NOT NULL, photo TEXT, body TEXT, stamp TEXT)');
      await store.executeSql('CREATE TRIGGER IF NOT EXISTS cleanup_journal AFTER DELETE ON plants ' +
        'BEGIN DELETE FROM journal WHERE plantId = OLD.id; END');
      this.store = store;
      return store;
    } finally {
      this.opening = null;
    }
  }
}
