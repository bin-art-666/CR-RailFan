import { promptAction } from '@kit.ArkUI'
import { EmptyView, SearchBox } from '../components/CommonComponents'
import { AppRoutes, IdRouteParam } from '../constants/AppRoutes'
import { RailwayLine, RailwayTerm, Station, TrainModel } from '../model/CatalogModels'
import { AppTheme, CLASSIC_THEME, GlassTokens, themeRadius } from '../model/ThemeModels'
import { CatalogService } from '../service/CatalogService'
import { DatabaseService } from '../service/DatabaseService'

export type CatalogPageType = 'station' | 'line' | 'train' | 'term'

@Component
export struct CatalogListPage {
  pathStack: NavPathStack = new NavPathStack()
  type: CatalogPageType = 'station'
  @StorageLink('dataRevision') dataRevision: number = 0
  @State keyword: string = ''
  @State favoriteIds: string[] = []
  @State checkedIds: string[] = []

  private theme: AppTheme = CLASSIC_THEME

  async aboutToAppear(): Promise<void> {
    this.favoriteIds = await DatabaseService.getFavoriteIds(this.type)
    this.checkedIds = await DatabaseService.getCheckedIds(this.type === 'line' ? 'line' : 'station')
  }

  private title(): string {
    if (this.type === 'station') return '车站图鉴'
    if (this.type === 'line') return '线路图鉴'
    if (this.type === 'train') return '车型图鉴'
    return '铁路术语'
  }

  @Builder
  private stationCard(station: Station) {
    Column({ space: 8 }) {
      Row() {
        Text(station.name).fontSize(18).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
        Blank()
        Text(this.checkedIds.includes(station.id) ? '✓ 已打卡' : '○ 未打卡')
          .fontSize(11).fontColor(this.theme.primaryColor)
      }
      Text(`${station.province} · ${station.city} · ${station.type}`)
        .fontSize(12).fontColor(this.theme.textSecondaryColor)
      Text(station.lineIds.map(id => CatalogService.getLine(id)?.name ?? id).join(' / '))
        .fontSize(12).fontColor(this.theme.textSecondaryColor).maxLines(2)
      Row({ space: 8 }) {
        Button('详情').onClick(() =>
          this.pathStack.pushPath(AppRoutes.path(AppRoutes.STATION_DETAIL, station.id)))
        Button(this.checkedIds.includes(station.id) ? '取消打卡' : '打卡')
          .onClick(async () => {
            await DatabaseService.toggleCheckIn(station.id, 'station')
            this.checkedIds = await DatabaseService.getCheckedIds('station')
          })
        Button(this.favoriteIds.includes(station.id) ? '★' : '☆')
          .onClick(async () => {
            await DatabaseService.toggleFavorite(station.id, 'station')
            this.favoriteIds = await DatabaseService.getFavoriteIds('station')
          })
      }
    }
    .alignItems(HorizontalAlign.Start).padding(16).width('100%')
    .backgroundColor(this.theme.surfaceColor)
    .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
    .border({ width: 1, color: GlassTokens.strokeSoft })
    .shadow({ radius: 16, color: GlassTokens.shadow, offsetY: 6 })
    .borderRadius(themeRadius(this.theme))
  }

  @Builder
  private lineCard(line: RailwayLine) {
    Column({ space: 8 }) {
      Row() {
        Text(line.name).fontSize(18).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
        Blank()
        Text(this.checkedIds.includes(line.id) ? '✓ 已乘坐' : '○ 未乘坐')
          .fontSize(11).fontColor(this.theme.primaryColor)
      }
      Text(`${line.type} · ${line.speed} km/h · ${line.length} km`)
        .fontSize(12).fontColor(this.theme.textSecondaryColor)
      Text(`${CatalogService.getStation(line.startStationId)?.name} → ${CatalogService.getStation(line.endStationId)?.name}`)
        .fontSize(13).fontColor(this.theme.textPrimaryColor)
      Row({ space: 8 }) {
        Button('详情').onClick(() =>
          this.pathStack.pushPath(AppRoutes.path(AppRoutes.LINE_DETAIL, line.id)))
        Button(this.checkedIds.includes(line.id) ? '取消标记' : '标记已乘')
          .onClick(async () => {
            await DatabaseService.toggleCheckIn(line.id, 'line')
            this.checkedIds = await DatabaseService.getCheckedIds('line')
          })
        Button(this.favoriteIds.includes(line.id) ? '★' : '☆')
          .onClick(async () => {
            await DatabaseService.toggleFavorite(line.id, 'line')
            this.favoriteIds = await DatabaseService.getFavoriteIds('line')
          })
      }
    }
    .alignItems(HorizontalAlign.Start).padding(16).width('100%')
    .backgroundColor(this.theme.surfaceColor)
    .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
    .border({ width: 1, color: GlassTokens.strokeSoft })
    .shadow({ radius: 16, color: GlassTokens.shadow, offsetY: 6 })
    .borderRadius(themeRadius(this.theme))
  }

  @Builder
  private trainCard(train: TrainModel) {
    Row({ space: 14 }) {
      Text('🚄').fontSize(32)
      Column({ space: 6 }) {
        Text(train.name).fontSize(18).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
        Text(`${train.category} · ${train.maxSpeed} km/h`).fontSize(12).fontColor(this.theme.textSecondaryColor)
        Text(train.manufacturer).fontSize(12).fontColor(this.theme.textSecondaryColor)
      }.alignItems(HorizontalAlign.Start).layoutWeight(1)
      Button(this.favoriteIds.includes(train.id) ? '★' : '☆')
        .onClick(async () => {
          await DatabaseService.toggleFavorite(train.id, 'train')
          this.favoriteIds = await DatabaseService.getFavoriteIds('train')
        })
    }
    .padding(16)
    .backgroundColor(this.theme.surfaceColor)
    .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
    .border({ width: 1, color: GlassTokens.strokeSoft })
    .shadow({ radius: 16, color: GlassTokens.shadow, offsetY: 6 })
    .borderRadius(themeRadius(this.theme))
    .onClick(() => this.pathStack.pushPath(AppRoutes.path(AppRoutes.TRAIN_DETAIL, train.id)))
  }

  build() {
    NavDestination() {
      Scroll() {
        Column({ space: 12 }) {
          SearchBox({ value: $keyword, placeholder: `搜索${this.title()}`, theme: this.theme })
          if (this.type === 'station') {
            ForEach(CatalogService.searchStations(this.keyword), (station: Station) => {
              this.stationCard(station)
            }, (station: Station) => station.id)
          } else if (this.type === 'line') {
            ForEach(CatalogService.searchLines(this.keyword), (line: RailwayLine) => {
              this.lineCard(line)
            }, (line: RailwayLine) => line.id)
          } else if (this.type === 'train') {
            ForEach(CatalogService.searchTrainModels(this.keyword), (train: TrainModel) => {
              this.trainCard(train)
            }, (train: TrainModel) => train.id)
          } else {
            ForEach(CatalogService.getTerms().filter(term =>
              this.keyword.length === 0 || `${term.title}${term.description}`.includes(this.keyword)),
            (term: RailwayTerm) => {
              Column({ space: 7 }) {
                Text(term.title).fontSize(18).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
                Text(term.category).fontSize(11).fontColor(this.theme.primaryColor)
                Text(term.description).fontSize(13).fontColor(this.theme.textSecondaryColor)
              }
              .alignItems(HorizontalAlign.Start).padding(16).width('100%')
              .backgroundColor(this.theme.surfaceColor)
              .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
              .border({ width: 1, color: GlassTokens.strokeSoft })
              .borderRadius(themeRadius(this.theme))
            }, (term: RailwayTerm) => term.id)
          }
        }
        .padding(16)
      }
      .backgroundColor(this.theme.backgroundColor)
    }
    .title(this.title())
  }
}

@Component
export struct CatalogDetailPage {
  pathStack: NavPathStack = new NavPathStack()
  type: CatalogPageType = 'station'
  param: IdRouteParam = new IdRouteParam()
  @StorageLink('dataRevision') dataRevision: number = 0
  @State favorite: boolean = false
  @State checked: boolean = false

  private theme: AppTheme = CLASSIC_THEME

  async aboutToAppear(): Promise<void> {
    this.favorite = await DatabaseService.isFavorite(this.param.id, this.type)
    if (this.type === 'station' || this.type === 'line') {
      this.checked = await DatabaseService.isCheckedIn(this.param.id, this.type)
    }
  }

  @Builder
  private stationDetail(station: Station) {
    Column({ space: 14 }) {
      Text(station.name).fontSize(28).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
      Text(`${station.province} · ${station.city} · ${station.type}`).fontColor(this.theme.textSecondaryColor)
      Text(station.description).fontSize(15).fontColor(this.theme.textPrimaryColor)
      Text('相关线路').fontSize(18).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
      ForEach(station.lineIds, (lineId: string) => {
        Button(CatalogService.getLine(lineId)?.name ?? lineId)
          .onClick(() => this.pathStack.pushPath(AppRoutes.path(AppRoutes.LINE_DETAIL, lineId)))
      })
      Row({ space: 10 }) {
        Button(this.checked ? '取消打卡' : '设为已打卡').backgroundColor(this.theme.primaryColor)
          .onClick(async () => {
            this.checked = await DatabaseService.toggleCheckIn(station.id, 'station')
          })
        Button(this.favorite ? '取消收藏' : '收藏')
          .onClick(async () => {
            this.favorite = await DatabaseService.toggleFavorite(station.id, 'station')
          })
      }
    }
  }

  @Builder
  private lineDetail(line: RailwayLine) {
    Column({ space: 14 }) {
      Text(line.name).fontSize(28).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
      Text(`${line.type} · 设计速度 ${line.speed} km/h · 全长 ${line.length} km`)
        .fontColor(this.theme.textSecondaryColor)
      Text(`${CatalogService.getStation(line.startStationId)?.name} → ${CatalogService.getStation(line.endStationId)?.name}`)
        .fontSize(18).fontColor(this.theme.primaryColor)
      Text(line.description).fontSize(15).fontColor(this.theme.textPrimaryColor)
      Text('主要车站').fontSize(18).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
      ForEach(line.stationIds, (stationId: string) => {
        Text(`• ${CatalogService.getStation(stationId)?.name ?? stationId}`).fontColor(this.theme.textPrimaryColor)
      })
      Row({ space: 10 }) {
        Button(this.checked ? '取消已乘标记' : '标记已乘坐').backgroundColor(this.theme.primaryColor)
          .onClick(async () => {
            this.checked = await DatabaseService.toggleCheckIn(line.id, 'line')
          })
        Button(this.favorite ? '取消收藏' : '收藏')
          .onClick(async () => {
            this.favorite = await DatabaseService.toggleFavorite(line.id, 'line')
          })
      }
    }
  }

  @Builder
  private trainDetail(train: TrainModel) {
    Column({ space: 14 }) {
      Text(train.name).fontSize(30).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
      Text(`${train.category} · ${train.maxSpeed} km/h`).fontSize(18).fontColor(this.theme.primaryColor)
      Text(`制造商：${train.manufacturer}`).fontColor(this.theme.textSecondaryColor)
      Text(train.description).fontSize(15).fontColor(this.theme.textPrimaryColor)
      Row({ space: 8 }) {
        ForEach(train.tags, (tag: string) => {
          Text(tag).padding({ left: 10, right: 10, top: 6, bottom: 6 })
            .backgroundColor(this.theme.backgroundColor).borderRadius(12)
            .fontColor(this.theme.textSecondaryColor)
        })
      }
      Button(this.favorite ? '取消收藏' : '收藏车型')
        .backgroundColor(this.theme.primaryColor)
        .onClick(async () => {
          this.favorite = await DatabaseService.toggleFavorite(train.id, 'train')
          promptAction.showToast({ message: this.favorite ? '已收藏' : '已取消收藏' })
        })
    }
  }

  build() {
    NavDestination() {
      Scroll() {
        Column() {
          if (this.type === 'station' && CatalogService.getStation(this.param.id)) {
            this.stationDetail(CatalogService.getStation(this.param.id) as Station)
          } else if (this.type === 'line' && CatalogService.getLine(this.param.id)) {
            this.lineDetail(CatalogService.getLine(this.param.id) as RailwayLine)
          } else if (this.type === 'train' && CatalogService.getTrainModel(this.param.id)) {
            this.trainDetail(CatalogService.getTrainModel(this.param.id) as TrainModel)
          } else {
            EmptyView({ title: '资料不存在', description: '这条资料可能已被移除', theme: this.theme })
          }
        }
        .alignItems(HorizontalAlign.Start)
        .padding(20)
        .width('100%')
      }
      .backgroundColor(this.theme.backgroundColor)
    }
    .title('资料详情')
  }
}
