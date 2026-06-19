import { promptAction } from '@kit.ArkUI'
import { EmptyView } from '../components/CommonComponents'
import { AppRoutes } from '../constants/AppRoutes'
import { AppTheme, CLASSIC_THEME, GlassTokens } from '../model/ThemeModels'
import { CatalogService } from '../service/CatalogService'
import { DatabaseService } from '../service/DatabaseService'

@Component
export struct FavoritePage {
  pathStack: NavPathStack = new NavPathStack()
  @StorageLink('dataRevision') dataRevision: number = 0
  @State stationIds: string[] = []
  @State lineIds: string[] = []
  @State trainIds: string[] = []
  private theme: AppTheme = CLASSIC_THEME

  async aboutToAppear(): Promise<void> {
    this.stationIds = await DatabaseService.getFavoriteIds('station')
    this.lineIds = await DatabaseService.getFavoriteIds('line')
    this.trainIds = await DatabaseService.getFavoriteIds('train')
  }

  build() {
    NavDestination() {
      Scroll() {
        Column({ space: 12 }) {
          if (this.stationIds.length + this.lineIds.length + this.trainIds.length === 0) {
            EmptyView({ title: '还没有收藏', description: '在地图或图鉴中收藏喜欢的资料', theme: this.theme })
          }
          if (this.stationIds.length > 0) {
            Text('车站').fontSize(20).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
            ForEach(this.stationIds, (id: string) => {
              Button(CatalogService.getStation(id)?.name ?? id).width('100%')
                .onClick(() => this.pathStack.pushPath(AppRoutes.path(AppRoutes.STATION_DETAIL, id)))
            })
          }
          if (this.lineIds.length > 0) {
            Text('线路').fontSize(20).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
            ForEach(this.lineIds, (id: string) => {
              Button(CatalogService.getLine(id)?.name ?? id).width('100%')
                .onClick(() => this.pathStack.pushPath(AppRoutes.path(AppRoutes.LINE_DETAIL, id)))
            })
          }
          if (this.trainIds.length > 0) {
            Text('车型').fontSize(20).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
            ForEach(this.trainIds, (id: string) => {
              Button(CatalogService.getTrainModel(id)?.name ?? id).width('100%')
                .onClick(() => this.pathStack.pushPath(AppRoutes.path(AppRoutes.TRAIN_DETAIL, id)))
            })
          }
        }
        .padding(16)
      }
      .backgroundColor(this.theme.backgroundColor)
    }
    .title('我的收藏')
  }
}

@Component
export struct SettingsPage {
  private theme: AppTheme = CLASSIC_THEME

  build() {
    NavDestination() {
      Column({ space: 12 }) {
        Text('外观').fontSize(20).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
        Text('应用固定使用“铁路经典”默认主题。')
          .fontColor(this.theme.textSecondaryColor)
        Text('数据与隐私').fontSize(20).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
        Text('所有铁路记录、收藏和打卡均保存在当前设备。华为账号登录不会自动上传这些数据。')
          .fontColor(this.theme.textSecondaryColor)
        Text('资料校验').fontSize(20).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimaryColor)
        Button('重新加载离线资料').onClick(async () => {
          const result = await CatalogService.load(true)
          promptAction.showToast({
            message: result.errors.length === 0 ? '资料重新加载完成' : `发现 ${result.errors.length} 个错误`
          })
        })
      }
      .alignItems(HorizontalAlign.Start)
      .padding(20)
      .margin(16)
      .backgroundColor(GlassTokens.panel)
      .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
      .border({ width: 1, color: GlassTokens.strokeSoft })
      .borderRadius(24)
    }
    .title('设置')
    .backgroundColor(this.theme.backgroundColor)
  }
}

@Component
export struct AboutPage {
  private theme: AppTheme = CLASSIC_THEME

  build() {
    NavDestination() {
      Scroll() {
        Column({ space: 14 }) {
          Text('铁影轨迹').fontSize(30).fontWeight(FontWeight.Bold).fontColor(this.theme.primaryColor)
          Text('CR RailFan').fontSize(18).fontColor(this.theme.secondaryColor)
          Text('铁影轨迹是一款铁路文化、铁路知识与个人记录类 HarmonyOS 应用。')
          Text('本应用不提供火车票购买、抢票、代购、余票查询等服务。')
          Text('本应用非中国铁路官方应用，与铁路 12306 无隶属关系。')
          Text('华为账号登录仅用于显示经用户授权的账号标识、昵称和头像；铁路记录、收藏与打卡保存在本机。')
          Text('用户进行铁路摄影和打卡时，应遵守法律法规及铁路安全管理要求。')
          Text('内置资料为离线学习与演示数据，不构成实时出行依据。')
        }
        .alignItems(HorizontalAlign.Start)
        .padding(20)
        .margin(16)
        .backgroundColor(GlassTokens.panel)
        .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
        .border({ width: 1, color: GlassTokens.strokeSoft })
        .borderRadius(24)
      }
      .backgroundColor(this.theme.backgroundColor)
    }
    .title('关于')
  }
}
