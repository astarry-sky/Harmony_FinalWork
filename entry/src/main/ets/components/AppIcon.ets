export class IconRegistry {
  static source(name: string): Resource {
    if (name === 'home-active') {
      return $r('app.media.icon_home_active');
    }
    if (name === 'home-inactive') {
      return $r('app.media.icon_home_inactive');
    }
    if (name === 'stats-active') {
      return $r('app.media.icon_stats_active');
    }
    if (name === 'stats-inactive') {
      return $r('app.media.icon_stats_inactive');
    }
    if (name === 'knowledge-active') {
      return $r('app.media.icon_knowledge_active');
    }
    if (name === 'knowledge-inactive') {
      return $r('app.media.icon_knowledge_inactive');
    }
    if (name === 'settings-active') {
      return $r('app.media.icon_settings_active');
    }
    if (name === 'settings-inactive') {
      return $r('app.media.icon_settings_inactive');
    }
    if (name === 'water') {
      return $r('app.media.icon_water');
    }
    if (name === 'water-light') {
      return $r('app.media.icon_water_light');
    }
    if (name === 'fertilize') {
      return $r('app.media.icon_fertilize');
    }
    if (name === 'prune') {
      return $r('app.media.icon_prune');
    }
    if (name === 'repot') {
      return $r('app.media.icon_repot');
    }
    if (name === 'notebook') {
      return $r('app.media.icon_notebook');
    }
    if (name === 'edit') {
      return $r('app.media.icon_edit');
    }
    if (name === 'delete') {
      return $r('app.media.icon_delete');
    }
    if (name === 'camera') {
      return $r('app.media.icon_camera');
    }
    if (name === 'gallery') {
      return $r('app.media.icon_gallery');
    }
    if (name === 'bell') {
      return $r('app.media.icon_bell');
    }
    if (name === 'vibration') {
      return $r('app.media.icon_vibration');
    }
    if (name === 'database') {
      return $r('app.media.icon_database');
    }
    if (name === 'preferences') {
      return $r('app.media.icon_preferences');
    }
    if (name === 'device') {
      return $r('app.media.icon_device');
    }
    if (name === 'tip') {
      return $r('app.media.icon_tip');
    }
    if (name === 'warning') {
      return $r('app.media.icon_warning');
    }
    if (name === 'check') {
      return $r('app.media.icon_check');
    }
    if (name === 'check-light') {
      return $r('app.media.icon_check_light');
    }
    if (name === 'leaf-light') {
      return $r('app.media.icon_leaf_light');
    }
    if (name === 'back') {
      return $r('app.media.icon_back');
    }
    if (name === 'chevron') {
      return $r('app.media.icon_chevron');
    }
    if (name === 'empty-pot') {
      return $r('app.media.icon_empty_pot');
    }
    if (name === 'add') {
      return $r('app.media.icon_add');
    }
    if (name === 'refresh') {
      return $r('app.media.icon_refresh');
    }
    return $r('app.media.icon_leaf');
  }
}

@Component
export struct AppIcon {
  @Prop name: string = 'leaf';
  @Prop iconSize: number = 18;
  @Prop active: boolean = false;

  build() {
    Image(IconRegistry.source(this.name))
      .width(this.iconSize)
      .height(this.iconSize)
      .objectFit(ImageFit.Contain)
      .draggable(false)
  }
}
