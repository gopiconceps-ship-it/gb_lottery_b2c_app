import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/category/bloc/category_bloc.dart';
import 'package:gb_lottery/src/common/widgets/wallet_button.dart';
import 'package:gb_lottery/src/home/data/home_mock_data.dart';
import 'package:go_router/go_router.dart';

class CategoryDetailView extends StatelessWidget {
  const CategoryDetailView({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<CategoryBloc>()..add(LoadCategoryDetail(categoryId)),
      child: BlocBuilder<CategoryBloc, CategoryState>(
        builder: (context, state) {
          final isCricket = categoryId == 'cricket';
          final category = state.selectedCategory;
          final title =
              category?.name ?? categoryId.replaceAll('_', ' ').toUpperCase();
          final bannerAsset = (category?.imagePath.isNotEmpty ?? false)
              ? category!.imagePath
              : 'assets/images/home/home_cricket.webp';

          return Scaffold(
            backgroundColor: theme.context.of(context).scaffoldBackgroundColor,
            appBar: AppBar(
              leading: IconButton(
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: theme.context.of(context).textTheme.bodyLarge?.color,
                  size: 20,
                ),
                onPressed: () => context.pop(),
              ),
              title: SizedBox(
                height: 36,
                child: Image.asset(
                  HomeMockData.gbLogoPath,
                  fit: BoxFit.contain,
                  errorBuilder: (_, Object? e, StackTrace? st) => Text(
                    'GB',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                      color: theme.context.of(context).primaryColor,
                    ),
                  ),
                ),
              ),
              centerTitle: true,
              backgroundColor: theme.context.of(context).scaffoldBackgroundColor,
              elevation: 0,
              surfaceTintColor: Colors.transparent,
              actions: [
                const Padding(
                  padding: EdgeInsets.only(right: 16),
                  child: WalletButton(),
                ),
              ],
            ),
            body: state.status == CategoryStatus.loading
                ? Center(
                    child: CircularProgressIndicator(
                      color: theme.context.of(context).primaryColor,
                    ),
                  )
                : SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 12),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            color: theme.context.of(context).primaryColor,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildEventCard(context, isCricket, bannerAsset, title),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildEventCard(
    BuildContext context,
    bool isCricket,
    String bannerAsset,
    String title,
  ) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        alignment: Alignment.bottomLeft,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Image.asset(
              bannerAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, Object? e, StackTrace? st) => Container(
                color: theme.context.of(context).canvasColor,
                child: Icon(
                  Icons.image,
                  color: theme.context.of(context).primaryColor,
                  size: 48,
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.85),
                ],
              ),
            ),
            child: isCricket
                ? _buildCricketOverlay()
                : _buildGenericOverlay(title),
          ),
        ],
      ),
    );
  }

  Widget _buildCricketOverlay() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.theme.primaryColor.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'T20',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  color: Colors.black87,
                  letterSpacing: 1,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                "ICC MEN'S T20 WORLD CUP INDIA & SRI LANKA 2026",
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: Colors.white,
                  letterSpacing: 0.3,
                  height: 1.25,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'INDIA & SRI LANKA',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12,
            color: AppTheme.theme.primaryColor,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          '07 FEB - 08 MAR',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildGenericOverlay(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title.toUpperCase(),
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 18,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Explore games & events',
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 13,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }
}