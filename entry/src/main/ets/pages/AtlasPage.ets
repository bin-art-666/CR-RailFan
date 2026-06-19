import { PageHeader, SearchBox } from '../components/CommonComponents'
import { AppRoutes } from '../constants/AppRoutes'
import { Article } from '../model/CatalogModels'
import { AppTheme, CLASSIC_THEME, GlassTokens, themeRadius } from '../model/ThemeModels'
import { CatalogService } from '../service/CatalogService'

@Component
export struct AtlasPage {
  pathStack: NavPathStack = new NavPathStack()
  @State keyword: string = ''
  private theme: AppTheme = CLASSIC_THEME

  @Builder
  private entryCard(icon: string, title: string, subtitle: string, route: string) {
    Row({ space: 14 }) {
      Text(icon).fontSize(30)
      Column({ space: 5 }) {
        Text(title)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.theme.textPrimaryColor)
        Text(subtitle)
          .fontSize(12)
          .fontColor(this.theme.textSecondaryColor)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text('›').fontSize(26).fontColor(this.theme.primaryColor)
    }
    .padding(18)
    .backgroundColor(this.theme.surfaceColor)
    .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
    .border({ width: 1, color: GlassTokens.strokeSoft })
    .shadow({ radius: 18, color: GlassTokens.shadow, offsetY: 7 })
    .borderRadius(themeRadius(this.theme))
    .onClick(() => this.pathStack.pushPath(AppRoutes.path(route)))
  }

  build() {
    Scroll() {
      Column({ space: 14 }) {
        PageHeader({ title: '铁路图鉴', subtitle: '从一座站、一条线开始认识中国铁路', theme: this.theme })
        SearchBox({ value: $keyword, placeholder: '搜索资料', theme: this.theme })
        GridRow({ columns: { sm: 1, md: 2, lg: 2 }, gutter: 12 }) {
          GridCol({ span: 1 }) {
            this.entryCard('🏢', '车站图鉴', '收录主要铁路客运站', AppRoutes.STATIONS)
          }
          GridCol({ span: 1 }) {
            this.entryCard('🛤️', '线路图鉴', '高速、城际与干线资料', AppRoutes.LINES)
          }
          GridCol({ span: 1 }) {
            this.entryCard('🚄', '车型图鉴', '动车组、机车车型资料', AppRoutes.TRAINS)
          }
          GridCol({ span: 1 }) {
            this.entryCard('📖', '铁路术语', '常见铁路概念解释', AppRoutes.TERMS)
          }
        }
        Text('推荐阅读')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.theme.textPrimaryColor)
          .width('100%')
        ForEach(CatalogService.getArticles().filter((article: Article) =>
          this.keyword.length === 0 || `${article.title}${article.summary}`.includes(this.keyword)),
        (article: Article) => {
          Column({ space: 7 }) {
            Text(article.title)
              .fontSize(17)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.theme.textPrimaryColor)
            Text(article.summary).fontSize(13).fontColor(this.theme.textSecondaryColor)
            Text(article.category).fontSize(11).fontColor(this.theme.primaryColor)
          }
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .width('100%')
          .backgroundColor(this.theme.surfaceColor)
          .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
          .border({ width: 1, color: GlassTokens.strokeSoft })
          .shadow({ radius: 16, color: GlassTokens.shadow, offsetY: 6 })
          .borderRadius(themeRadius(this.theme))
        }, (article: Article) => article.id)
      }
      .padding({ left: 16, right: 16, top: 18, bottom: 100 })
    }
    .backgroundColor(this.theme.backgroundColor)
    .width('100%')
    .height('100%')
  }
}
