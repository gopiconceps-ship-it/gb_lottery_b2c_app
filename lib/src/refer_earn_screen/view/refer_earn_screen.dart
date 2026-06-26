import 'package:flutter/material.dart';
import 'package:gb_lottery/src/common/widgets/default_top_navigation_bar.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class ReferEarnScreen extends StatelessWidget {
  const ReferEarnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Sample contact list based on your code
    final List<Map<String, String>> contacts = [
      {'name': 'Arun', 'initial': 'A'},
      {'name': 'Arul', 'initial': 'A'},
      {'name': 'Baranee', 'initial': 'B'},
      {'name': 'Bharath', 'initial': 'B'},
      {'name': 'Chandru', 'initial': 'C'},
      {'name': 'Dinesh', 'initial': 'D'},
      {'name': 'Elango', 'initial': 'E'},
    ];

    return Scaffold(
      backgroundColor: theme.context.of(context).scaffoldBackgroundColor,
      appBar: DefaultTopNavigationBar(
        title: 'Refer & Earn',
        showwallet: true,
        onBackTap: () => context.pop(),
        actions: [],
      ),
      body: Column(
        children: [
          // 1. Referral Stats Card (The top box in your code)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            width: double.infinity,
            height: 154,
            decoration: BoxDecoration(
              color: const Color(0xFF5643C8),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/referearn/referbanner.webp',
                fit: BoxFit.cover,
              ),
            ),
          ),

          // 2. Contact List Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Invite Contacts",
                style: GoogleFonts.inter(
                  color: theme.context.of(context).textTheme.bodyLarge?.color,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          // 3. Dynamic Contact List
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: contacts.length,
              separatorBuilder: (context, index) => Divider(
                color: theme.context.of(context).dividerColor.withOpacity(0.1),
                height: 32,
              ),
              itemBuilder: (context, index) {
                final contact = contacts[index];
                return _buildContactTile(context, contact['name']!, contact['initial']!);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactTile(BuildContext context, String name, String initial) {
    return Row(
      children: [
        // Avatar Circle
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: theme.context.of(context).cardColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              initial,
              style: GoogleFonts.inter(
                color: theme.context.of(context).textTheme.bodyLarge?.color,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        SizedBox(width: 12),
        // Name
        Expanded(
          child: Text(
            name,
            style: GoogleFonts.inter(
              color: theme.context.of(context).textTheme.bodyLarge?.color,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        // Send Button
        GestureDetector(
          onTap: () {
            // Handle Invite
          },
          child: Container(
            width: 70,
            height: 30,
            decoration: BoxDecoration(
              color: theme.context.of(context).cardColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                'Send',
                style: GoogleFonts.inter(
                  color: theme.context.of(context).textTheme.bodyLarge?.color,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
