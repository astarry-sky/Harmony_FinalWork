export class AppConstants {
  static readonly APP_NAME: string = '植记';
  static readonly APP_SLOGAN: string = '把每一次生长，都认真记下';
  static readonly BUNDLE_NAME: string = 'com.plantlog.garden';
  static readonly DB_NAME: string = 'plantlog.db';
  static readonly PREF_NAME: string = 'plantlog_settings';
  static readonly TIPS_URL: string =
    'https://raw.githubusercontent.com/astarry-sky/Harmony_FinalWork/main/data/tips.json';

  static readonly COLOR_PRIMARY: string = '#2F6B4F';
  static readonly COLOR_PRIMARY_DARK: string = '#1F4D39';
  static readonly COLOR_ACCENT: string = '#8DBF73';
  static readonly COLOR_BG: string = '#F4F7F2';
  static readonly COLOR_CARD: string = '#FFFFFF';
  static readonly COLOR_TEXT: string = '#203128';
  static readonly COLOR_TEXT_SECONDARY: string = '#728076';
  static readonly COLOR_LINE: string = '#E3EAE1';
  static readonly COLOR_WARNING: string = '#D9822B';
  static readonly COLOR_LIGHT_GREEN: string = '#EAF2E8';
  static readonly COLOR_SOFT_YELLOW: string = '#FFF4DD';
  static readonly COLOR_SOFT_BLUE: string = '#E8F0F8';
}

export class RouteConstants {
  static readonly HOME: string = 'pages/Index';
  static readonly PLANT_DETAIL: string = 'pages/PlantDetail';
  static readonly PLANT_EDIT: string = 'pages/PlantEdit';
  static readonly CARE_RECORDS: string = 'pages/CareRecords';
  static readonly STATISTICS: string = 'pages/Statistics';
  static readonly KNOWLEDGE: string = 'pages/Knowledge';
  static readonly SETTINGS: string = 'pages/Settings';
}

export class CareTypeConstants {
  static readonly WATER: string = 'water';
  static readonly FERTILIZE: string = 'fertilize';
  static readonly PRUNE: string = 'prune';
  static readonly REPOT: string = 'repot';
}

export class PreferenceKeys {
  static readonly VIBRATION: string = 'vibration_enabled';
  static readonly SEEDED: string = 'seeded';
  static readonly LAST_TIP_TITLE: string = 'last_tip_title';
  static readonly LAST_TIP_CONTENT: string = 'last_tip_content';
  static readonly LAST_TIP_TAG: string = 'last_tip_tag';
  static readonly LAST_TIP_TIME: string = 'last_tip_time';
  static readonly NOTIFICATION_ENABLED: string = 'notification_enabled';
}
