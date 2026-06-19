import { RailwayLine, Station } from '../model/CatalogModels'
import { AppTheme, CLASSIC_THEME, GlassTokens } from '../model/ThemeModels'

const MAP_WIDTH = 360
const MAP_HEIGHT = 560

@Component
export struct ChinaRailMap {
  stations: Station[] = []
  lines: RailwayLine[] = []
  visitedStationIds: string[] = []
  visitedLineIds: string[] = []
  favoriteLineIds: string[] = []
  selectedStationId: string = ''
  selectedLineId: string = ''
  showHighSpeed: boolean = true
  showIntercity: boolean = true
  theme: AppTheme = CLASSIC_THEME
  onStationClick: (station: Station) => void = () => {}
  onLineClick: (line: RailwayLine) => void = () => {}

  private visibleLine(line: RailwayLine): boolean {
    return line.type === '城际铁路' ? this.showIntercity : this.showHighSpeed
  }

  private lineColor(line: RailwayLine): string {
    if (line.id === this.selectedLineId) return '#9DEBFF'
    if (this.visitedLineIds.includes(line.id)) return '#62D9B4'
    if (this.favoriteLineIds.includes(line.id)) return '#FFD37D'
    return line.type === '城际铁路' ? '#8DCEFF' : '#3E94FF'
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Image($r('app.media.china_map'))
        .width(MAP_WIDTH)
        .height(MAP_HEIGHT)
        .objectFit(ImageFit.Fill)
        .opacity(0.70)

      Column()
        .width(MAP_WIDTH)
        .height(MAP_HEIGHT)
        .linearGradient({
          angle: 180,
          colors: [['#080B1C2C', 0.0], ['#150A2437', 0.55], ['#8C06131F', 1.0]]
        })

      ForEach(this.lines.filter(line => this.visibleLine(line)), (line: RailwayLine) => {
        Polyline({ width: MAP_WIDTH, height: MAP_HEIGHT })
          .points(line.points.map(point => [point.x * MAP_WIDTH / 100, point.y * MAP_HEIGHT / 100]))
          .fillOpacity(0)
          .stroke('#3D07131F')
          .strokeWidth(line.id === this.selectedLineId ? 8 : 6)
        Polyline({ width: MAP_WIDTH, height: MAP_HEIGHT })
          .points(line.points.map(point => [point.x * MAP_WIDTH / 100, point.y * MAP_HEIGHT / 100]))
          .fillOpacity(0)
          .stroke(this.lineColor(line))
          .strokeWidth(line.id === this.selectedLineId ? 4 : 2.5)
          .onClick(() => this.onLineClick(line))
      }, (line: RailwayLine) => line.id)

      ForEach(this.stations, (station: Station) => {
        Stack() {
          Circle()
            .width(station.id === this.selectedStationId ? 25 : 18)
            .height(station.id === this.selectedStationId ? 25 : 18)
            .backgroundColor(station.id === this.selectedStationId ? '#389BFF' : '#1E3C5368')
          Circle()
            .width(station.id === this.selectedStationId ? 11 : 8)
            .height(station.id === this.selectedStationId ? 11 : 8)
            .backgroundColor(this.visitedStationIds.includes(station.id) ? '#62D9B4' : '#F4FBFF')
            .stroke(this.theme.primaryColor)
            .strokeWidth(2)
        }
        .width(28)
        .height(28)
        .position({
          x: station.x * MAP_WIDTH / 100 - 14,
          y: station.y * MAP_HEIGHT / 100 - 14
        })
        .onClick(() => this.onStationClick(station))
      }, (station: Station) => station.id)

      Row({ space: 7 }) {
        Circle().width(7).height(7).backgroundColor('#62D9B4')
        Text('已到访').fontSize(10).fontColor('#DCE8F3')
        Circle().width(7).height(7).backgroundColor('#3E94FF')
        Text('高速铁路').fontSize(10).fontColor('#DCE8F3')
        Circle().width(7).height(7).backgroundColor('#8DCEFF')
        Text('城际铁路').fontSize(10).fontColor('#DCE8F3')
      }
      .padding({ left: 10, right: 10, top: 7, bottom: 7 })
      .backgroundColor(GlassTokens.panel)
      .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
      .border({ width: 1, color: GlassTokens.strokeSoft })
      .borderRadius(14)
      .position({ x: 12, y: 500 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.theme.mapBackgroundColor)
    .clip(true)
  }
}
