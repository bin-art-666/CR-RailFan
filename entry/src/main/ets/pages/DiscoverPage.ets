import { PageHeader } from '../components/CommonComponents'
import { Article, RailwayLine, Station } from '../model/CatalogModels'
import { AppTheme, CLASSIC_THEME, GlassTokens, themeRadius } from '../model/ThemeModels'
import { AppRoutes } from '../constants/AppRoutes'
import { CatalogService } from '../service/CatalogService'

@Component
export struct DiscoverPage {
  pathStack: NavPathStack = new NavPathStack()
  private theme: AppTheme = CLASSIC_THEME

  build() {
    Scroll() {
      Column({ space: 14 }) {
        PageHeader({ title: '发现铁路', subtitle: '知识、线路与车站故事，都在路上', theme: this.theme })
        ForEach(CatalogService.getArticles(), (article: Article) => {
          Column({ space: 8 }) {
            Text(article.category).fontSize(11).fontColor(this.theme.primaryColor)
            Text(article.title)
              .fontSize(19)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme.textPrimaryColor)
            Text(article.content)
              .fontSize(13)
              .fontColor(this.theme.textSecondaryColor)
              .maxLines(4)
          }
          .alignItems(HorizontalAlign.Start)
          .padding(18)
          .width('100%')
          .backgroundColor(this.theme.surfaceColor)
          .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
          .border({ width: 1, color: GlassTokens.strokeSoft })
          .shadow({ radius: 18, color: GlassTokens.shadow, offsetY: 7 })
          .borderRadius(themeRadius(this.theme))
        }, (article: Article) => article.id)
        Text('推荐线路').fontSize(20).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
        Scroll() {
          Row({ space: 10 }) {
            ForEach(CatalogService.getLines().slice(0, 5), (line: RailwayLine) => {
              Column({ space: 6 }) {
                Text(line.name).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
                Text(`${line.length} km`).fontSize(12).fontColor(this.theme.textSecondaryColor)
              }
              .padding(14)
              .width(180)
              .backgroundColor(this.theme.surfaceColor)
              .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
              .border({ width: 1, color: GlassTokens.strokeSoft })
              .borderRadius(themeRadius(this.theme))
              .onClick(() => this.pathStack.pushPath(AppRoutes.path(AppRoutes.LINE_DETAIL, line.id)))
            }, (line: RailwayLine) => line.id)
          }
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        Text('热门车站').fontSize(20).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
        ForEach(CatalogService.getStations().filter((station: Station) => station.level === 'major').slice(0, 6),
          (station: Station) => {
            Row() {
              Text(station.name).fontColor(this.theme.textPrimaryColor).layoutWeight(1)
              Text(`${station.city} ›`).fontColor(this.theme.textSecondaryColor)
            }
            .padding(15)
            .backgroundColor(this.theme.surfaceColor)
            .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
            .border({ width: 1, color: GlassTokens.strokeSoft })
            .borderRadius(themeRadius(this.theme))
            .onClick(() => this.pathStack.pushPath(AppRoutes.path(AppRoutes.STATION_DETAIL, station.id)))
          }, (station: Station) => station.id)
      }
      .padding({ left: 16, right: 16, top: 18, bottom: 100 })
    }
    .backgroundColor(this.theme.backgroundColor)
    .width('100%')
    .height('100%')
  }
}
