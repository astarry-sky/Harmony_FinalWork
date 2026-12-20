export interface NetworkTip {
  id: number;
  title: string;
  content: string;
  tag: string;
}

export interface TipPayload {
  tips: NetworkTip[];
}

export interface RawTip {
  id?: number;
  title?: string;
  content?: string;
  tag?: string;
}

export interface RawTipPayload {
  tips?: RawTip[];
}

export interface TipParseResult {
  success: boolean;
  tips: NetworkTip[];
  message: string;
}

export interface TipLoadResult {
  success: boolean;
  source: string;
  message: string;
  tips: NetworkTip[];
}
