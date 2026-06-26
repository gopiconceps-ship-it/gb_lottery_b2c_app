import 'package:flutter/material.dart';
import 'package:gb_lottery/src/common/widgets/wallet_button.dart';

class InternalPageHeader extends StatelessWidget {
  final String title;
  const InternalPageHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 70,
      collapsedHeight: 70,
      pinned: true,
      elevation: 0,
      backgroundColor: const Color(0xFF1C1B20),
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: EdgeInsets.zero,
        title: Container(
          height: 70,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: const Icon(Icons.menu_rounded, color: Colors.white),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const WalletButton(), // Add your wallet button here
            ],
          ),
        ),
      ),
    );
  }
}

