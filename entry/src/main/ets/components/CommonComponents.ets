import { AppTheme, CLASSIC_THEME, GlassTokens, themeFontSize } from '../model/ThemeModels'

@Component
export struct PageHeader {
  title: string = ''
  subtitle: string = ''
  theme: AppTheme = CLASSIC_THEME

  build() {
    Column({ space: 6 }) {
      Text(this.title)
        .fontSize(themeFontSize(this.theme, 30))
        .fontWeight(FontWeight.Bold)
        .fontColor(this.theme.textPrimaryColor)
        .letterSpacing(0.2)
      if (this.subtitle.length > 0) {
        Text(this.subtitle)
          .fontSize(themeFontSize(this.theme, 14))
          .fontWeight(FontWeight.Medium)
          .fontColor(this.theme.textSecondaryColor)
          .lineHeight(21)
      }
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
  }
}

@Component
export struct SearchBox {
  @Link value: string
  placeholder: string = '搜索'
  theme: AppTheme = CLASSIC_THEME

  build() {
    Row({ space: 10 }) {
      Text('⌕')
        .fontSize(25)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.theme.accentColor)
      TextInput({ text: this.value, placeholder: this.placeholder })
        .layoutWeight(1)
        .height(50)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.theme.textPrimaryColor)
        .placeholderColor('#AFC0D0')
        .backgroundColor(Color.Transparent)
        .padding(0)
        .onChange((value: string) => this.value = value)
      if (this.value.length > 0) {
        Button('×', { type: ButtonType.Circle })
          .width(30)
          .height(30)
          .fontSize(18)
          .fontColor(this.theme.textSecondaryColor)
          .backgroundColor('#24FFFFFF')
          .onClick(() => this.value = '')
      }
    }
    .height(58)
    .padding({ left: 16, right: 12 })
    .backgroundColor(GlassTokens.panelStrong)
    .backgroundBlurStyle(BlurStyle.COMPONENT_ULTRA_THICK)
    .border({ width: 1, color: GlassTokens.stroke })
    .borderRadius(GlassTokens.radiusMedium)
    .shadow({ radius: 24, color: GlassTokens.shadow, offsetY: 10 })
  }
}

@Component
export struct StatCard {
  label: string = ''
  value: string = ''
  icon: string = '•'
  theme: AppTheme = CLASSIC_THEME

  build() {
    Column({ space: 7 }) {
      Row() {
        Text(this.icon).fontSize(15).fontColor(this.theme.accentColor)
        Blank()
        Text(this.label)
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.theme.textSecondaryColor)
      }
      .width('100%')
      Text(this.value)
        .fontSize(themeFontSize(this.theme, 22))
        .fontWeight(FontWeight.Bold)
        .fontColor(this.theme.textPrimaryColor)
        .width('100%')
    }
    .padding(15)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor(GlassTokens.panel)
    .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
    .border({ width: 1, color: GlassTokens.strokeSoft })
    .borderRadius(GlassTokens.radiusMedium)
    .shadow({ radius: 18, color: GlassTokens.shadow, offsetY: 7 })
    .layoutWeight(1)
  }
}

@Component
export struct SectionTitle {
  title: string = ''
  action: string = ''
  theme: AppTheme = CLASSIC_THEME
  onAction: () => void = () => {}

  build() {
    Row() {
      Text(this.title)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.theme.textPrimaryColor)
      Blank()
      if (this.action.length > 0) {
        Text(this.action)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.theme.accentColor)
          .onClick(this.onAction)
      }
    }
    .width('100%')
  }
}

@Component
export struct GlassIconButton {
  icon: string = ''
  label: string = ''
  active: boolean = false
  theme: AppTheme = CLASSIC_THEME
  onTap: () => void = () => {}

  build() {
    Column({ space: 4 }) {
      Text(this.icon).fontSize(20)
      if (this.label.length > 0) {
        Text(this.label)
          .fontSize(10)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.active ? this.theme.textPrimaryColor : this.theme.textSecondaryColor)
      }
    }
    .justifyContent(FlexAlign.Center)
    .width(this.label.length > 0 ? 54 : 46)
    .height(this.label.length > 0 ? 54 : 46)
    .backgroundColor(this.active ? '#663B9CFF' : GlassTokens.panelStrong)
    .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
    .border({ width: 1, color: this.active ? this.theme.accentColor : GlassTokens.stroke })
    .borderRadius(18)
    .shadow({ radius: 18, color: GlassTokens.shadow, offsetY: 7 })
    .onClick(this.onTap)
  }
}

@Component
export struct EmptyView {
  title: string = '暂无内容'
  description: string = '记录一次新的铁路旅程吧'
  theme: AppTheme = CLASSIC_THEME

  build() {
    Column({ space: 10 }) {
      Text('◇').fontSize(38).fontColor(this.theme.accentColor)
      Text(this.title)
        .fontSize(themeFontSize(this.theme, 19))
        .fontWeight(FontWeight.Bold)
        .fontColor(this.theme.textPrimaryColor)
      Text(this.description)
        .fontSize(themeFontSize(this.theme, 14))
        .fontColor(this.theme.textSecondaryColor)
        .lineHeight(21)
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .padding(32)
    .backgroundColor(GlassTokens.panel)
    .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
    .border({ width: 1, color: GlassTokens.strokeSoft })
    .borderRadius(GlassTokens.radiusLarge)
  }
}

@Component
export struct PrimaryButton {
  label: string = ''
  theme: AppTheme = CLASSIC_THEME
  onTap: () => void = () => {}

  build() {
    Button(this.label)
      .height(48)
      .fontSize(15)
      .fontWeight(FontWeight.Bold)
      .fontColor(Color.White)
      .linearGradient({
        angle: 100,
        colors: [[this.theme.primaryColor, 0.0], [this.theme.secondaryColor, 1.0]]
      })
      .border({ width: 1, color: '#66FFFFFF' })
      .borderRadius(18)
      .shadow({ radius: 18, color: '#663B9CFF', offsetY: 8 })
      .onClick(this.onTap)
  }
}
