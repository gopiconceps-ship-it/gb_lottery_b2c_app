import 'dart:async';
import 'package:flutter/material.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:gb_lottery/src/app/text_styles.dart';
import 'package:gb_lottery/src/common/models/lottery_model.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';

class LotteryCard extends StatefulWidget {
  final LotteryModel lottery;
  final String? categoryFilter;
  final bool isAllowed;
   

  const LotteryCard({
    super.key,
    required this.lottery,
    this.categoryFilter,
    this.isAllowed = true,
  });

  @override
  State<LotteryCard> createState() => _LotteryCardState();
}

class _LotteryCardState extends State<LotteryCard> {
  Timer? _timer;
  Duration _remainingTime = Duration.zero;
  final _log = Logger();
  
  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _calculateRemainingTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _calculateRemainingTime();
      });
    });
  }
num getMaxPrize(LotteryModel lottery, String? categoryFilter) {
  final filteredGames = lottery.games.where((g) {
    if (categoryFilter == "ABC") {
      return g.series == "ABC" && g.digits <= 3;
    }

    if (categoryFilter == "YZABC") {
      return g.series == "YZABC" && g.digits <= 5;
    }

    if (categoryFilter == "SPECIAL_SERIES") {
      return g.series == "SPECIAL_SERIES";
    }

    return true;
  }).toList();

  if (filteredGames.isEmpty) return 0;

  return filteredGames
      .map((g) => g.priceAmount)
      .reduce((a, b) => a > b ? a : b);
}

String formatPrizeAmount(num amount) {
  if (amount >= 10000000) {
    return "${(amount / 10000000).toStringAsFixed(0)} Crore";
  }

  if (amount >= 100000) {
    return "${(amount / 100000).toStringAsFixed(0)} Lakh";
  }

  if (amount >= 1000) {
    return "${(amount / 1000).toStringAsFixed(0)} K";
  }

  return amount.toStringAsFixed(0);
}
  void _calculateRemainingTime() {
    final now = DateTime.now();
    DateTime? drawDateTime;

    if (widget.lottery.drawDate != null) {
      try {
        drawDateTime = DateTime.parse(widget.lottery.drawDate!);
        if (widget.lottery.drawTimes.isNotEmpty) {
          final timeParts = widget.lottery.drawTimes[0].split(':');
          if (timeParts.length == 2) {
            drawDateTime = DateTime(
              drawDateTime.year,
              drawDateTime.month,
              drawDateTime.day,
              int.tryParse(timeParts[0]) ?? 0,
              int.tryParse(timeParts[1]) ?? 0,
            );
          }
        }
      } catch (e) {
        // Fallback
      }
    } else if (widget.lottery.drawTimes.isNotEmpty) {
      for (var timeStr in widget.lottery.drawTimes) {
        final parts = timeStr.split(':');
        if (parts.length == 2) {
          var drawTime = DateTime(
            now.year,
            now.month,
            now.day,
            int.tryParse(parts[0]) ?? 0,
            int.tryParse(parts[1]) ?? 0,
          );

          if (drawTime.isAfter(now)) {
            drawDateTime = drawTime;
            break;
          }
        }
      }

      if (drawDateTime == null && widget.lottery.drawTimes.isNotEmpty) {
        final parts = widget.lottery.drawTimes[0].split(':');
        drawDateTime = DateTime(
          now.year,
          now.month,
          now.day + 1,
          int.tryParse(parts[0]) ?? 0,
          int.tryParse(parts[1]) ?? 0,
        );
      }
    }

    if (drawDateTime != null) {
      _remainingTime = drawDateTime.difference(now);
      if (_remainingTime.isNegative) {
        _remainingTime = Duration.zero;
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel(); // MANDATORY: Stop timer when widget is removed
    super.dispose();
  }

  String _getPlaceholderImage(String stateName) {
    if (stateName.toLowerCase().contains("assam")) {
      return "assets/images/icons/state_lottery.webp";
    } else if (stateName.toLowerCase().contains("arunalchal")) {
      return "assets/images/icons/state_lottery.webp";
    }
    else if (stateName.toLowerCase().contains("kerala")) {
      return "assets/images/icons/kerala_lottry.webp";
    }
    return "assets/images/icons/state_lottery.webp";
  }

  @override
  Widget build(BuildContext context) {
    final themedata = theme.context.of(context);
    final w = MediaQuery.of(context).size.width;
    final scale = w / 375;
    double s(double v) => v * scale;

    final hours = _remainingTime.inHours.toString().padLeft(2, '0');
    final minutes = (_remainingTime.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (_remainingTime.inSeconds % 60).toString().padLeft(2, '0');

    return Container(
      width: s(167),
      height: s(160),
      padding: EdgeInsets.all(s(10)),
      decoration: BoxDecoration(
        // Slightly lower opacity container color if unassigned
        color: widget.isAllowed
            ? themedata.cardColor
            : themedata.cardColor.withOpacity(0.6),
        borderRadius: BorderRadius.circular(s(8)),
      ),
      // 🎯 Using Opacity widget to uniformly dim the card contents if not assigned
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: widget.isAllowed ? 1.0 : 0.4,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: s(50),
                  width: s(50),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    image: DecorationImage(
                      image: AssetImage(
                        _getPlaceholderImage(widget.lottery.stateName),
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(width: s(10)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.lottery.drawName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.dmSans12SemiBold.copyWith(
                          fontSize: s(12),
                          color: themedata.textTheme.bodyLarge?.color,
                        ),
                      ),
                      SizedBox(height: s(1)),
                      Text(
                        "Win Price",
                        style: TextStyles.dmSans12.copyWith(
                          fontSize: s(12),
                          color: themedata.textTheme.bodyMedium?.color,
                        ),
                      ),
                      SizedBox(height: s(1)),
                    Text(
  "₹${formatPrizeAmount(
    getMaxPrize(widget.lottery, widget.categoryFilter),
  )}",
  style: TextStyles.dmSans12SemiBold.copyWith(
    fontSize: s(12),
    color: themedata.textTheme.bodyLarge?.color,
  ),
),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: s(8)),
            Text(
              "Next draw starts in :",
              style: TextStyles.dmSans10.copyWith(
                fontSize: s(10),
                color: themedata.textTheme.bodyMedium?.color,
              ),
            ),
            SizedBox(height: s(4)),
            Row(
              children: [
                _timeBox("$hours h", s, themedata),
                SizedBox(width: s(3)),
                Text(
                  ":",
                  style: TextStyles.dmSans12SemiBold.copyWith(
                    fontSize: s(12),
                    color: themedata.textTheme.bodyLarge?.color,
                  ),
                ),
                SizedBox(width: s(5)),
                _timeBox("$minutes m", s, themedata),
                SizedBox(width: s(3)),
                Text(
                  ":",
                  style: GoogleFonts.dmSans(
                    fontSize: s(12),
                    fontWeight: FontWeight.w600,
                    color: themedata.textTheme.bodyLarge?.color,
                  ),
                ),
                SizedBox(width: s(5)),
                _timeBox("$seconds s", s, themedata),
              ],
            ),
            SizedBox(height: s(8)),
            GestureDetector(
              onTap: () {
                if (!context.mounted) return;

                context.push(
                  '/lotterygame',
                  extra: {
                    'lottery': widget.lottery,
                    'categoryFilter': widget.categoryFilter,
                  },
                );
              },
              child: Container(
                width: double.infinity,
                height: s(34),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: widget.isAllowed
                      ? themedata.colorScheme.surface
                      : Colors
                            .transparent, // Clean border/muted background look
                  borderRadius: BorderRadius.circular(s(6)),
                  border: widget.isAllowed
                      ? null
                      : Border.all(color: Colors.grey.shade700, width: 1),
                ),
                child: Text(
                  widget.isAllowed ? "Play Now" : "Not Assigned",
                  style: TextStyles.dmSans12SemiBold.copyWith(
                    fontSize: s(12),
                    color: widget.isAllowed
                        ? themedata.textTheme.bodyLarge?.color
                        : Colors.grey.shade500, // Explicit gray label text
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _timeBox(String text, double Function(double) s, ThemeData themedata) {
    return Container(
      width: s(40),
      height: s(18),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: widget.isAllowed
            ? themedata.colorScheme.surface
            : themedata.colorScheme.surface.withOpacity(0.3),
        borderRadius: BorderRadius.circular(s(4)),
      ),
      child: Text(
        text,
        style: TextStyles.dmSans10SemiBold.copyWith(
          fontSize: s(10),
          color: themedata.textTheme.bodyLarge?.color,
        ),
      ),
    );
  }
}
