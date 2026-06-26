import 'dart:async';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:gb_lottery/src/home/bloc/home_bloc.dart';
import 'package:go_router/go_router.dart';

class GameCategoriesSection extends StatefulWidget {
  const GameCategoriesSection({super.key});

  @override
  State<GameCategoriesSection> createState() => _GameCategoriesSectionState();
}

class _GameCategoriesSectionState extends State<GameCategoriesSection> {
  final ScrollController _ctrl = ScrollController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 3), (t) {
      if (!_ctrl.hasClients) return;

      final w = MediaQuery.of(context).size.width;
      final scale = w / 360;
      double s(double v) => v * scale;

      // scaled step (64 + 16 = 80 originally)
      double step = s(80.0);

      if (_ctrl.offset >= _ctrl.position.maxScrollExtent - 5) {
        _ctrl.jumpTo(0);
      } else {
        _ctrl.animateTo(
          _ctrl.offset + step,
          duration: const Duration(milliseconds: 500),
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
    final scale = w / 360;
    double s(double v) => v * scale;

    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state.status == HomeStatus.loading) {
          return _loader(context, s);
        }

        final categories = state.categories;
        if (categories.isEmpty) return const SizedBox.shrink();

        final loopingList = [...categories, ...categories, ...categories];

        return SizedBox(
          height: s(110),
          
          child: ListView.separated(
            controller: _ctrl,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
           // itemCount: loopingList.length,
             itemCount: 99999,    
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              //final item = loopingList[index];
              final item = categories[index % categories.length]; 
              return FadeInLeft(
                delay: Duration(milliseconds: (index % categories.length) * 50),
                child: _buildCategoryItem(context, item, s),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildCategoryItem(
    BuildContext context,
    dynamic item,
    double Function(double) s,
  ) {
    return Column(
      children: [
        GestureDetector(
          onTap: () =>
              item.name == 'Lottery' ? context.push("/lotteryhome") : null,
          child: SizedBox(
            width: s(56),
            height: s(70),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  "assets/images/home/all_images/framegame.webp",
                  width: s(49),
                  height: s(61),
                  fit: BoxFit.fill,
                ),
                Padding(
                  padding: EdgeInsets.all(s(7.1)),
                  child: (item.imagePath.trim().isEmpty)
                      ? _buildPlaceholderIcon(s)
                      : Image.asset(
                          item.imagePath,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                              _buildPlaceholderIcon(s),
                        ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: s(6)),
        Text(
          item.name,
          style: TextStyle(
            fontSize: s(10),
            fontWeight: FontWeight.w600,
            color: const Color(0xFFD8AC70),
          ),
        ),
      ],
    );
  }

  Widget _loader(BuildContext context, double Function(double) s) => SizedBox(
    height: s(118),
    child: Center(
      child: CircularProgressIndicator(color: AppTheme.theme.primaryColor),
    ),
  );

  Widget _buildPlaceholderIcon(double Function(double) s) => Container(
    color: AppTheme.theme.canvasColor,
    child: Icon(
      Icons.casino_rounded,
      color: AppTheme.theme.primaryColor,
      size: s(32),
    ),
  );
}
