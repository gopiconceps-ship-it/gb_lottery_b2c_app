// ignore_for_file: constant_identifier_names, non_constant_identifier_names

class AppConstants {
  const AppConstants();

  final String APP_NAME = "GB Lottery";
  final String APP_TITLE = "GB Lottery";

  final String CONFIG_IS_ONLINE = "isOnline";
  final String CONFIG_HOME_PAGE = "home_page";
  final String FONT_POPPINS = "Poppins";

  /// Toggle this to false when the real-time API is ready.
  // final bool USE_MOCK_API = true; // Managed via App Flavors

  final Map<String, String> LANGUAGES = const {'English': 'en', 'Tamil': 'ta'};

  final Map<String, String> APP_PERMISSIONS = const {'Camera': 'camera'};

  final List<String> MEMORY_CACHE_LIST = const ["userrole"];
}
