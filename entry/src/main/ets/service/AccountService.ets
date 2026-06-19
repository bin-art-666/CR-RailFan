import { authentication } from '@kit.AccountKit'
import { common } from '@kit.AbilityKit'
import { util } from '@kit.ArkTS'
import { HuaweiUser } from '../model/CatalogModels'
import { PreferenceService } from './PreferenceService'

export class AccountService {
  static async login(context: common.Context): Promise<HuaweiUser> {
    const provider = new authentication.HuaweiIDProvider()
    const request = provider.createAuthorizationWithHuaweiIDRequest()
    const state = util.generateRandomUUID()
    request.scopes = ['openid', 'profile']
    request.permissions = []
    request.forceAuthorization = true
    request.state = state
    request.nonce = util.generateRandomUUID()
    const controller = new authentication.AuthenticationController(context)
    const response =
      await controller.executeRequest(request) as authentication.AuthorizationWithHuaweiIDResponse
    if (response.state !== state || !response.data?.openID) {
      throw new Error('华为账号授权校验失败')
    }
    const user: HuaweiUser = {
      openId: response.data.openID,
      nickName: response.data.nickName ?? '华为账号用户',
      avatarUri: response.data.avatarUri ?? ''
    }
    await PreferenceService.saveHuaweiUser(user)
    return user
  }

  static async logout(): Promise<void> {
    await PreferenceService.clearHuaweiUser()
  }
}
