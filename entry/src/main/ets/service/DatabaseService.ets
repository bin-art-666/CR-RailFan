import { relationalStore } from '@kit.ArkData'
import { util } from '@kit.ArkTS'
import { TripRecord, TripRecordInput, UserStatistics } from '../model/CatalogModels'
import { AppContext } from './AppContext'

const STORE_CONFIG: relationalStore.StoreConfig = {
  name: 'cr_rail_fan.db',
  securityLevel: relationalStore.SecurityLevel.S1
}

class DatabaseServiceImpl {
  private store?: relationalStore.RdbStore

  async initialize(): Promise<void> {
    this.store = await relationalStore.getRdbStore(AppContext.get(), STORE_CONFIG)
    await this.store.executeSql(`CREATE TABLE IF NOT EXISTS trip_record (
      id TEXT PRIMARY KEY, date TEXT NOT NULL, train_no TEXT NOT NULL,
      from_station_id TEXT NOT NULL, to_station_id TEXT NOT NULL,
      railway_line_id TEXT, train_model_id TEXT, seat_type TEXT,
      distance REAL DEFAULT 0, price REAL DEFAULT 0, rating INTEGER DEFAULT 0,
      note TEXT, create_time TEXT NOT NULL)`)
    await this.store.executeSql(`CREATE TABLE IF NOT EXISTS favorite (
      id TEXT PRIMARY KEY, target_id TEXT NOT NULL, target_type TEXT NOT NULL,
      create_time TEXT NOT NULL, UNIQUE(target_id, target_type))`)
    await this.store.executeSql(`CREATE TABLE IF NOT EXISTS check_in (
      id TEXT PRIMARY KEY, target_id TEXT NOT NULL, target_type TEXT NOT NULL,
      check_in_time TEXT NOT NULL, note TEXT, UNIQUE(target_id, target_type))`)
  }

  private getStore(): relationalStore.RdbStore {
    if (!this.store) {
      throw new Error('Database has not been initialized')
    }
    return this.store
  }

  private notifyChanged(): void {
    const revision = AppStorage.get<number>('dataRevision') ?? 0
    AppStorage.set('dataRevision', revision + 1)
  }

  async isFavorite(targetId: string, targetType: string): Promise<boolean> {
    const result = await this.getStore().querySql(
      'SELECT COUNT(*) AS total FROM favorite WHERE target_id = ? AND target_type = ?',
      [targetId, targetType])
    result.goToFirstRow()
    const found = result.getLong(result.getColumnIndex('total')) > 0
    result.close()
    return found
  }

  async toggleFavorite(targetId: string, targetType: string): Promise<boolean> {
    const store = this.getStore()
    if (await this.isFavorite(targetId, targetType)) {
      await store.executeSql('DELETE FROM favorite WHERE target_id = ? AND target_type = ?', [targetId, targetType])
      this.notifyChanged()
      return false
    }
    await store.insert('favorite', {
      id: util.generateRandomUUID(),
      target_id: targetId,
      target_type: targetType,
      create_time: new Date().toISOString()
    })
    this.notifyChanged()
    return true
  }

  async isCheckedIn(targetId: string, targetType: string): Promise<boolean> {
    const result = await this.getStore().querySql(
      'SELECT COUNT(*) AS total FROM check_in WHERE target_id = ? AND target_type = ?',
      [targetId, targetType])
    result.goToFirstRow()
    const found = result.getLong(result.getColumnIndex('total')) > 0
    result.close()
    return found
  }

  async setCheckedIn(targetId: string, targetType: string, checked: boolean): Promise<void> {
    const store = this.getStore()
    const exists = await this.isCheckedIn(targetId, targetType)
    if (checked && !exists) {
      await store.insert('check_in', {
        id: util.generateRandomUUID(),
        target_id: targetId,
        target_type: targetType,
        check_in_time: new Date().toISOString(),
        note: ''
      })
    } else if (!checked && exists) {
      await store.executeSql('DELETE FROM check_in WHERE target_id = ? AND target_type = ?', [targetId, targetType])
    }
    this.notifyChanged()
  }

  async toggleCheckIn(targetId: string, targetType: string): Promise<boolean> {
    const next = !(await this.isCheckedIn(targetId, targetType))
    await this.setCheckedIn(targetId, targetType, next)
    return next
  }

  async getCheckedIds(targetType: string): Promise<string[]> {
    const result = await this.getStore().querySql(
      'SELECT target_id FROM check_in WHERE target_type = ? ORDER BY check_in_time DESC', [targetType])
    const ids: string[] = []
    while (result.goToNextRow()) {
      ids.push(result.getString(result.getColumnIndex('target_id')))
    }
    result.close()
    return ids
  }

  async getFavoriteIds(targetType: string): Promise<string[]> {
    const result = await this.getStore().querySql(
      'SELECT target_id FROM favorite WHERE target_type = ? ORDER BY create_time DESC', [targetType])
    const ids: string[] = []
    while (result.goToNextRow()) {
      ids.push(result.getString(result.getColumnIndex('target_id')))
    }
    result.close()
    return ids
  }

  async createTrip(input: TripRecordInput): Promise<string> {
    if (!input.date || !input.trainNo || !input.fromStationId || !input.toStationId) {
      throw new Error('日期、车次、出发站和到达站不能为空')
    }
    if (input.distance < 0 || input.price < 0 || input.rating < 0 || input.rating > 5) {
      throw new Error('里程、票价或评分不合法')
    }
    const store = this.getStore()
    const id = util.generateRandomUUID()
    store.beginTransaction()
    try {
      await store.insert('trip_record', {
        id,
        date: input.date,
        train_no: input.trainNo.trim().toUpperCase(),
        from_station_id: input.fromStationId,
        to_station_id: input.toStationId,
        railway_line_id: input.railwayLineId,
        train_model_id: input.trainModelId,
        seat_type: input.seatType,
        distance: input.distance,
        price: input.price,
        rating: input.rating,
        note: input.note,
        create_time: new Date().toISOString()
      })
      await this.insertCheckInIfMissing(input.fromStationId, 'station')
      await this.insertCheckInIfMissing(input.toStationId, 'station')
      if (input.railwayLineId.length > 0) {
        await this.insertCheckInIfMissing(input.railwayLineId, 'line')
      }
      store.commit()
    } catch (error) {
      store.rollBack()
      throw new Error(String(error))
    }
    this.notifyChanged()
    return id
  }

  private async insertCheckInIfMissing(targetId: string, targetType: string): Promise<void> {
    if (!(await this.isCheckedIn(targetId, targetType))) {
      await this.getStore().insert('check_in', {
        id: util.generateRandomUUID(),
        target_id: targetId,
        target_type: targetType,
        check_in_time: new Date().toISOString(),
        note: '由乘车记录自动生成'
      })
    }
  }

  async getTrips(): Promise<TripRecord[]> {
    const result = await this.getStore().querySql('SELECT * FROM trip_record ORDER BY date DESC, create_time DESC')
    const trips: TripRecord[] = []
    while (result.goToNextRow()) {
      trips.push(this.readTrip(result))
    }
    result.close()
    return trips
  }

  async getTrip(id: string): Promise<TripRecord | undefined> {
    const result = await this.getStore().querySql('SELECT * FROM trip_record WHERE id = ?', [id])
    let trip: TripRecord | undefined
    if (result.goToFirstRow()) {
      trip = this.readTrip(result)
    }
    result.close()
    return trip
  }

  private readTrip(result: relationalStore.ResultSet): TripRecord {
    return {
      id: result.getString(result.getColumnIndex('id')),
      date: result.getString(result.getColumnIndex('date')),
      trainNo: result.getString(result.getColumnIndex('train_no')),
      fromStationId: result.getString(result.getColumnIndex('from_station_id')),
      toStationId: result.getString(result.getColumnIndex('to_station_id')),
      railwayLineId: result.getString(result.getColumnIndex('railway_line_id')),
      trainModelId: result.getString(result.getColumnIndex('train_model_id')),
      seatType: result.getString(result.getColumnIndex('seat_type')),
      distance: result.getDouble(result.getColumnIndex('distance')),
      price: result.getDouble(result.getColumnIndex('price')),
      rating: result.getLong(result.getColumnIndex('rating')),
      note: result.getString(result.getColumnIndex('note')),
      createTime: result.getString(result.getColumnIndex('create_time'))
    }
  }

  async deleteTrip(id: string): Promise<void> {
    await this.getStore().executeSql('DELETE FROM trip_record WHERE id = ?', [id])
    this.notifyChanged()
  }

  async getStatistics(): Promise<UserStatistics> {
    const result = await this.getStore().querySql(`SELECT
      (SELECT COUNT(*) FROM trip_record) AS trip_count,
      (SELECT COALESCE(SUM(distance), 0) FROM trip_record) AS total_distance,
      (SELECT COUNT(*) FROM check_in WHERE target_type = 'station') AS station_count,
      (SELECT COUNT(*) FROM check_in WHERE target_type = 'line') AS line_count,
      (SELECT COUNT(*) FROM favorite) AS favorite_count`)
    result.goToFirstRow()
    const statistics: UserStatistics = {
      tripCount: result.getLong(result.getColumnIndex('trip_count')),
      totalDistance: result.getDouble(result.getColumnIndex('total_distance')),
      visitedStationCount: result.getLong(result.getColumnIndex('station_count')),
      visitedLineCount: result.getLong(result.getColumnIndex('line_count')),
      favoriteCount: result.getLong(result.getColumnIndex('favorite_count'))
    }
    result.close()
    return statistics
  }
}

export const DatabaseService = new DatabaseServiceImpl()

