import AbilityAware from '@ohos/flutter_ohos/src/main/ets/embedding/engine/plugins/ability/AbilityAware';
import {
  AbilityPluginBinding
} from '@ohos/flutter_ohos/src/main/ets/embedding/engine/plugins/ability/AbilityPluginBinding';
import {
  FlutterPlugin,
  FlutterPluginBinding,
  MethodCall,
  MethodCallHandler,
  MethodChannel,
  MethodResult,
} from '@ohos/flutter_ohos';
import picker from '@ohos.file.picker';
import fs from '@ohos.file.fs';
import hilog from '@ohos.hilog';

const TAG = 'FileSelectorOhos';
const CHANNEL_NAME = 'plugins.flutter.io/file_selector';

let moduleContext: Context | null = null;

/** Type group info passed from Dart side */
interface TypeGroupInfo {
  label: string;
  extensions: string[];
  mimeTypes: string[];
}

/** File info returned to Dart side */
interface FileInfoResult {
  path: string;
  name: string;
  mimeType: string;
}

/**
 * HarmonyOS NEXT implementation of file_selector.
 */
export default class FileSelectorOhosPlugin
  implements FlutterPlugin, MethodCallHandler, AbilityAware {
  private channel: MethodChannel | null = null;

  getUniqueClassName(): string {
    return 'FileSelectorOhosPlugin';
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    this.channel = new MethodChannel(binding.getBinaryMessenger(), CHANNEL_NAME);
    this.channel.setMethodCallHandler(this);
    hilog.info(0x0001, TAG, 'Attached to engine');
  }

  onDetachedFromEngine(binding: FlutterPluginBinding): void {
    if (this.channel != null) {
      this.channel.setMethodCallHandler(null);
      this.channel = null;
    }
    moduleContext = null;
    hilog.info(0x0001, TAG, 'Detached from engine');
  }

  onAttachedToAbility(binding: AbilityPluginBinding): void {
    moduleContext = binding.getAbility().context;
    hilog.info(0x0001, TAG, 'Attached to ability');
  }

  onDetachedFromAbility(): void {
    moduleContext = null;
    hilog.info(0x0001, TAG, 'Detached from ability');
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    hilog.info(0x0001, TAG, `onMethodCall: ${call.method}`);
    switch (call.method) {
      case 'openFile':
        this.handleOpenFile(call, result, false);
        break;
      case 'openFiles':
        this.handleOpenFile(call, result, true);
        break;
      case 'getDirectoryPath':
        this.handleGetDirectoryPath(call, result);
        break;
      case 'saveFile':
        this.handleSaveFile(call, result);
        break;
      default:
        result.notImplemented();
        break;
    }
  }

  /**
   * Extract extensions from type groups into a flat string array.
   * Each element is like '.pdf' or 'Images|.png,.jpg'
   */
  private buildSuffixFilters(typeGroups: TypeGroupInfo[]): string[] {
    const filters: string[] = [];
    for (const group of typeGroups) {
      const exts: string[] = group.extensions;
      if (exts.length === 0) continue;

      // Build filter string: "label|.ext1,.ext2" or just ".ext1,.ext2"
      const suffixPart: string = exts
        .map((ext: string) => ext.startsWith('.') ? ext : `.${ext}`)
        .join(',');

      if (group.label.length > 0) {
        filters.push(`${group.label}|${suffixPart}`);
      } else {
        filters.push(suffixPart);
      }
    }
    return filters;
  }

  private async handleOpenFile(call: MethodCall, result: MethodResult, multiple: boolean): Promise<void> {
    try {
      const args: Record<string, Object> = call.args as Record<string, Object>;
      const typeGroups: TypeGroupInfo[] = (args.acceptedTypeGroups as TypeGroupInfo[]) || [];
      const filters: string[] = this.buildSuffixFilters(typeGroups);

      const options: picker.DocumentSelectOptions = new picker.DocumentSelectOptions();
      options.maxSelectNumber = multiple ? 9999 : 1;
      if (filters.length > 0) {
        options.fileSuffixFilters = filters;
      }

      const dp: picker.DocumentViewPicker = new picker.DocumentViewPicker();
      const uris: string[] = await dp.select(options);

      if (!uris || uris.length === 0) {
        result.success(null);
        return;
      }

      if (multiple) {
        const files: FileInfoResult[] = [];
        for (const uri of uris) {
          files.push(this.getFileInfoFromUri(uri));
        }
        result.success(files);
      } else {
        result.success(this.getFileInfoFromUri(uris[0]));
      }
    } catch (e) {
      const err: Error = e as Error;
      hilog.error(0x0001, TAG, `openFile error: ${err.message}`);
      if (this.isUserCancel(err)) {
        result.success(null);
      } else {
        result.error('OPEN_FILE_ERROR', err.message, null);
      }
    }
  }

  private async handleGetDirectoryPath(call: MethodCall, result: MethodResult): Promise<void> {
    try {
      const dp: picker.DocumentViewPicker = new picker.DocumentViewPicker();
      const options: picker.DocumentSelectOptions = new picker.DocumentSelectOptions();
      const uris: string[] = await dp.select(options);

      if (!uris || uris.length === 0) {
        result.success(null);
        return;
      }

      result.success(this.uriToPath(uris[0]));
    } catch (e) {
      const err: Error = e as Error;
      hilog.error(0x0001, TAG, `getDirectoryPath error: ${err.message}`);
      if (this.isUserCancel(err)) {
        result.success(null);
      } else {
        result.error('GET_DIR_ERROR', err.message, null);
      }
    }
  }

  private async handleSaveFile(call: MethodCall, result: MethodResult): Promise<void> {
    try {
      const args: Record<string, Object> = call.args as Record<string, Object>;
      const suggestedName: string = (args.suggestedName as string) || '';

      const dp: picker.DocumentViewPicker = new picker.DocumentViewPicker();
      const options: picker.DocumentSaveOptions = new picker.DocumentSaveOptions();
      if (suggestedName.length > 0) {
        options.newFileNames = [suggestedName];
      }

      const uris: string[] = await dp.save(options);

      if (!uris || uris.length === 0) {
        result.success(null);
        return;
      }

      result.success(this.uriToPath(uris[0]));
    } catch (e) {
      const err: Error = e as Error;
      hilog.error(0x0001, TAG, `saveFile error: ${err.message}`);
      if (this.isUserCancel(err)) {
        result.success(null);
      } else {
        result.error('SAVE_FILE_ERROR', err.message, null);
      }
    }
  }

  private getFileInfoFromUri(uri: string): FileInfoResult {
    const name: string = this.extractFileName(uri);
    const mimeType: string = this.getMimeType(name);
    const cachePath: string = this.copyToCache(uri, name);
    return { path: cachePath, name: name, mimeType: mimeType };
  }

  private copyToCache(uri: string, fileName: string): string {
    try {
      if (moduleContext === null) {
        hilog.warn(0x0001, TAG, 'Context not available');
        return uri;
      }

      const sourceFile: fs.File = fs.openSync(uri, fs.OpenMode.READ_ONLY);
      const stat: fs.Stat = fs.statSync(sourceFile.fd);
      const fileSize: number = stat.size;

      const cacheDir: string = moduleContext.cacheDir;
      const timestamp: number = Date.now();
      const safeName: string = fileName.replace(/[^a-zA-Z0-9._-]/g, '_');
      const cachePath: string = `${cacheDir}/file_selector_${timestamp}_${safeName}`;

      const destFile: fs.File = fs.openSync(cachePath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);

      if (fileSize > 0) {
        const bufferSize: number = 1024 * 1024;
        let offset: number = 0;
        while (offset < fileSize) {
          const readSize: number = Math.min(bufferSize, fileSize - offset);
          const buf: ArrayBuffer = new ArrayBuffer(readSize);
          fs.readSync(sourceFile.fd, buf, { offset: offset, length: readSize });
          fs.writeSync(destFile.fd, buf);
          offset += readSize;
        }
      }

      fs.closeSync(sourceFile);
      fs.closeSync(destFile);

      hilog.info(0x0001, TAG, `Cached: ${cachePath} (${fileSize} bytes)`);
      return cachePath;
    } catch (e) {
      const err: Error = e as Error;
      hilog.error(0x0001, TAG, `copyToCache error: ${err.message}`);
      return uri;
    }
  }

  private extractFileName(uri: string): string {
    const segments: string[] = uri.split('/');
    const last: string = segments[segments.length - 1] || 'unknown_file';
    const queryIndex: number = last.indexOf('?');
    return queryIndex >= 0 ? last.substring(0, queryIndex) : last;
  }

  private uriToPath(uri: string): string {
    if (uri.startsWith('/')) return uri;
    return this.copyToCache(uri, this.extractFileName(uri));
  }

  private isUserCancel(err: Error): boolean {
    const msg: string = err.message.toLowerCase();
    return msg.includes('cancel') || msg.includes('abort') || msg.includes('202');
  }

  private getMimeType(fileName: string): string {
    const ext: string = fileName.split('.').pop()?.toLowerCase() || '';
    switch (ext) {
      case 'pdf': return 'application/pdf';
      case 'json': return 'application/json';
      case 'jpg':
      case 'jpeg': return 'image/jpeg';
      case 'png': return 'image/png';
      case 'gif': return 'image/gif';
      case 'webp': return 'image/webp';
      case 'txt': return 'text/plain';
      case 'csv': return 'text/csv';
      case 'xml': return 'text/xml';
      case 'html': return 'text/html';
      case 'doc': return 'application/msword';
      case 'docx': return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'xls': return 'application/vnd.ms-excel';
      case 'xlsx': return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      default: return 'application/octet-stream';
    }
  }
}
