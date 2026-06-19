import { util } from '@kit.ArkTS'
import {
  Article, CatalogIndex, RailwayLine, RailwayTerm, Station, StationFile, TrainModel
} from '../model/CatalogModels'
import { AppContext } from './AppContext'

type CatalogEntity = StationFile | RailwayLine | TrainModel | RailwayTerm | Article

export class CatalogValidationResult {
  errors: string[] = []
  warnings: string[] = []
}

class CatalogServiceImpl {
  private stations: Station[] = []
  private lines: RailwayLine[] = []
  private trainModels: TrainModel[] = []
  private terms: RailwayTerm[] = []
  private articles: Article[] = []
  private loaded: boolean = false
  private validation: CatalogValidationResult = new CatalogValidationResult()

  private async readJson<T>(path: string): Promise<T> {
    const bytes = await AppContext.get().resourceManager.getRawFileContent(path)
    const decoder = new util.TextDecoder('utf-8')
    return JSON.parse(decoder.decodeToString(bytes)) as T
  }

  private async loadDomain<T extends CatalogEntity>(directory: string): Promise<T[]> {
    const index = await this.readJson<CatalogIndex>(`data/${directory}/index.json`)
    const enabled = index.entries
      .filter(entry => entry.enabled)
      .sort((left, right) => left.order - right.order)
    const result: T[] = []
    const ids: Set<string> = new Set()
    for (const entry of enabled) {
      try {
        const entity = await this.readJson<T>(`data/${directory}/${entry.file}`)
        if (ids.has(entity.id)) {
          this.validation.errors.push(`${directory} 中存在重复 ID：${entity.id}`)
          continue
        }
        if (entity.id !== entry.id) {
          this.validation.errors.push(`${directory}/${entry.file} 的 ID 与索引不一致`)
          continue
        }
        ids.add(entity.id)
        result.push(entity)
      } catch (error) {
        this.validation.errors.push(`无法读取 ${directory}/${entry.file}：${String(error)}`)
      }
    }
    return result
  }

  async load(force: boolean = false): Promise<CatalogValidationResult> {
    if (this.loaded && !force) {
      return this.validation
    }
    this.validation = new CatalogValidationResult()
    const rawStations = await this.loadDomain<StationFile>('stations')
    this.stations = rawStations.map((item: StationFile): Station => {
      const station: Station = {
        id: item.id,
        name: item.name,
        province: item.province,
        city: item.city,
        type: item.type,
        level: item.level,
        lineIds: item.lines,
        description: item.description,
        x: item.x,
        y: item.y
      }
      return station
    })
    this.lines = await this.loadDomain<RailwayLine>('railway_lines')
    this.trainModels = await this.loadDomain<TrainModel>('train_models')
    this.terms = await this.loadDomain<RailwayTerm>('railway_terms')
    this.articles = await this.loadDomain<Article>('articles')
    this.validateReferences()
    this.loaded = true
    return this.validation
  }

  private validateReferences(): void {
    const stationIds = new Set(this.stations.map(item => item.id))
    const lineIds = new Set(this.lines.map(item => item.id))
    this.stations.forEach(station => {
      if (station.x < 0 || station.x > 100 || station.y < 0 || station.y > 100) {
        this.validation.errors.push(`车站 ${station.name} 的地图坐标超出范围`)
      }
      station.lineIds.forEach(lineId => {
        if (!lineIds.has(lineId)) {
          this.validation.warnings.push(`车站 ${station.name} 引用了不存在的线路 ${lineId}`)
        }
      })
    })
    this.lines.forEach(line => {
      line.stationIds.forEach(stationId => {
        if (!stationIds.has(stationId)) {
          this.validation.errors.push(`线路 ${line.name} 引用了不存在的车站 ${stationId}`)
        }
      })
    })
  }

  getStations(): Station[] {
    return this.stations
  }

  getLines(): RailwayLine[] {
    return this.lines
  }

  getTrainModels(): TrainModel[] {
    return this.trainModels
  }

  getTerms(): RailwayTerm[] {
    return this.terms
  }

  getArticles(): Article[] {
    return this.articles
  }

  getStation(id: string): Station | undefined {
    return this.stations.find(item => item.id === id)
  }

  getLine(id: string): RailwayLine | undefined {
    return this.lines.find(item => item.id === id)
  }

  getTrainModel(id: string): TrainModel | undefined {
    return this.trainModels.find(item => item.id === id)
  }

  searchStations(keyword: string): Station[] {
    const value = keyword.trim().toLowerCase()
    return value.length === 0 ? this.stations :
      this.stations.filter(item => `${item.name}${item.province}${item.city}`.toLowerCase().includes(value))
  }

  searchLines(keyword: string): RailwayLine[] {
    const value = keyword.trim().toLowerCase()
    return value.length === 0 ? this.lines :
      this.lines.filter(item => `${item.name}${item.type}`.toLowerCase().includes(value))
  }

  searchTrainModels(keyword: string): TrainModel[] {
    const value = keyword.trim().toLowerCase()
    return value.length === 0 ? this.trainModels :
      this.trainModels.filter(item => `${item.name}${item.category}${item.manufacturer}`.toLowerCase().includes(value))
  }
}

export const CatalogService = new CatalogServiceImpl()

