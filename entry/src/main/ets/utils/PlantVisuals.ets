import { Plant } from '../model/Plant';

export class PlantVisuals {
  static artKey(plant: Plant): string {
    return PlantVisuals.artKeyFromText(plant.name, plant.species);
  }

  static artKeyFromText(name: string, species: string): string {
    let value: string = (name + ' ' + species).toLowerCase();
    if (value.includes('仙人掌') || value.includes('仙人球') || value.includes('cactus')) {
      return 'cactus';
    }
    if (value.includes('虎尾兰') || value.includes('虎皮兰') || value.includes('snake plant') || value.includes('sansevieria')) {
      return 'snake';
    }
    if (value.includes('芦荟') || value.includes('aloe')) {
      return 'aloe';
    }
    if (value.includes('蝴蝶兰') || value.includes('phalaenopsis') || value.includes('orchid')) {
      return 'orchid';
    }
    if (value.indexOf('龟背竹') >= 0 || value.indexOf('monstera') >= 0) {
      return 'monstera';
    }
    if (value.indexOf('薄荷') >= 0 || value.indexOf('mint') >= 0) {
      return 'mint';
    }
    if (value.indexOf('桃蛋') >= 0 || value.indexOf('多肉') >= 0 ||
      value.indexOf('景天') >= 0 || value.indexOf('succulent') >= 0) {
      return 'succulent';
    }
    if (value.indexOf('绿萝') >= 0 || value.indexOf('pothos') >= 0) {
      return 'pothos';
    }
    if (value.indexOf('蕨') >= 0 || value.indexOf('fern') >= 0) {
      return 'fern';
    }
    if (value.indexOf('花') >= 0 || value.indexOf('茉莉') >= 0 || value.indexOf('月季') >= 0 ||
      value.indexOf('flower') >= 0 || value.indexOf('daisy') >= 0) {
      return 'flower';
    }
    return 'generic';
  }

  static artLabel(plant: Plant): string {
    return PlantVisuals.artLabelFromText(plant.name, plant.species);
  }

  static artLabelFromText(name: string, species: string): string {
    let key: string = PlantVisuals.artKeyFromText(name, species);
    if (key === 'cactus') {
      return '仙人掌插画';
    }
    if (key === 'snake') {
      return '虎尾兰插画';
    }
    if (key === 'aloe') {
      return '芦荟插画';
    }
    if (key === 'orchid') {
      return '蝴蝶兰插画';
    }
    if (key === 'monstera') {
      return '龟背竹插画';
    }
    if (key === 'mint') {
      return '薄荷插画';
    }
    if (key === 'succulent') {
      return '多肉插画';
    }
    if (key === 'pothos') {
      return '绿萝插画';
    }
    if (key === 'fern') {
      return '蕨类插画';
    }
    if (key === 'flower') {
      return '花卉插画';
    }
    return '幼苗插画';
  }

  static gradient(plant: Plant): string {
    let seed: number = plant.name.length % 3;
    if (seed === 0) {
      return '#DDEBD7';
    }
    if (seed === 1) {
      return '#E8EFD9';
    }
    return '#D9E8DE';
  }
}
