import { AppRoutes, IdRouteParam } from '../constants/AppRoutes'
import { AppTheme, CLASSIC_THEME, GlassTokens } from '../model/ThemeModels'
import { AtlasPage } from './AtlasPage'
import { CatalogDetailPage, CatalogListPage } from './CatalogPages'
import { DiscoverPage } from './DiscoverPage'
import { MapHomePage } from './MapHomePage'
import { ProfilePage } from './ProfilePage'
import { RecordPage } from './RecordPage'
import { AboutPage, FavoritePage, SettingsPage } from './SettingsPages'
import { AddTripPage, TripDetailPage, TripListPage } from './TripPages'

@Entry
@Component
struct Index {
  @State selectedTab: number = 0
  @State showSplash: boolean = true
  private pathStack: NavPathStack = new NavPathStack()
  private theme: AppTheme = CLASSIC_THEME

  aboutToAppear(): void {
    setTimeout(() => this.showSplash = false, 850)
  }

  @Builder
  private tabLabel(icon: string, label: string, index: number) {
    Column({ space: 3 }) {
      Text(icon)
        .fontSize(19)
        .fontColor(this.selectedTab === index ? this.theme.accentColor : this.theme.textSecondaryColor)
      Text(label)
        .fontSize(10)
        .fontWeight(this.selectedTab === index ? FontWeight.Bold : FontWeight.Medium)
        .fontColor(this.selectedTab === index ? this.theme.textPrimaryColor : this.theme.textSecondaryColor)
    }
    .padding({ left: 11, right: 11, top: 7, bottom: 7 })
    .backgroundColor(this.selectedTab === index ? '#263D9CFF' : Color.Transparent)
    .borderRadius(16)
  }

  @Builder
  private homeTabs() {
    Tabs({ barPosition: BarPosition.End, index: this.selectedTab }) {
      TabContent() { MapHomePage({ pathStack: this.pathStack }) }
        .tabBar(this.tabLabel('⌖', '地图', 0))
      TabContent() { AtlasPage({ pathStack: this.pathStack }) }
        .tabBar(this.tabLabel('▦', '图鉴', 1))
      TabContent() { RecordPage({ pathStack: this.pathStack }) }
        .tabBar(this.tabLabel('↗', '记录', 2))
      TabContent() { DiscoverPage({ pathStack: this.pathStack }) }
        .tabBar(this.tabLabel('◉', '发现', 3))
      TabContent() { ProfilePage({ pathStack: this.pathStack }) }
        .tabBar(this.tabLabel('◇', '我的', 4))
    }
    .barHeight(72)
    .barBackgroundColor(GlassTokens.panelStrong)
    .barBackgroundBlurStyle(BlurStyle.COMPONENT_ULTRA_THICK)
    .onChange((index: number) => this.selectedTab = index)
    .animationDuration(260)
  }

  @Builder
  private destinationBuilder(name: string, param: IdRouteParam) {
    if (name === AppRoutes.STATIONS) {
      CatalogListPage({ pathStack: this.pathStack, type: 'station' })
    } else if (name === AppRoutes.STATION_DETAIL) {
      CatalogDetailPage({ pathStack: this.pathStack, type: 'station', param: param })
    } else if (name === AppRoutes.LINES) {
      CatalogListPage({ pathStack: this.pathStack, type: 'line' })
    } else if (name === AppRoutes.LINE_DETAIL) {
      CatalogDetailPage({ pathStack: this.pathStack, type: 'line', param: param })
    } else if (name === AppRoutes.TRAINS) {
      CatalogListPage({ pathStack: this.pathStack, type: 'train' })
    } else if (name === AppRoutes.TRAIN_DETAIL) {
      CatalogDetailPage({ pathStack: this.pathStack, type: 'train', param: param })
    } else if (name === AppRoutes.TERMS) {
      CatalogListPage({ pathStack: this.pathStack, type: 'term' })
    } else if (name === AppRoutes.TRIPS) {
      TripListPage({ pathStack: this.pathStack })
    } else if (name === AppRoutes.ADD_TRIP) {
      AddTripPage({ pathStack: this.pathStack })
    } else if (name === AppRoutes.TRIP_DETAIL) {
      TripDetailPage({ pathStack: this.pathStack, param: param })
    } else if (name === AppRoutes.FAVORITES) {
      FavoritePage({ pathStack: this.pathStack })
    } else if (name === AppRoutes.SETTINGS) {
      SettingsPage()
    } else if (name === AppRoutes.ABOUT) {
      AboutPage()
    }
  }

  build() {
    Stack() {
      Navigation(this.pathStack) {
        this.homeTabs()
      }
      .mode(NavigationMode.Stack)
      .hideTitleBar(true)
      .navDestination(this.destinationBuilder)

      if (this.showSplash) {
        Column({ space: 12 }) {
          Stack() {
            Circle().width(96).height(96).backgroundColor('#243E9CFF')
            Text('CR').fontSize(28).fontWeight(FontWeight.Bold).fontColor(Color.White)
          }
          Text('铁影轨迹')
            .fontSize(36).fontWeight(FontWeight.Bold).fontColor(Color.White)
          Text('CR RailFan')
            .fontSize(14).fontWeight(FontWeight.Medium).fontColor('#A9E8FF')
          Text('沿铁路线，收藏每一次抵达')
            .fontSize(13).fontColor('#C4D4E2')
        }
        .justifyContent(FlexAlign.Center)
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 145,
          colors: [['#07131F', 0.0], ['#0A2941', 0.58], ['#174B66', 1.0]]
        })
        .transition(TransitionEffect.OPACITY.animation({ duration: 280 }))
      }
    }
    .width('100%')
    .height('100%')
  }
}
