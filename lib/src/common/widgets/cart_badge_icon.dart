import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/app/color_palette.dart';
import 'package:gb_lottery/src/myCart_Screen/bloc/lottery_cart_bloc.dart';

import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class CartBadgeIcon extends StatelessWidget {
  const CartBadgeIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final scale = w / 375;
    double s(double v) => v * scale;

    return BlocBuilder<LotteryCartBloc, LotteryCartState>(
      builder: (context, cartState) {
        if (cartState.items.isEmpty) return const SizedBox.shrink();
        return GestureDetector(
          onTap: () => context.push('/myCart'),
          child: Badge(
            label: Text(
              cartState.totalCount > 9 ? '9+' : cartState.totalCount.toString(),
              style: GoogleFonts.dmSans(
                color: ColorPalette.textPrimary,
                fontSize: s(8),
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: ColorPalette.primary,
            child: Icon(
              Icons.shopping_cart_outlined,
              color: ColorPalette.textPrimary,
              size: s(24),
            ),
          ),
        );
      },
    );
  }
}
