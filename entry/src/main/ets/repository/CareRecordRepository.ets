import { relationalStore } from '@kit.ArkData';
import { DatabaseManager } from '../database/DatabaseManager';
import { DatabaseSchema } from '../database/DatabaseSchema';
import { CareRecord } from '../model/CareRecord';

export class CareRecordRepository {
  private context: Context;

  constructor(context: Context) {
    this.context = context;
  }

  private async store(): Promise<relationalStore.RdbStore> {
    return DatabaseManager.getInstance().initialize(this.context);
  }

  async insert(record: CareRecord): Promise<number> {
    let rdb: relationalStore.RdbStore = await this.store();
    let values: relationalStore.ValuesBucket = {
      plantId: record.plantId,
      careType: record.careType,
      note: record.note,
      recordedAt: record.recordedAt
    };
    return rdb.insert(DatabaseSchema.CARE_RECORDS_TABLE, values);
  }

  async listAll(): Promise<CareRecord[]> {
    let rdb: relationalStore.RdbStore = await this.store();
    let predicates: relationalStore.RdbPredicates =
      new relationalStore.RdbPredicates(DatabaseSchema.CARE_RECORDS_TABLE);
    predicates.orderByDesc('recordedAt');
    let resultSet: relationalStore.ResultSet = await rdb.query(predicates, DatabaseSchema.CARE_COLUMNS);
    return this.readRows(resultSet);
  }

  async listByPlant(plantId: number): Promise<CareRecord[]> {
    let rdb: relationalStore.RdbStore = await this.store();
    let predicates: relationalStore.RdbPredicates =
      new relationalStore.RdbPredicates(DatabaseSchema.CARE_RECORDS_TABLE);
    predicates.equalTo('plantId', plantId);
    predicates.orderByDesc('recordedAt');
    let resultSet: relationalStore.ResultSet = await rdb.query(predicates, DatabaseSchema.CARE_COLUMNS);
    return this.readRows(resultSet);
  }

  async deleteByPlant(plantId: number): Promise<void> {
    let rdb: relationalStore.RdbStore = await this.store();
    let predicates: relationalStore.RdbPredicates =
      new relationalStore.RdbPredicates(DatabaseSchema.CARE_RECORDS_TABLE);
    predicates.equalTo('plantId', plantId);
    await rdb.delete(predicates);
  }

  private readRows(resultSet: relationalStore.ResultSet): CareRecord[] {
    let records: CareRecord[] = [];
    if (resultSet.rowCount <= 0) {
      resultSet.close();
      return records;
    }
    resultSet.goToFirstRow();
    do {
      records.push({
        id: resultSet.getLong(resultSet.getColumnIndex('id')),
        plantId: resultSet.getLong(resultSet.getColumnIndex('plantId')),
        careType: resultSet.getString(resultSet.getColumnIndex('careType')),
        note: resultSet.getString(resultSet.getColumnIndex('note')),
        recordedAt: resultSet.getString(resultSet.getColumnIndex('recordedAt'))
      });
    } while (resultSet.goToNextRow());
    resultSet.close();
    return records;
  }
}
