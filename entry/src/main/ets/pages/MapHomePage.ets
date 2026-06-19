import { promptAction } from '@kit.ArkUI'
import { ChinaRailMap } from '../components/ChinaRailMap'
import { GlassIconButton, SearchBox, StatCard } from '../components/CommonComponents'
import { RailwayLine, Station, UserStatistics } from '../model/CatalogModels'
import { AppTheme, CLASSIC_THEME, GlassTokens } from '../model/ThemeModels'
import { AppRoutes } from '../constants/AppRoutes'
import { CatalogService } from '../service/CatalogService'
import { DatabaseService } from '../service/DatabaseService'

@Component
export struct MapHomePage {
  pathStack: NavPathStack = new NavPathStack()
  @StorageLink('dataRevision') dataRevision: number = 0
  @State keyword: string = ''
  @State selectedStationId: string = ''
  @State selectedLineId: string = ''
  @State visitedStations: string[] = []
  @State visitedLines: string[] = []
  @State favoriteLines: string[] = []
  @State showHighSpeed: boolean = true
  @State showIntercity: boolean = true
  @State statistics: UserStatistics = {
    tripCount: 0, totalDistance: 0, visitedStationCount: 0, visitedLineCount: 0, favoriteCount: 0
  }
  private theme: AppTheme = CLASSIC_THEME

  private get selectedStation(): Station | undefined {
    return CatalogService.getStation(this.selectedStationId)
  }

  private get selectedLine(): RailwayLine | undefined {
    return CatalogService.getLine(this.selectedLineId)
  }

  private get stations(): Station[] {
    return CatalogService.searchStations(this.keyword)
  }

  async aboutToAppear(): Promise<void> {
    await this.refresh()
  }

  async onDidBuild(): Promise<void> {
    await this.refresh()
  }

  private async refresh(): Promise<void> {
    this.visitedStations = await DatabaseService.getCheckedIds('station')
    this.visitedLines = await DatabaseService.getCheckedIds('line')
    this.favoriteLines = await DatabaseService.getFavoriteIds('line')
    this.statistics = await DatabaseService.getStatistics()
  }

  @Builder
  private defaultPanel() {
    Column({ space: 13 }) {
      Row() {
        Column({ space: 3 }) {
          Text('铁路探索')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme.textPrimaryColor)
          Text('地图为线路与主要车站示意')
            .fontSize(12)
            .fontColor(this.theme.textSecondaryColor)
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
        Text('CR RailFan')
          .fontSize(11)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.theme.accentColor)
      }
      Row({ space: 9 }) {
        StatCard({ icon: '↗', label: '乘车', value: `${this.statistics.tripCount} 次`, theme: this.theme })
        StatCard({ icon: '◎', label: '车站', value: `${this.statistics.visitedStationCount} 座`, theme: this.theme })
        StatCard({ icon: '⌁', label: '线路', value: `${this.statistics.visitedLineCount} 条`, theme: this.theme })
      }
      Row({ space: 8 }) {
        this.quickEntry('附近车站', '⌖', AppRoutes.STATIONS)
        this.quickEntry('热门线路', '⌁', AppRoutes.LINES)
        this.quickEntry('收藏路线', '◇', AppRoutes.FAVORITES)
        this.quickEntry('铁路动态', '◉', '')
      }
    }
  }

  @Builder
  private quickEntry(label: string, icon: string, route: string) {
    Column({ space: 6 }) {
      Text(icon).fontSize(20).fontColor(this.theme.accentColor)
      Text(label)
        .fontSize(11)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.theme.textPrimaryColor)
    }
    .layoutWeight(1)
    .padding({ top: 10, bottom: 10 })
    .backgroundColor('#20FFFFFF')
    .borderRadius(14)
    .onClick(() => {
      if (route.length > 0) this.pathStack.pushPath(AppRoutes.path(route))
      else promptAction.showToast({ message: '铁路动态内容可在“发现”页查看' })
    })
  }

  @Builder
  private selectionPanel() {
    if (this.selectedStation) {
      Column({ space: 11 }) {
        Row() {
          Column({ space: 4 }) {
            Text(this.selectedStation?.name ?? '')
              .fontSize(22).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
            Text(`${this.selectedStation?.province} · ${this.selectedStation?.city}`)
              .fontSize(13).fontColor(this.theme.textSecondaryColor)
          }.alignItems(HorizontalAlign.Start)
          Blank()
          Text(this.visitedStations.includes(this.selectedStationId) ? '已打卡' : '未打卡')
            .fontSize(12).fontWeight(FontWeight.Bold)
            .fontColor(this.visitedStations.includes(this.selectedStationId) ? GlassTokens.success : this.theme.accentColor)
        }
        Row({ space: 9 }) {
          Button('查看详情').layoutWeight(1)
            .backgroundColor('#2EFFFFFF')
            .onClick(() => this.pathStack.pushPath(AppRoutes.path(AppRoutes.STATION_DETAIL, this.selectedStationId)))
          Button(this.visitedStations.includes(this.selectedStationId) ? '取消打卡' : '打卡')
            .layoutWeight(1)
            .backgroundColor(this.theme.primaryColor)
            .onClick(async () => {
              await DatabaseService.toggleCheckIn(this.selectedStationId, 'station')
              await this.refresh()
            })
        }
      }
    } else if (this.selectedLine) {
      Column({ space: 11 }) {
        Row() {
          Column({ space: 4 }) {
            Text(this.selectedLine?.name ?? '')
              .fontSize(22).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
            Text(`${this.selectedLine?.type} · ${this.selectedLine?.speed} km/h · ${this.selectedLine?.length} km`)
              .fontSize(13).fontColor(this.theme.textSecondaryColor)
          }.alignItems(HorizontalAlign.Start)
          Blank()
          Text(this.favoriteLines.includes(this.selectedLineId) ? '已收藏' : '线路')
            .fontSize(12).fontWeight(FontWeight.Bold).fontColor(this.theme.accentColor)
        }
        Row({ space: 8 }) {
          Button('详情').layoutWeight(1).backgroundColor('#2EFFFFFF')
            .onClick(() => this.pathStack.pushPath(AppRoutes.path(AppRoutes.LINE_DETAIL, this.selectedLineId)))
          Button(this.visitedLines.includes(this.selectedLineId) ? '取消已乘' : '标记已乘')
            .layoutWeight(1).backgroundColor(this.theme.primaryColor)
            .onClick(async () => {
              await DatabaseService.toggleCheckIn(this.selectedLineId, 'line')
              await this.refresh()
            })
          Button(this.favoriteLines.includes(this.selectedLineId) ? '取消收藏' : '收藏')
            .layoutWeight(1).backgroundColor('#2EFFFFFF')
            .onClick(async () => {
              await DatabaseService.toggleFavorite(this.selectedLineId, 'line')
              await this.refresh()
            })
        }
      }
    } else {
      this.defaultPanel()
    }
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      ChinaRailMap({
        stations: this.stations,
        lines: CatalogService.getLines(),
        visitedStationIds: this.visitedStations,
        visitedLineIds: this.visitedLines,
        favoriteLineIds: this.favoriteLines,
        selectedStationId: this.selectedStationId,
        selectedLineId: this.selectedLineId,
        showHighSpeed: this.showHighSpeed,
        showIntercity: this.showIntercity,
        theme: this.theme,
        onStationClick: (station: Station) => {
          this.selectedStationId = station.id
          this.selectedLineId = ''
        },
        onLineClick: (line: RailwayLine) => {
          this.selectedLineId = line.id
          this.selectedStationId = ''
        }
      })

      Column({ space: 10 }) {
        Row() {
          Column({ space: 1 }) {
            Text('铁影轨迹')
              .fontSize(18).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
            Text('中国铁路探索地图')
              .fontSize(10).fontColor(this.theme.textSecondaryColor)
          }.alignItems(HorizontalAlign.Start)
          Blank()
          Text('示意地图').fontSize(10).fontColor(this.theme.accentColor)
        }
        .width('100%')
        SearchBox({ value: $keyword, placeholder: '搜索车站 / 线路 / 车次', theme: this.theme })
      }
      .padding({ left: 16, right: 16, top: 14 })
      .width('100%')

      Column({ space: 10 }) {
        GlassIconButton({
          icon: '⌖', label: '定位', theme: this.theme,
          onTap: () => promptAction.showToast({ message: '当前版本使用离线示意地图' })
        })
        GlassIconButton({
          icon: 'G', label: '高铁', active: this.showHighSpeed, theme: this.theme,
          onTap: () => this.showHighSpeed = !this.showHighSpeed
        })
        GlassIconButton({
          icon: 'C', label: '城际', active: this.showIntercity, theme: this.theme,
          onTap: () => this.showIntercity = !this.showIntercity
        })
      }
      .position({ x: '82%', y: 154 })

      Column() {
        this.selectionPanel()
      }
      .padding(16)
      .width('92%')
      .backgroundColor(GlassTokens.panelStrong)
      .backgroundBlurStyle(BlurStyle.COMPONENT_ULTRA_THICK)
      .border({ width: 1, color: GlassTokens.stroke })
      .borderRadius(GlassTokens.radiusLarge)
      .shadow({ radius: 30, color: GlassTokens.shadow, offsetY: 12 })
      .position({ x: '4%', y: '61%' })
      .transition(TransitionEffect.translate({ y: 24 }).animation({ duration: 280, curve: Curve.EaseOut }))
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.theme.backgroundColor)
  }
}
