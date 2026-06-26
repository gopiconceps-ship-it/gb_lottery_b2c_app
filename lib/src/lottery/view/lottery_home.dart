import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:gb_lottery/src/app/text_styles.dart';
import 'package:gb_lottery/src/common/models/game_model.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/common/widgets/default_top_navigation_bar.dart';

import 'package:gb_lottery/src/lottery/bloc/lottery_bloc.dart';

import 'package:gb_lottery/src/lottery/view/lottery_card.dart';
import 'package:gb_lottery/src/lottery/view/widgets/chips_horizontal_row.dart';
import 'package:gb_lottery/src/lottery/view/widgets/fantasy_sports.dart';
import 'package:gb_lottery/src/lottery/view/widgets/lottery_banner_section.dart';
import 'package:gb_lottery/src/lottery/view/widgets/lottery_bottom_navbar.dart';
import 'package:gb_lottery/src/lottery/view/widgets/lottery_result_card.dart';
import 'package:gb_lottery/src/lottery/view/widgets/pure_luck_section.dart';
import 'package:gb_lottery/src/lottery/view/widgets/quick_actions_row.dart';
import 'package:gb_lottery/src/lottery/view/widgets/whats_in_gb_section.dart';
import 'package:gb_lottery/src/lottery/view/widgets/winners_section.dart';
import 'package:gb_lottery/src/lottery/view/widgets/yzabc_game_section.dart';
import 'package:gb_lottery/src/lottery_games/repo/lottery_game_repository.dart';
import 'package:logger/logger.dart';

class LotteryHome extends StatelessWidget {
  const LotteryHome({super.key});

  @override
  Widget build(BuildContext context) {
    final themedata = theme.context.of(context);
    final _log = Logger();
    final w = MediaQuery.of(context).size.width;
    final scale = w / 375;

    double s(double v) => v * scale;

    return BlocProvider(
      create: (_) =>
          LotteryBloc(getIt<LotteryGameRepository>())
            ..add(const InitializeLottery()),

      child: Scaffold(
        backgroundColor: themedata.scaffoldBackgroundColor,

        body: BlocSelector<LotteryBloc, LotteryState, (LotteryStatus, String)>(
          selector: (state) => (state.status, state.message),

          builder: (context, statusAndMessage) {
            final (status, message) = statusAndMessage;

            if (status == LotteryStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (status == LotteryStatus.failure) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    message.isNotEmpty
                        ? message
                        : 'Something went wrong. Please try again.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              );
            }

            return Column(
              children: [
                const DefaultTopNavigationBar(
                  balance: null,
                  showBackButton: true,
                  title: 'Lottery',
                  showwallet: true,
                  backButtonIcon: Icons.arrow_back_ios,
                  actions: [],
                ),

                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      context.read<LotteryBloc>().add(
                        const InitializeLottery(),
                      );

                      await context.read<LotteryBloc>().stream.firstWhere(
                        (state) => state.status != LotteryStatus.loading,
                      );
                    },

                    child: BlocBuilder<LotteryBloc, LotteryState>(
                      builder: (context, state) {
                        debugPrint(
                          "LotteryHome::SelectedState=${state.selectedState}",
                        );

                        debugPrint(
                          "LotteryHome::AvailableStates=${state.availableStates}",
                        );

                        /// FILTER LOTTERIES BASED ON SELECTED STATE
                        final filteredLotteries = state.selectedState == 'All'
                            ? state.lotteries
                            : state.lotteries.where((lottery) {
                                return lottery.stateName.toLowerCase().trim() ==
                                    state.selectedState.toLowerCase().trim();
                              }).toList();

                        debugPrint(
                          "LotteryHome::FilteredCount=${filteredLotteries.length}",
                        );

                        /// ABC GAMES
                        final abcLotteries = filteredLotteries
                            .where((l) => l.type == 'REGULAR' && l.hasABC)
                            .toList();

                        /// YZABC GAMES
                        final yzabcLotteries = filteredLotteries
                            .where((l) => l.type == 'REGULAR' && l.hasYZABC)
                            .toList();

                        /// SPECIAL LOTTERIES
                        final specialLotteries = filteredLotteries
                            .where((l) => l.type == 'SPECIAL')
                            .toList();

                        debugPrint("LotteryHome::ABC=${abcLotteries.length}");

                        debugPrint(
                          "LotteryHome::YZABC=${yzabcLotteries.length}",
                        );

                        debugPrint(
                          "LotteryHome::SPECIAL=${specialLotteries.length}",
                        );

                        final tabindex = state.currentTabIndex;

                        _log.d("LotteryHome::CurrentTabIndex=$tabindex");

                        return ListView(
                          padding: EdgeInsets.zero,
                          children: [
                            SizedBox(height: s(16)),

                            const LotteryBannerSection(),

                            SizedBox(height: s(16)),

                            /// STATE CHIPS
                            BlocSelector<
                              LotteryBloc,
                              LotteryState,
                              (String, List<String>)
                            >(
                              selector: (state) {
                                debugPrint(
                                  "LotteryHome::Chips::Selected=${state.selectedState}",
                                );

                                debugPrint(
                                  "LotteryHome::Chips::States=${state.availableStates}",
                                );

                                return (
                                  state.selectedState,
                                  state.availableStates,
                                );
                              },

                              builder: (context, selectedTuple) {
                                final bloc = context.read<LotteryBloc>();

                                return ChipsHorizontalRow(
                                  selectedState: selectedTuple.$1,

                                  chips: selectedTuple.$2,

                                  onSelected: (selectedState) {
                                    debugPrint(
                                      "LotteryHome::ChipClicked=$selectedState",
                                    );

                                    bloc.add(SelectState(state: selectedState));
                                  },
                                );
                              },
                            ),

                            SizedBox(height: s(20)),

                            if (tabindex == 2) ...[
                              LotteryHistoryCard(
                                selectedState: state.selectedState,
                                historyData: state.history,
                              ),

                              SizedBox(height: s(16)),
                            ] else ...[
                              /// ABC GAMES
                              if (abcLotteries.isNotEmpty) ...[
                                _buildSectionTitle("ABC Games", themedata, s),

                                _buildLotteryGrid(abcLotteries, "ABC", s),
                              ],

                              SizedBox(height: s(20)),

                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16.0),
                                child: WinnersSection(),
                              ),

                              SizedBox(height: s(16)),

                              const QuickActionsRow(),

                              /// YZABC GAMES
                              if (yzabcLotteries.isNotEmpty) ...[
                                SizedBox(height: s(20)),

                                _buildSectionTitle("YZABC Games", themedata, s),

                                _buildLotteryGrid(yzabcLotteries, "YZABC", s),
                              ],

                              /// SPECIAL LOTTERY
                              if (specialLotteries.isNotEmpty) ...[
                                SizedBox(height: s(20)),

                                _buildSectionTitle(
                                  "SPECIAL LOTTERY",
                                  themedata,
                                  s,
                                ),

                                _buildLotteryGrid(specialLotteries, null, s),
                              ],

                              SizedBox(height: s(16)),

                              BlocSelector<
                                LotteryBloc,
                                LotteryState,
                                List<GameModel>
                              >(
                                selector: (state) => state.yzabcGames,

                                builder: (context, yzabcGames) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0,
                                    ),
                                    child: YzabcGameSection(games: yzabcGames),
                                  );
                                },
                              ),

                              SizedBox(height: s(16)),

                              BlocSelector<
                                LotteryBloc,
                                LotteryState,
                                List<LotteryFeatureModel>
                              >(
                                selector: (state) => state.features,

                                builder: (context, features) {
                                  return WhatsInGbSection(features: features);
                                },
                              ),

                              SizedBox(height: s(16)),

                              const FantasySports(),

                              SizedBox(height: s(16)),

                              const PureLuckSection(),

                              SizedBox(height: s(32)),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),

        bottomNavigationBar: BlocSelector<LotteryBloc, LotteryState, int>(
          selector: (state) => state.currentTabIndex,

          builder: (context, currentTabIndex) {
            final bloc = context.read<LotteryBloc>();

            _log.d("LotteryHome::CurrentTabIndex=$currentTabIndex");
            return LotteryBottomNavBar(
              currentIndex: currentTabIndex,

              onTabSelected: (index) {
                debugPrint("LotteryHome::BottomTab=$index");

                bloc.add(SelectTab(tabIndex: index));

                if (index == 2) {
                  bloc.add(const LoadHistory());
                }
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionTitle(
    String title,
    ThemeData themedata,
    double Function(double) s,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(16)),
      child: Center(
        child: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 18,
            fontStyle: FontStyle.italic,
            foreground: Paint()
              ..shader = const LinearGradient(
                colors: [
                  Color(0xFFDFC45C),
                  Color(0xFFF3E5AB),
                  Color(0xFFDFC45C),
                ],
              ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 20.0)),
          ),
        ),
      ),
    );
  }

  Widget _buildLotteryGrid(
    List<dynamic> lotteries,
    String? filter,
    double Function(double) s,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(16), vertical: s(12)),

      child: GridView.builder(
        shrinkWrap: true,

        physics: const NeverScrollableScrollPhysics(),

        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: s(9),
          mainAxisSpacing: s(10),
          childAspectRatio: 1.0,
        ),

        itemCount: lotteries.length,

        itemBuilder: (context, index) {
          final lottery = lotteries[index];

          debugPrint(
            "LotteryHome::GridItem=${lottery.drawName} | ${lottery.stateName}",
          );

          return LotteryCard(lottery: lottery, categoryFilter: filter);
        },
      ),
    );
  }
}
