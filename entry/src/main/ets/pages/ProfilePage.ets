import { common } from '@kit.AbilityKit'
import { LoginWithHuaweiIDButton, loginComponentManager } from '@kit.AccountKit'
import { promptAction } from '@kit.ArkUI'
import { PageHeader, StatCard } from '../components/CommonComponents'
import { AppRoutes } from '../constants/AppRoutes'
import { HuaweiUser, UserStatistics } from '../model/CatalogModels'
import { AppTheme, CLASSIC_THEME, GlassTokens, themeRadius } from '../model/ThemeModels'
import { AccountService } from '../service/AccountService'
import { DatabaseService } from '../service/DatabaseService'
import { PreferenceService } from '../service/PreferenceService'

@Component
export struct ProfilePage {
  pathStack: NavPathStack = new NavPathStack()
  @StorageLink('huaweiUserJson') huaweiUserJson: string = ''
  @StorageLink('dataRevision') dataRevision: number = 0
  @State statistics: UserStatistics = {
    tripCount: 0, totalDistance: 0, visitedStationCount: 0, visitedLineCount: 0, favoriteCount: 0
  }
  private loginParams: loginComponentManager.LoginWithHuaweiIDButtonParams = {
    style: loginComponentManager.Style.BUTTON_RED,
    borderRadius: 16,
    supportDarkMode: true,
    loginType: loginComponentManager.LoginType.ID,
    textAndIconStyle: true
  }
  private loginController: loginComponentManager.LoginWithHuaweiIDButtonController =
    new loginComponentManager.LoginWithHuaweiIDButtonController()

  private theme: AppTheme = CLASSIC_THEME

  private get user(): HuaweiUser | undefined {
    if (this.huaweiUserJson.length === 0) {
      return undefined
    }
    try {
      return JSON.parse(this.huaweiUserJson) as HuaweiUser
    } catch (_) {
      return undefined
    }
  }

  async aboutToAppear(): Promise<void> {
    this.statistics = await DatabaseService.getStatistics()
    this.loginController.onClickLoginWithHuaweiIDButton(async (error, _) => {
      if (error) {
        promptAction.showToast({ message: '登录未完成，可继续使用游客模式' })
        return
      }
      try {
        const context = this.getUIContext().getHostContext() as common.Context
        await AccountService.login(context)
        promptAction.showToast({ message: '华为账号登录成功' })
      } catch (authError) {
        promptAction.showToast({ message: `资料授权失败：${String(authError)}` })
      }
    })
  }

  @Builder
  private menuRow(icon: string, label: string, route: string) {
    Row({ space: 12 }) {
      Text(icon).fontSize(22)
      Text(label).fontSize(16).fontColor(this.theme.textPrimaryColor).layoutWeight(1)
      Text('›').fontSize(24).fontColor(this.theme.textSecondaryColor)
    }
    .padding(16)
    .backgroundColor(this.theme.surfaceColor)
    .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
    .border({ width: 1, color: GlassTokens.strokeSoft })
    .shadow({ radius: 16, color: GlassTokens.shadow, offsetY: 6 })
    .borderRadius(themeRadius(this.theme))
    .onClick(() => this.pathStack.pushPath(AppRoutes.path(route)))
  }

  build() {
    Scroll() {
      Column({ space: 14 }) {
        PageHeader({ title: '我的', subtitle: '属于你的铁路档案与个性外观', theme: this.theme })
        Row({ space: 14 }) {
          if (this.user?.avatarUri) {
            Image(this.user?.avatarUri)
              .width(66).height(66).borderRadius(33)
          } else {
            Text(this.user ? '🚄' : '👤')
              .fontSize(38)
              .width(66).height(66)
              .textAlign(TextAlign.Center)
              .backgroundColor(this.theme.backgroundColor)
              .borderRadius(33)
          }
          Column({ space: 5 }) {
            Text(this.user?.nickName ?? '铁路旅客')
              .fontSize(21)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme.textPrimaryColor)
            Text(this.user ? '已连接华为账号 · 数据仍保存在本机' : '游客模式 · 所有本地功能均可使用')
              .fontSize(12)
              .fontColor(this.theme.textSecondaryColor)
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .padding(18)
        .backgroundColor(this.theme.surfaceColor)
        .backgroundBlurStyle(BlurStyle.COMPONENT_ULTRA_THICK)
        .border({ width: 1, color: GlassTokens.stroke })
        .shadow({ radius: 24, color: GlassTokens.shadow, offsetY: 9 })
        .borderRadius(themeRadius(this.theme))
        if (!this.user) {
          LoginWithHuaweiIDButton({
            params: this.loginParams,
            controller: this.loginController
          })
          .width('100%')
          .height(48)
          Text('登录仅用于显示华为账号身份，不上传铁路记录，也不启用云同步。')
            .fontSize(11)
            .fontColor(this.theme.textSecondaryColor)
        } else {
          Button('退出华为账号')
            .width('100%')
            .onClick(async () => {
              await PreferenceService.clearHuaweiUser()
              promptAction.showToast({ message: '已退出，铁路记录与主题均已保留' })
            })
        }
        Row({ space: 10 }) {
          StatCard({ label: '乘车次数', value: `${this.statistics.tripCount}`, theme: this.theme })
          StatCard({ label: '累计里程', value: `${Math.round(this.statistics.totalDistance)} km`, theme: this.theme })
        }
        Row({ space: 10 }) {
          StatCard({ label: '打卡车站', value: `${this.statistics.visitedStationCount}`, theme: this.theme })
          StatCard({ label: '收藏资料', value: `${this.statistics.favoriteCount}`, theme: this.theme })
        }
        this.menuRow('⭐', '我的收藏', AppRoutes.FAVORITES)
        this.menuRow('⚙️', '设置', AppRoutes.SETTINGS)
        this.menuRow('ℹ️', '关于铁影轨迹', AppRoutes.ABOUT)
      }
      .padding({ left: 16, right: 16, top: 18, bottom: 100 })
    }
    .backgroundColor(this.theme.backgroundColor)
    .width('100%')
    .height('100%')
  }
}
