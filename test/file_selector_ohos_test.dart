import 'package:flutter_test/flutter_test.dart';
import 'package:file_selector_ohos/file_selector_ohos.dart';
import 'package:file_selector_ohos/file_selector_ohos_platform_interface.dart';
import 'package:file_selector_ohos/file_selector_ohos_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockFileSelectorOhosPlatform
    with MockPlatformInterfaceMixin
    implements FileSelectorOhosPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final FileSelectorOhosPlatform initialPlatform = FileSelectorOhosPlatform.instance;

  test('$MethodChannelFileSelectorOhos is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelFileSelectorOhos>());
  });

  test('getPlatformVersion', () async {
    FileSelectorOhos fileSelectorOhosPlugin = FileSelectorOhos();
    MockFileSelectorOhosPlatform fakePlatform = MockFileSelectorOhosPlatform();
    FileSelectorOhosPlatform.instance = fakePlatform;

    expect(await fileSelectorOhosPlugin.getPlatformVersion(), '42');
  });
}
