class ApiConstants {
  const ApiConstants();

  // final String API_BASE_URL = "https://api.example.com"; // Managed via App Flavors

  final String REQUEST_NAME = "requestname";
  final String DATA = "data";

  // Endpoints
  final String getPromos = "/promos";
  final String proceedToPay = "/wallet/add-fund";
  final String walletLimits = "/wallet/limits";
  final String getCategories = "/games/category";
  final String getGames = "/games";
  final String getTransactions = "/wallet/transactions";
  final String getRounds = "/rounds";
  final String getLotteries = "/lotteries";
  final String getKycStatus = "/kyc/status";
  final String login = "/auth/request-otp";
  final String getAccountDetails = "/user";
  final String verifyOtp = "/auth/verify-otp";
  final String getPrivacyPolicy = "/pages/privacy-policy";
  final String register = "/auth/user";
  final String getGamingsInfo = "/pages/responsible-gaming";
  final String submitSuggestion = "/suggestions/submit";
  final String getChatHistory = "/support/history";
  final String sendMessage = "/support/send";
  final String getTermsAndConditions = "/pages/terms";
  final String getWalletDetails = "/wallet/balance";
  final String getSuccessMessage = "/success/message";
  final String withdraw = "/wallet/withdraw";
  final String submitKyc = "/kyc/submit";
  final String leaderboard = "/user/leaderboard";

  // --- Cart & Checkout ---
  final String getCartItems = "/cart";
  final String addToCart = "/cart";
  final String updateCart = "/cart";

  //Homepage Data
  final String USER_HOME_LIST = "";
  final String USER_HOME_READ = "";

  //**************API Map********************
  final Map<String, String> API_MAP = const {
    "users": "user",
    "customers ": "customers",
  };
}
