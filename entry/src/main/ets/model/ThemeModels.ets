export type ThemeMode = 'light' | 'dark'
export type CornerStyle = 'compact' | 'standard' | 'rounded'
export type FontScale = 'small' | 'standard' | 'large'

export interface AppTheme {
  id: string
  name: string
  mode: ThemeMode
  primaryColor: string
  secondaryColor: string
  accentColor: string
  backgroundColor: string
  surfaceColor: string
  mapBackgroundColor: string
  textPrimaryColor: string
  textSecondaryColor: string
  cornerStyle: CornerStyle
  fontScale: FontScale
  builtIn: boolean
}

export const CLASSIC_THEME: AppTheme = {
  id: 'railway_classic',
  name: '铁路经典',
  mode: 'dark',
  primaryColor: '#2F8CFF',
  secondaryColor: '#56D6E9',
  accentColor: '#7CE7FF',
  backgroundColor: '#071522',
  surfaceColor: '#C91A2D3D',
  mapBackgroundColor: '#0B2436',
  textPrimaryColor: '#F7FBFF',
  textSecondaryColor: '#B8C7D6',
  cornerStyle: 'rounded',
  fontScale: 'standard',
  builtIn: true
}

export interface GlassTokenSet {
  panel: string
  panelStrong: string
  panelSoft: string
  stroke: string
  strokeSoft: string
  shadow: string
  scrim: string
  success: string
  warning: string
  danger: string
  radiusLarge: number
  radiusMedium: number
  radiusSmall: number
  pagePadding: number
}

export const GlassTokens: GlassTokenSet = {
  panel: '#C91A2D3D',
  panelStrong: '#E6223950',
  panelSoft: '#99253D52',
  stroke: '#66FFFFFF',
  strokeSoft: '#2EFFFFFF',
  shadow: '#66000812',
  scrim: '#8A06111C',
  success: '#59D6A5',
  warning: '#FFC66D',
  danger: '#FF6B78',
  radiusLarge: 28,
  radiusMedium: 20,
  radiusSmall: 14,
  pagePadding: 16
}

export function themeRadius(theme: AppTheme): number {
  if (theme.cornerStyle === 'compact') return 10
  if (theme.cornerStyle === 'rounded') return 24
  return 16
}

export function themeFontSize(theme: AppTheme, base: number): number {
  if (theme.fontScale === 'small') return base * 0.92
  if (theme.fontScale === 'large') return base * 1.12
  return base
}
