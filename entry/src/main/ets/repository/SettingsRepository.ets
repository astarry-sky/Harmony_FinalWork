import { preferences } from '@kit.ArkData';
import { AppConstants, PreferenceKeys } from '../constants/AppConstants';
import { NetworkTip } from '../model/NetworkTip';

export class SettingsRepository {
  private context: Context;
  private prefPromise: Promise<preferences.Preferences> | null = null;

  constructor(context: Context) {
    this.context = context;
  }

  private getPref(): Promise<preferences.Preferences> {
    if (this.prefPromise === null) {
      this.prefPromise = preferences.getPreferences(this.context, AppConstants.PREF_NAME);
    }
    return this.prefPromise;
  }

  async getVibrationEnabled(): Promise<boolean> {
    let pref: preferences.Preferences = await this.getPref();
    let value: preferences.ValueType = await pref.get(PreferenceKeys.VIBRATION, true);
    return value as boolean;
  }

  async setVibrationEnabled(enabled: boolean): Promise<void> {
    let pref: preferences.Preferences = await this.getPref();
    await pref.put(PreferenceKeys.VIBRATION, enabled);
    await pref.flush();
  }

  async hasSeeded(): Promise<boolean> {
    let pref: preferences.Preferences = await this.getPref();
    let value: preferences.ValueType = await pref.get(PreferenceKeys.SEEDED, false);
    return value as boolean;
  }

  async markSeeded(): Promise<void> {
    let pref: preferences.Preferences = await this.getPref();
    await pref.put(PreferenceKeys.SEEDED, true);
    await pref.flush();
  }

  async cacheTip(tip: NetworkTip): Promise<void> {
    let pref: preferences.Preferences = await this.getPref();
    await pref.put(PreferenceKeys.LAST_TIP_TITLE, tip.title);
    await pref.put(PreferenceKeys.LAST_TIP_CONTENT, tip.content);
    await pref.put(PreferenceKeys.LAST_TIP_TAG, tip.tag);
    await pref.put(PreferenceKeys.LAST_TIP_TIME, new Date().toISOString());
    await pref.flush();
  }

  async getLastTipTitle(): Promise<string> {
    let pref: preferences.Preferences = await this.getPref();
    let value: preferences.ValueType = await pref.get(PreferenceKeys.LAST_TIP_TITLE, '');
    return value as string;
  }

  async getLastTipContent(): Promise<string> {
    let pref: preferences.Preferences = await this.getPref();
    let value: preferences.ValueType = await pref.get(PreferenceKeys.LAST_TIP_CONTENT, '');
    return value as string;
  }

  async getLastTipTag(): Promise<string> {
    let pref: preferences.Preferences = await this.getPref();
    let value: preferences.ValueType = await pref.get(PreferenceKeys.LAST_TIP_TAG, '');
    return value as string;
  }

  async setNotificationEnabled(enabled: boolean): Promise<void> {
    let pref: preferences.Preferences = await this.getPref();
    await pref.put(PreferenceKeys.NOTIFICATION_ENABLED, enabled);
    await pref.flush();
  }
}
