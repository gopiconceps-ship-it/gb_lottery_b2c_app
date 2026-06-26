import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum HistoryType { lottery, sports, casino, horseRiding }

class HistoryCard extends StatelessWidget {
  final HistoryType type;
  final String title;
  final String statusLabel;
  final Color statusColor;
  final List<Widget> details;
  final String winningAmount;

  const HistoryCard({
    super.key,
    required this.type,
    required this.title,
    required this.statusLabel,
    required this.statusColor,
    required this.details,
    required this.winningAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF24232A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildIcon(),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              _buildBadge(),
            ],
          ),
          const Divider(height: 32, color: Colors.white12),
          ...details,
          const Divider(height: 32, color: Colors.white12),
          Text(
            "Winning: $winningAmount",
            style: TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }

 Widget _buildIcon() {
  if (type == HistoryType.lottery) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: Image.network(
        "https://placehold.co/30x30/png",
        width: 30,
        height: 30,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              color: Color(0xFFFFC107),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.confirmation_number,
              color: Colors.black,
              size: 18,
            ),
          );
        },
      ),
    );
  }

  return Icon(
    type == HistoryType.sports
        ? Icons.sports_cricket
        : Icons.casino,
    color: Colors.white,
    size: 24,
  );
}

  Widget _buildBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        statusLabel,
        style: TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class HistoryDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const HistoryDetailRow({super.key, required this.label, required this.value, this.valueColor,});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            "$label: ",
            style: GoogleFonts.inter(color: Colors.white, 
             fontWeight: FontWeight.w400,
            fontSize: 14),
          ),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w400,
               color: valueColor ?? Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}

