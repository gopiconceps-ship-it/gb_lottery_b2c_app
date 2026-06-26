import 'package:gb_lottery/main.dart';
import 'package:gb_lottery/src/app/flavor_config.dart';
import 'package:logger/logger.dart';

void main() {
  startApp(
    FlavorConfig(
      flavor: Flavor.dev,
      appName: "GB Lottery B2C",
      baseUrl: "http://187.127.131.80:3001/api",
      secondaryBaseUrl: "http://187.127.131.80:3000/api",
      useMockApi: false,
      logLevel: Level.debug,
      showBanner: false,
    ),
  );
}
