import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_version.g.dart';

/// Settings › App version: `{version} ({build})`, e.g. "1.0.0 (1)".
@Riverpod(keepAlive: true)
Future<String> appVersion(Ref ref) async {
  final info = await PackageInfo.fromPlatform();
  final build = info.buildNumber.trim();
  return build.isEmpty ? info.version : '${info.version} ($build)';
}
