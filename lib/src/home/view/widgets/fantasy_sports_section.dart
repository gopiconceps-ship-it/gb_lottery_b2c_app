import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gb_lottery/src/home/data/home_mock_data.dart';
import 'package:gb_lottery/src/home/view/widgets/banner_image_widget.dart';

class FantasySportsSection extends StatefulWidget {
  const FantasySportsSection({super.key});
  @override
  State<FantasySportsSection> createState() => _FantasySportsSectionState();
}

class _FantasySportsSectionState extends State<FantasySportsSection> {
  int _tabIndex = 1;
  final ScrollController _ctrl = ScrollController();
  Timer? _timer;

  List<String> get _loopingBanners => List.filled(3, [
    HomeMockData.fantasyBannerLeft,
    HomeMockData.fantasyBannerRight,
    HomeMockData.fantasyBannerThird,
  ]).expand((x) => x).toList();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initScroll());
  }

  void _initScroll() {
    _timer = Timer.periodic(const Duration(seconds: 3), (t) {
      if (!_ctrl.hasClients) return;

      final w = MediaQuery.of(context).size.width;
      final scale = w / 440;
      double s(double v) => v * scale;

      if (_ctrl.offset >= _ctrl.position.maxScrollExtent - s(10)) {
        _ctrl.jumpTo(0);
      } else {
        _ctrl.animateTo(
          _ctrl.offset + s(162),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final scale = w / 375;
    double s(double v) => v * scale;

    return Column(
      children: [
        SizedBox(
          height: s(90),
          child: SingleChildScrollView(
            controller: _ctrl,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: _loopingBanners.map((e) => _item(e, s)).toList(),
            ),
          ),
        ),
        SizedBox(height: s(29)),
        _buildTabContainer(s),
      ],
    );
  }

  Widget _item(String path, double Function(double) s) => Padding(
    padding: EdgeInsets.only(right: s(12)),
    child: SizedBox(
      width: s(150),
      child: BannerImageWidget(path: path, height: s(70)),
    ),
  );

  Widget _buildTabContainer(double Function(double) s) => SizedBox(
    height: s(400),
    child: Stack(
      children: [
        Positioned.fill(
          child: Container(
            margin: EdgeInsets.all(s(12)),
            decoration: BoxDecoration(
              color: const Color(0xFF24232A),
              borderRadius: BorderRadius.circular(s(8)),
            ),
            child: Column(
              children: [
                Stack(
                  children: [
                    Container(
                      height: s(40),
                      decoration: BoxDecoration(
                        color: const Color(0xFF313038),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(s(8)),
                          topRight: Radius.circular(s(8)),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Center(
                        child: SizedBox(
                          width: s(1),
                          height: s(20),
                          child: const DecoratedBox(
                            decoration: BoxDecoration(color: Color(0x1AFFFFFF)),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: s(40),
                      child: Row(
                        children: [
                          _tab("Ongoing", 0, s),
                          _tab("Upcoming", 1, s),
                        ],
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Center(
                    child: _tabIndex == 0
                        ? const _MatchCard()
                        : MatchComingSoonCard(s: s),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: Image.asset(
              "assets/images/home/all_images/ipl_score_frame.webp",
              fit: BoxFit.fill,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _tab(String label, int i, double Function(double) s) => Expanded(
    child: InkWell(
      onTap: () => setState(() => _tabIndex = i),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: _tabIndex == i ? const Color(0xFFDFC45C) : Colors.white,
            fontSize: s(12),
            fontWeight: _tabIndex == i ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    ),
  );
}

class MatchComingSoonCard extends StatelessWidget {
  final double Function(double) s;
  const MatchComingSoonCard({super.key, required this.s});

  @override
  Widget build(BuildContext context) {
    const goldGradient = LinearGradient(
      begin: Alignment.centerRight,
      end: Alignment.centerLeft,
      colors: [Color(0xFFDFC45C), Color(0xFFA89A5F)],
    );

    return Padding(
      padding: EdgeInsets.all(s(14)),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(s(8)),
          image: const DecorationImage(
            image: AssetImage('assets/images/home/fantasy/ipl_banner.webp'),
            fit: BoxFit.cover,
          ),
        ),
        child: Stack(
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(0.50, 0.22),
                  end: Alignment(0.50, 1.00),
                  colors: [Colors.transparent, Colors.black54, Colors.black],
                ),
              ),
              child: SizedBox.expand(),
            ),

            Padding(
              padding: EdgeInsets.all(s(10)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: CircleAvatar(
                      radius: s(19.5),
                      backgroundImage: const AssetImage(
                        'assets/images/home/fantasy/ipl_logo.webp',
                      ),
                      backgroundColor: Colors.transparent,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Apr 01, 7.30 PM',
                    style: TextStyle(
                      color: const Color(0xFF9F9F9F),
                      fontSize: s(6),
                    ),
                  ),
                  Text(
                    'Mumbai Indians x Chennai Super Kings',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: s(10),
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Premier League',
                    style: TextStyle(
                      color: const Color(0xFF9F9F9F),
                      fontSize: s(6),
                    ),
                  ),
                  SizedBox(height: s(6)),
                  Row(
                    children: [
                      _buildOddsButton('3.4', goldGradient, s),
                      SizedBox(width: s(7)),
                      _buildOddsButton('1.4', goldGradient, s),
                    ],
                  ),
                  SizedBox(height: s(15)),
                ],
              ),
            ),

            Container(
              color: const Color(0xFF050002).withOpacity(0.60),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/home/fantasy/si_lock-fill.webp',
                      width: s(47),
                      height: s(47),
                      color: const Color(0xFFDFC55C),
                    ),
                    SizedBox(height: s(4)),
                    Text(
                      'Coming Soon',
                      style: TextStyle(
                        fontSize: s(19),
                        fontFamily: GoogleFonts.dmSans().fontFamily,
                        fontWeight: FontWeight.w600,
                        height: 0.78,
                        color: const Color(0xFFDFC55C),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOddsButton(
    String value,
    Gradient gradient,
    double Function(double) s,
  ) {
    return Expanded(
      child: Container(
        height: s(40),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(s(8)),
        ),
        alignment: Alignment.center,
        child: Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: s(10),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard();

  @override
  Widget build(BuildContext context) => const Text(
    "Ongoing Match Details",
    style: TextStyle(color: Colors.white),
  );
}
