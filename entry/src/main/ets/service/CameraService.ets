import { common } from '@kit.AbilityKit';
import { camera, cameraPicker } from '@kit.CameraKit';
import { fileIo as fs } from '@kit.CoreFileKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';

export class CameraService {
  static async takePhoto(context: common.UIAbilityContext): Promise<string> {
    let profile: cameraPicker.PickerProfile = {
      cameraPosition: camera.CameraPosition.CAMERA_POSITION_BACK
    };
    let result: cameraPicker.PickerResult = await cameraPicker.pick(
      context,
      [cameraPicker.PickerMediaType.PHOTO],
      profile
    );
    if (result.resultCode !== 0 || result.resultUri.length === 0) {
      return '';
    }
    return CameraService.copyToSandbox(context, result.resultUri);
  }

  static async pickFromAlbum(context: common.UIAbilityContext): Promise<string> {
    let picker: photoAccessHelper.PhotoViewPicker = new photoAccessHelper.PhotoViewPicker();
    let options: photoAccessHelper.PhotoSelectOptions = new photoAccessHelper.PhotoSelectOptions();
    options.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
    options.maxSelectNumber = 1;
    let result: photoAccessHelper.PhotoSelectResult = await picker.select(options);
    if (result.photoUris.length === 0) {
      return '';
    }
    return CameraService.copyToSandbox(context, result.photoUris[0]);
  }

  private static copyToSandbox(context: common.UIAbilityContext, sourceUri: string): string {
    let folder: string = context.filesDir + '/covers';
    try {
      fs.mkdirSync(folder);
    } catch (error) {
    }
    let destination: string = folder + '/cover_' + Date.now().toString() + '.jpg';
    let source: fs.File = fs.openSync(sourceUri, fs.OpenMode.READ_ONLY);
    try {
      fs.copyFileSync(source.fd, destination);
    } finally {
      fs.closeSync(source);
    }
    return 'file://' + destination;
  }
}
