import { EmptyView, PageHeader, StatCard } from '../components/CommonComponents'
import { AppRoutes } from '../constants/AppRoutes'
import { TripRecord, UserStatistics } from '../model/CatalogModels'
import { AppTheme, CLASSIC_THEME, GlassTokens, themeRadius } from '../model/ThemeModels'
import { CatalogService } from '../service/CatalogService'
import { DatabaseService } from '../service/DatabaseService'

@Component
export struct RecordPage {
  pathStack: NavPathStack = new NavPathStack()
  @StorageLink('dataRevision') dataRevision: number = 0
  @State trips: TripRecord[] = []
  @State statistics: UserStatistics = {
    tripCount: 0, totalDistance: 0, visitedStationCount: 0, visitedLineCount: 0, favoriteCount: 0
  }

  private theme: AppTheme = CLASSIC_THEME

  async aboutToAppear(): Promise<void> {
    await this.refresh()
  }

  async onDidBuild(): Promise<void> {
    await this.refresh()
  }

  private async refresh(): Promise<void> {
    this.trips = await DatabaseService.getTrips()
    this.statistics = await DatabaseService.getStatistics()
  }

  build() {
    Scroll() {
      Column({ space: 14 }) {
        PageHeader({ title: '我的记录', subtitle: '把每一次乘车变成可回看的铁路轨迹', theme: this.theme })
        Row({ space: 10 }) {
          StatCard({ label: '乘车次数', value: `${this.statistics.tripCount}`, theme: this.theme })
          StatCard({ label: '累计里程', value: `${Math.round(this.statistics.totalDistance)} km`, theme: this.theme })
        }
        Row({ space: 10 }) {
          StatCard({ label: '打卡车站', value: `${this.statistics.visitedStationCount}`, theme: this.theme })
          StatCard({ label: '已乘线路', value: `${this.statistics.visitedLineCount}`, theme: this.theme })
        }
        Button('＋ 新增乘车记录')
          .height(48)
          .width('100%')
          .fontColor(Color.White)
          .linearGradient({
            angle: 100,
            colors: [[this.theme.primaryColor, 0.0], [this.theme.secondaryColor, 1.0]]
          })
          .shadow({ radius: 20, color: '#553B9CFF', offsetY: 8 })
          .borderRadius(themeRadius(this.theme))
          .onClick(() => this.pathStack.pushPath(AppRoutes.path(AppRoutes.ADD_TRIP)))
        Row() {
          Text('最近旅程')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme.textPrimaryColor)
          Blank()
          Text('查看全部 ›')
            .fontColor(this.theme.primaryColor)
            .onClick(() => this.pathStack.pushPath(AppRoutes.path(AppRoutes.TRIPS)))
        }
        .width('100%')
        if (this.trips.length === 0) {
          EmptyView({ theme: this.theme })
        } else {
          ForEach(this.trips.slice(0, 5), (trip: TripRecord) => {
            Row({ space: 12 }) {
              Column({ space: 5 }) {
                Text(`${trip.trainNo} · ${trip.date}`)
                  .fontSize(17)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.theme.textPrimaryColor)
                Text(`${CatalogService.getStation(trip.fromStationId)?.name ?? trip.fromStationId} → ${CatalogService.getStation(trip.toStationId)?.name ?? trip.toStationId}`)
                  .fontSize(13)
                  .fontColor(this.theme.textSecondaryColor)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Text(`${Math.round(trip.distance)} km`).fontColor(this.theme.primaryColor)
            }
            .padding(16)
            .backgroundColor(this.theme.surfaceColor)
            .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
            .border({ width: 1, color: GlassTokens.strokeSoft })
            .shadow({ radius: 16, color: GlassTokens.shadow, offsetY: 6 })
            .borderRadius(themeRadius(this.theme))
            .onClick(() => this.pathStack.pushPath(AppRoutes.path(AppRoutes.TRIP_DETAIL, trip.id)))
          }, (trip: TripRecord) => trip.id)
        }
      }
      .padding({ left: 16, right: 16, top: 18, bottom: 100 })
    }
    .backgroundColor(this.theme.backgroundColor)
    .width('100%')
    .height('100%')
  }
}
