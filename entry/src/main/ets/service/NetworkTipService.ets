import { connection, http } from '@kit.NetworkKit';
import { AppConstants } from '../constants/AppConstants';
import { LOCAL_TIPS } from '../constants/LocalTips';
import { NetworkTip, TipLoadResult, TipParseResult } from '../model/NetworkTip';
import { SettingsRepository } from '../repository/SettingsRepository';
import { TipParser } from '../utils/TipParser';

export class NetworkTipService {
  static hasNetwork(): boolean {
    try {
      return connection.hasDefaultNetSync();
    } catch (error) {
      return false;
    }
  }

  static async loadTips(context: Context): Promise<TipLoadResult> {
    if (!NetworkTipService.hasNetwork()) {
      return {
        success: false,
        source: 'offline',
        message: '当前无网络，已展示本地养护知识',
        tips: LOCAL_TIPS
      };
    }

    let request: http.HttpRequest = http.createHttp();
    try {
      let response: http.HttpResponse = await request.request(AppConstants.TIPS_URL, {
        method: http.RequestMethod.GET,
        connectTimeout: 10000,
        readTimeout: 10000,
        expectDataType: http.HttpDataType.STRING,
        header: { 'Accept': 'application/json' }
      });
      if (response.responseCode !== 200) {
        return {
          success: false,
          source: 'offline',
          message: '请求失败（HTTP ' + response.responseCode.toString() + '），已展示本地知识',
          tips: LOCAL_TIPS
        };
      }
      let body: string = response.result as string;
      let parsed: TipParseResult = TipParser.parse(body);
      if (!parsed.success) {
        return {
          success: false,
          source: 'offline',
          message: parsed.message + '，已展示本地知识',
          tips: LOCAL_TIPS
        };
      }
      let settings: SettingsRepository = new SettingsRepository(context);
      await settings.cacheTip(parsed.tips[0]);
      return {
        success: true,
        source: 'network',
        message: '网络贴士已更新',
        tips: parsed.tips
      };
    } catch (error) {
      return {
        success: false,
        source: 'offline',
        message: '网络请求失败，已展示本地养护知识',
        tips: LOCAL_TIPS
      };
    } finally {
      request.destroy();
    }
  }

  static getLocalTips(): NetworkTip[] {
    return LOCAL_TIPS;
  }
}
