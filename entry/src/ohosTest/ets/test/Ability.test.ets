import { bundleManager } from '@kit.AbilityKit';
import { describe, expect, it } from '@ohos/hypium';

export default function abilityTest() {
  describe('PlantLog', () => {
    it('registersEntryAbility', 0, () => {
      let flags = bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_HAP_MODULE |
        bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_ABILITY;
      let bundle = bundleManager.getBundleInfoForSelfSync(flags);
      expect(bundle.name).assertEqual('com.plantlog.garden');
      expect(bundle.hapModulesInfo.some(module => module.mainElementName === 'EntryAbility')).assertTrue();
    });
  });
}
