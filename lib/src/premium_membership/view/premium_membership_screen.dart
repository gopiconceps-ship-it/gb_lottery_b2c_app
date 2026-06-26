import 'package:flutter/material.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:gb_lottery/src/common/widgets/default_top_navigation_bar.dart';
import 'package:gb_lottery/src/drawer_menu/view/drawer_menu.dart';
import 'package:go_router/go_router.dart';

class PremiumMembershipScreen extends StatefulWidget {
  const PremiumMembershipScreen({super.key});

  @override
  State<PremiumMembershipScreen> createState() => _PremiumMembershipScreenState();
}

class _PremiumMembershipScreenState extends State<PremiumMembershipScreen> {
  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
    return SafeArea(
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: theme.context.of(context).scaffoldBackgroundColor,
        drawer: const DrawerMenu(),
        appBar: DefaultTopNavigationBar(
          title: 'Premium Membership',
          showwallet: true,
          onBackTap: () => context.pop(),
          actions: [],
        ),
        body: Stack(
          children: [
            _premiumCard(),
          ],
        ),
      ),
    );
  }

  Widget _premiumCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
     /* decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF2C2F3A),
            Color(0xFF1E212A),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),*/
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// TOP TAG
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: theme.context.of(context).cardColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                "30 days free trial",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          /// TITLE
          const Text(
            "Teams",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 12),

          /// PRICE
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: const [
              Text(
                "\$12",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 6),
              Text(
                "per month/user",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          /// DESCRIPTION
          const Text(
            "Highly recommended for small teams who seek to upgrade their time & perform.",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 20),

          /// BUTTON
          Container(
            width: double.infinity,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: LinearGradient(
                colors: [
                  theme.context.of(context).primaryColor,
                  theme.context.of(context).primaryColor.withOpacity(0.8),
                ],
              ),
            ),
            alignment: Alignment.center,
            child: const Text(
              "Get started",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 20),

          /// DIVIDER
          const Divider(color: Colors.white24),

          const SizedBox(height: 12),

          /// FEATURES TITLE
          const Text(
            "Free plan features, plus:",
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 12),

          /// FEATURES LIST
          _feature("1 team"),
          _feature("Schedule meetings as a team"),
          _feature("Round-Robin, Fixed Round-Robin"),
          _feature("Collective Events"),
          _feature("Advanced Routing Forms"),
          _feature("Team Workflows"),
        ],
      ),
    );
  }

  Widget _feature(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          const Icon(Icons.check, color: Colors.white, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

}