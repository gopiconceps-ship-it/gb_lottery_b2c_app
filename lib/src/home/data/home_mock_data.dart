/// Mock data for the home page sections.
/// Uses asset paths under [assets/images/home] where assets exist.
library;

class HomeMockData {
  HomeMockData._();

  static const String _base = 'assets/images/home';
  static const String _gcBase = 'assets/images/home/game_center';

  // --- Welcome (Gamerz Bank) - 1st image design ---
  static const String welcomeLine1 = 'Welcome to';
  static const String welcomeLine2 = 'Gamerz Bank';
  static const String welcomeSubtitle = 'One wallet. Endless wins.';
  static const String welcomeDisclaimer = '100% Secure and Trusted Platform...';
  static const String gbLogoPath = '$_base/logo.webp';

  // --- Game categories (horizontal row: Card, Sports, Lottery, Casino, Horse) ---
  static const List<GameCategoryItem> gameCategories = [
    GameCategoryItem(label: 'Card', imagePath: '$_base/home_card.webp'),
    GameCategoryItem(label: 'Sports', imagePath: '$_base/home_sport.webp'),
    GameCategoryItem(label: 'Lottery', imagePath: '$_base/home_lottery.webp'),
    GameCategoryItem(label: 'Casino', imagePath: '$_base/home_casino.webp'),
    GameCategoryItem(label: 'Horse', imagePath: '$_base/home_horse.webp'),
  ];

  // --- IPL section: image slider (3 images) ---
  static const String iplBannerImage = '$_base/home_ipl_logo.webp';
  static const List<String> iplSliderImages = [
    '$_base/home_banner_1.webp',
    '$_base/home_banner_2.webp',
    '$_base/home_banner_3.webp',
  ];

  // --- Enter the World of GB ---
  static const String enterWorldTitle = 'Enter the World of GB';
  static const String enterWorldMainBanner = '$_base/home_rummy_banner.webp';
  static const String enterWorldMainBannerLabel = 'RUMMY';
  static const String enterWorldCricket = '$_base/home_cricket.webp';
  static const String enterWorldLottery = '$_base/home_misc_1.webp';
  static const String enterWorldHorseRacing = '$_base/home_horse_racing.webp';

  // --- Fantasy Sports ---
  static const String fantasyTitle = 'Fantasy Sports';
  static const String fantasyTagline =
      'Build your team. Play smart. Win real rewards.';
  static const String fantasyBannerLeft = '$_base/home_placeholder_1.webp';
  static const String fantasyBannerRight = '$_base/home_ipl_logo.webp';
  static const String fantasyBannerThird = '$_base/home_icc.webp';
  static const String fantasyTabOngoing = 'Ongoing';
  static const String fantasyTabUpcoming = 'Upcoming';
  static const String matchTeamALogo = '$_base/home_team_mi.webp';
  static const String matchTeamBLogo = '$_base/home_team_csk.webp';
  static const String matchTeamAName = 'MI';
  static const String matchTeamBName = 'CSK';
  static const String matchDate = 'Monday, 15 Dec';
  static const String matchCountdownLabel = 'Match Starting In :';
  static const String matchCountdown = '08h : 38m';
  static const String matchCardTopSvg = '$_base/home_game_list_top.webp';
  static const String matchCardBottomSvg = '$_base/home_game_list_bottom.webp';

  // --- Game Center (2x2): order = top-left, top-right, bottom-left, bottom-right ---
  static const String gameCenterTitle = 'Game Center';
  static const String gameCenterTagline =
      'Manage everything you need, right here.';
  static final List<GameCenterItem> gameCenterItems = [
    GameCenterItem(
      label: 'Leaderboard',
      imagePath: '$_gcBase/noun-leaderboard.png',
    ),
    GameCenterItem(label: 'Wallet', imagePath: '$_gcBase/noun-purse.png'),
    GameCenterItem(
      label: 'Game History',
      imagePath: '$_gcBase/noun-history.png',
    ),
    GameCenterItem(label: 'Levels', imagePath: '$_gcBase/noun-level-up.png'),
  ];

  // --- Promotional Space ---
  static const String promoTitle = 'Promotional Space';

  // --- Pure Luck - Instant Results ---
  static const String pureLuckTitle = 'Pure Luck - Instant results.';
  static const String pureLuckTagline = 'No strategy. Just spin and see';
  static const List<PureLuckGame> pureLuckGames = [
    PureLuckGame(
      title: 'MORE SLOTS',
      imagePath: '$_base/home_lobby_slots.webp',
      playLabel: 'Play Now',
      categoryBanner: 'MORE SLOTS',
      isPopular: true,
    ),
    PureLuckGame(
      title: 'E - GAMING',
      imagePath: '$_base/home_lobby_ezg.webp',
      playLabel: 'Play',
      categoryBanner: 'MORE SLOTS',
      isPopular: false,
    ),
    PureLuckGame(
      title: 'MARBLES LOBBY',
      imagePath: '$_base/home_lobby_asg.webp',
      playLabel: 'Play Now',
      categoryBanner: 'MARBLES',
      isPopular: false,
    ),
    PureLuckGame(
      title: 'PLAY NOW',
      imagePath: '$_base/home_lobby_marbles.webp',
      playLabel: 'Play',
      isPopular: false,
    ),
    PureLuckGame(
      title: 'WINFINITY',
      imagePath: '$_base/home_lobby_win_live.webp',
      playLabel: 'Play Now',
      categoryBanner: 'MORE SLOTS',
      isPopular: false,
    ),
    PureLuckGame(
      title: 'ASIA GAMING',
      imagePath: '$_base/home_game_03.webp',
      playLabel: 'Play',
      categoryBanner: 'MORE SLOTS',
      isPopular: false,
    ),
    PureLuckGame(
      title: 'EZUGI',
      imagePath: '$_base/home_lobby_vivo.webp',
      playLabel: 'Play Now',
      categoryBanner: 'MORE SLOTS',
      isPopular: false,
    ),
    PureLuckGame(
      title: 'VIVO GAMING',
      imagePath: '$_base/home_lobby_asg.webp',
      playLabel: 'Play',
      categoryBanner: 'MORE SLOTS',
      isPopular: true,
    ),
  ];
}

class GameCategoryItem {
  final String label;
  final String imagePath;
  const GameCategoryItem({required this.label, required this.imagePath});
}

class GameCenterItem {
  final String label;
  final String imagePath; // Changed from int icon
  const GameCenterItem({required this.label, required this.imagePath});
}

class PureLuckGame {
  final String title;
  final String imagePath;
  final String playLabel;
  final String? categoryBanner;
  final bool isPopular;
  const PureLuckGame({
    required this.title,
    required this.imagePath,
    required this.playLabel,
    this.categoryBanner,
    this.isPopular = false,
  });
}
