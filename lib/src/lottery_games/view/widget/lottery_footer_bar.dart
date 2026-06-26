import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gb_lottery/src/app/color_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/lottery/bloc/lottery_bloc.dart';
import 'package:gb_lottery/src/lottery_games/bloc/games/lottery_games_bloc.dart';
import 'package:gb_lottery/src/lottery_games/bloc/selection/lottery_selection_bloc.dart';
import 'package:gb_lottery/src/myCart_Screen/bloc/lottery_cart_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';
// Import your route names file
// import 'package:gb_lottery/src/core/routing/route_names.dart';

class LotteryFooterBar extends StatelessWidget {
  final double totalAmount;
  final int totalNumbers;
  final VoidCallback onToggle;
  final _log = Logger();

  LotteryFooterBar({
    super.key,
    required this.totalAmount,
    required this.totalNumbers,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1C1B20),
        border: Border(
          top: BorderSide(width: 2, color: ColorPalette.backgroundDark),
        ),
      ),
      child: SafeArea(
        child: Container(
          height: 80,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onToggle,
                    borderRadius: BorderRadius.circular(10),
                    splashColor: Colors.white10,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            "assets/images/icons/leadingicon.webp",
                            height: 46,
                            width: 46,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '₹${totalAmount.toStringAsFixed(2)}',
                                    style: GoogleFonts.dmSans(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w500,
                                      height: 1.30,
                                      letterSpacing: -0.28,
                                    ),
                                  ),
                                ),
                                Text(
                                  '$totalNumbers numbers',
                                  style: GoogleFonts.dmSans(
                                    color: const Color(0xFF9F9F9F),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    height: 1.30,
                                    letterSpacing: -0.12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Add To Cart Button
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () async {
  await context.push('/myCart');

  if (context.mounted) {
    // ✅ Reload cart from server after returning
    context.read<LotteryCartBloc>().add(LoadCart());

    try {
      final selBloc = context.read<LotterySelectionBloc>();
      final lotteryBloc = context.read<LotteryBloc>();
      final gamesBloc = context.read<LotteryGamesBloc>();

      final currentLottery = selBloc.state.selectedLottery;

      if (!lotteryBloc.isClosed) {
        lotteryBloc.add(FetchLotteries());
      }

      if (currentLottery != null && !gamesBloc.isClosed) {
        gamesBloc.add(FetchLotteryGames(lotteryId: currentLottery.id));
      }
    } catch (e, stack) {
      _log.d("ERROR: $e");
    }
  }
},
                  borderRadius: BorderRadius.circular(10),
                  child: Ink(
                    width: 136,
                    height: 44,
                    decoration: ShapeDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Color(0xFFA89A5F), Color(0xFFDFC45C)],
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'View Cart',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.dmSans(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          height: 1.30,
                          letterSpacing: -0.18,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
