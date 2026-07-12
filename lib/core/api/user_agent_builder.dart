import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

abstract class UserAgentBuilder {
  static Future<String> build() async {
    final info = await PackageInfo.fromPlatform();
    final plugin = DeviceInfoPlugin();

    String osName;
    String osVersion;
    String model;

    if (Platform.isAndroid) {
      final d = await plugin.androidInfo;
      osName    = 'Android';
      osVersion = d.version.release;
      model     = d.model;
    } else if (Platform.isIOS) {
      final d = await plugin.iosInfo;
      osName    = 'iOS';
      osVersion = d.systemVersion;
      model     = d.utsname.machine;
    } else {
      osName    = Platform.operatingSystem;
      osVersion = Platform.operatingSystemVersion;
      model     = 'Unknown';
    }

    return 'BCSTEP/${info.version} '
        '(Mobile $osName $osVersion; $model) '
        'Mobile Build/${info.buildNumber}';
  }
}