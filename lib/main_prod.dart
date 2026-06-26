import 'package:gb_lottery/main.dart';
import 'package:gb_lottery/src/app/flavor_config.dart';
import 'package:logger/logger.dart';

void main() {
  startApp(FlavorConfig(
    flavor: Flavor.prod,
    appName: "GB Lottery",
    baseUrl: "https://api.example.com",
    useMockApi: false,
    logLevel: Level.error,
    showBanner: false,
  ));
}
