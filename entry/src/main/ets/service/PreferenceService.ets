import { preferences } from '@kit.ArkData'
import { HuaweiUser } from '../model/CatalogModels'
import { AppContext } from './AppContext'

const PREFERENCES_NAME = 'cr_rail_fan_preferences'
const USER_KEY = 'huawei_user'

class PreferenceServiceImpl {
  private store?: preferences.Preferences

  private async getStore(): Promise<preferences.Preferences> {
    if (!this.store) {
      this.store = await preferences.getPreferences(AppContext.get(), PREFERENCES_NAME)
    }
    return this.store
  }

  async initialize(): Promise<void> {
    const user = await this.getHuaweiUser()
    AppStorage.setOrCreate('huaweiUserJson', user ? JSON.stringify(user) : '')
    AppStorage.set('huaweiUserJson', user ? JSON.stringify(user) : '')
    AppStorage.setOrCreate('dataRevision', 0)
  }

  async saveHuaweiUser(user: HuaweiUser): Promise<void> {
    const store = await this.getStore()
    await store.put(USER_KEY, JSON.stringify(user))
    await store.flush()
    AppStorage.set('huaweiUserJson', JSON.stringify(user))
  }

  async getHuaweiUser(): Promise<HuaweiUser | undefined> {
    const store = await this.getStore()
    const raw = await store.get(USER_KEY, '') as string
    if (raw.length === 0) {
      return undefined
    }
    try {
      return JSON.parse(raw) as HuaweiUser
    } catch (_) {
      return undefined
    }
  }

  async clearHuaweiUser(): Promise<void> {
    const store = await this.getStore()
    await store.delete(USER_KEY)
    await store.flush()
    AppStorage.set('huaweiUserJson', '')
  }
}

export const PreferenceService = new PreferenceServiceImpl()
