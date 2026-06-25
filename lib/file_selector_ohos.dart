import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter/services.dart';

/// HarmonyOS NEXT implementation of [FileSelectorPlatform].
///
/// Uses MethodChannel to communicate with the native ArkTS layer
/// which invokes HarmonyOS DocumentViewPicker / PhotoAccessHelper.
class FileSelectorOhos extends FileSelectorPlatform {
  /// Registers this class as the file_selector implementation on ohos.
  static void registerWith() {
    FileSelectorPlatform.instance = FileSelectorOhos();
  }

  static const MethodChannel _channel =
      MethodChannel('plugins.flutter.io/file_selector');

  @override
  Future<XFile?> openFile({
    List<XTypeGroup>? acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  }) async {
    final result = await _channel.invokeMethod<Map>('openFile', {
      'acceptedTypeGroups': _serializeTypeGroups(acceptedTypeGroups),
      'initialDirectory': initialDirectory,
      'confirmButtonText': confirmButtonText,
    });
    if (result == null) return null;
    return _xFileFromMap(Map<String, dynamic>.from(result));
  }

  @override
  Future<List<XFile>> openFiles({
    List<XTypeGroup>? acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  }) async {
    final result = await _channel.invokeMethod<List>('openFiles', {
      'acceptedTypeGroups': _serializeTypeGroups(acceptedTypeGroups),
      'initialDirectory': initialDirectory,
      'confirmButtonText': confirmButtonText,
    });
    if (result == null || result.isEmpty) return [];
    return result
        .map((e) => _xFileFromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<String?> getDirectoryPath({
    String? initialDirectory,
    String? confirmButtonText,
  }) async {
    return _channel.invokeMethod<String>('getDirectoryPath', {
      'initialDirectory': initialDirectory,
      'confirmButtonText': confirmButtonText,
    });
  }

  @override
  Future<String?> saveFile({
    String? initialDirectory,
    String? suggestedName,
    String? confirmButtonText,
    List<XTypeGroup>? acceptedTypeGroups,
  }) async {
    return _channel.invokeMethod<String>('saveFile', {
      'initialDirectory': initialDirectory,
      'suggestedName': suggestedName,
      'confirmButtonText': confirmButtonText,
      'acceptedTypeGroups': _serializeTypeGroups(acceptedTypeGroups),
    });
  }

  /// Serialize [XTypeGroup]s for the platform channel.
  static List<Map<String, dynamic>> _serializeTypeGroups(
      List<XTypeGroup>? groups) {
    if (groups == null) return [];
    return groups.map((g) {
      return {
        'label': g.label ?? '',
        'extensions': g.extensions ?? [],
        'mimeTypes': g.mimeTypes ?? [],
        'uniformTypeIdentifiers': g.uniformTypeIdentifiers ?? [],
      };
    }).toList();
  }

  /// Convert a platform channel map to an [XFile].
  static XFile _xFileFromMap(Map<String, dynamic> map) {
    final path = map['path'] as String;
    final name = map['name'] as String? ?? '';
    final mimeType = map['mimeType'] as String?;
    final bytes = map['bytes'] as Uint8List?;
    if (bytes != null) {
      return XFile.fromData(bytes, name: name, mimeType: mimeType, path: path);
    }
    return XFile(path, name: name, mimeType: mimeType);
  }
}
