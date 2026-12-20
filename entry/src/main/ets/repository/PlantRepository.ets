import { relationalStore } from '@kit.ArkData';
import { DatabaseManager } from '../database/DatabaseManager';
import { DatabaseSchema } from '../database/DatabaseSchema';
import { Plant } from '../model/Plant';

export class PlantRepository {
  private context: Context;

  constructor(context: Context) {
    this.context = context;
  }

  private async store(): Promise<relationalStore.RdbStore> {
    return DatabaseManager.getInstance().initialize(this.context);
  }

  async listAll(): Promise<Plant[]> {
    let rdb: relationalStore.RdbStore = await this.store();
    let predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates(DatabaseSchema.PLANTS_TABLE);
    predicates.orderByAsc('createdAt');
    let resultSet: relationalStore.ResultSet = await rdb.query(predicates, DatabaseSchema.PLANT_COLUMNS);
    return this.readRows(resultSet);
  }

  async findById(id: number): Promise<Plant | null> {
    let rdb: relationalStore.RdbStore = await this.store();
    let predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates(DatabaseSchema.PLANTS_TABLE);
    predicates.equalTo('id', id);
    let resultSet: relationalStore.ResultSet = await rdb.query(predicates, DatabaseSchema.PLANT_COLUMNS);
    let plants: Plant[] = this.readRows(resultSet);
    return plants.length > 0 ? plants[0] : null;
  }

  async insert(plant: Plant): Promise<number> {
    let rdb: relationalStore.RdbStore = await this.store();
    let rowId: number = await rdb.insert(DatabaseSchema.PLANTS_TABLE, this.toBucket(plant));
    return rowId;
  }

  async update(plant: Plant): Promise<void> {
    let rdb: relationalStore.RdbStore = await this.store();
    let predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates(DatabaseSchema.PLANTS_TABLE);
    predicates.equalTo('id', plant.id);
    await rdb.update(this.toBucket(plant), predicates);
  }

  async deleteById(id: number): Promise<void> {
    let rdb: relationalStore.RdbStore = await this.store();
    let predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates(DatabaseSchema.PLANTS_TABLE);
    predicates.equalTo('id', id);
    await rdb.delete(predicates);
  }

  private toBucket(plant: Plant): relationalStore.ValuesBucket {
    let bucket: relationalStore.ValuesBucket = {
      name: plant.name,
      species: plant.species,
      location: plant.location,
      coverPath: plant.coverPath,
      wateringIntervalDays: plant.wateringIntervalDays,
      lastWateredDate: plant.lastWateredDate,
      notes: plant.notes,
      reminderEnabled: plant.reminderEnabled ? 1 : 0,
      reminderHour: plant.reminderHour,
      reminderMinute: plant.reminderMinute,
      reminderId: plant.reminderId,
      createdAt: plant.createdAt
    };
    return bucket;
  }

  private readRows(resultSet: relationalStore.ResultSet): Plant[] {
    let plants: Plant[] = [];
    if (resultSet.rowCount <= 0) {
      resultSet.close();
      return plants;
    }
    resultSet.goToFirstRow();
    do {
      plants.push({
        id: resultSet.getLong(resultSet.getColumnIndex('id')),
        name: resultSet.getString(resultSet.getColumnIndex('name')),
        species: resultSet.getString(resultSet.getColumnIndex('species')),
        location: resultSet.getString(resultSet.getColumnIndex('location')),
        coverPath: resultSet.getString(resultSet.getColumnIndex('coverPath')),
        wateringIntervalDays: resultSet.getLong(resultSet.getColumnIndex('wateringIntervalDays')),
        lastWateredDate: resultSet.getString(resultSet.getColumnIndex('lastWateredDate')),
        notes: resultSet.getString(resultSet.getColumnIndex('notes')),
        reminderEnabled: resultSet.getLong(resultSet.getColumnIndex('reminderEnabled')) === 1,
        reminderHour: resultSet.getLong(resultSet.getColumnIndex('reminderHour')),
        reminderMinute: resultSet.getLong(resultSet.getColumnIndex('reminderMinute')),
        reminderId: resultSet.getLong(resultSet.getColumnIndex('reminderId')),
        createdAt: resultSet.getString(resultSet.getColumnIndex('createdAt'))
      });
    } while (resultSet.goToNextRow());
    resultSet.close();
    return plants;
  }
}
