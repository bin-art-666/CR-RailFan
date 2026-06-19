import { describe, it, expect } from '@ohos/hypium';
import { CLASSIC_THEME, themeFontSize, themeRadius } from '../main/ets/model/ThemeModels';
import { TrainNoUtil } from '../main/ets/utils/TrainNoUtil';

export default function localUnitTest() {
  describe('localUnitTest', () => {
    it('parsesTrainNumberPrefixes', 0, () => {
      expect(TrainNoUtil.describe('G1234')).assertEqual('高速动车组列车');
      expect(TrainNoUtil.describe('k45')).assertEqual('快速旅客列车');
      expect(TrainNoUtil.describe('1234')).assertEqual('其他列车');
    });

    it('usesClassicThemeDefaults', 0, () => {
      expect(CLASSIC_THEME.id).assertEqual('railway_classic');
      expect(CLASSIC_THEME.surfaceColor).assertEqual('#FFFFFF');
      expect(themeRadius(CLASSIC_THEME)).assertEqual(16);
      expect(themeFontSize(CLASSIC_THEME, 16)).assertEqual(16);
    });
  });
}
