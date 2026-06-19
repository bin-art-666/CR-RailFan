import { common } from '@kit.AbilityKit'

export class AppContext {
  private static context?: common.Context

  static initialize(context: common.Context): void {
    AppContext.context = context
  }

  static get(): common.Context {
    if (!AppContext.context) {
      throw new Error('AppContext has not been initialized')
    }
    return AppContext.context
  }
}
