import { NetworkTip, RawTip, RawTipPayload, TipParseResult, TipPayload } from '../model/NetworkTip';

export class TipParser {
  static parse(jsonText: string): TipParseResult {
    if (jsonText.trim().length === 0) {
      return { success: false, tips: [], message: '贴士数据为空' };
    }
    try {
      let payload: RawTipPayload = JSON.parse(jsonText) as RawTipPayload;
      if (payload.tips === undefined || !Array.isArray(payload.tips)) {
        return { success: false, tips: [], message: '贴士格式不正确' };
      }
      let tips: NetworkTip[] = [];
      payload.tips.forEach((raw: RawTip, index: number) => {
        let title: string = raw.title === undefined ? '' : raw.title.trim();
        let content: string = raw.content === undefined ? '' : raw.content.trim();
        if (title.length > 0 && content.length > 0) {
          tips.push({
            id: raw.id === undefined ? index + 1 : raw.id,
            title: title,
            content: content,
            tag: raw.tag === undefined || raw.tag.length === 0 ? '养护' : raw.tag
          });
        }
      });
      if (tips.length === 0) {
        return { success: false, tips: [], message: '没有可展示的贴士' };
      }
      return { success: true, tips: tips, message: '已更新 ' + tips.length.toString() + ' 条贴士' };
    } catch (error) {
      return { success: false, tips: [], message: '贴士解析失败' };
    }
  }

  static stringify(tips: NetworkTip[]): string {
    let payload: TipPayload = { tips: tips };
    return JSON.stringify(payload);
  }
}
