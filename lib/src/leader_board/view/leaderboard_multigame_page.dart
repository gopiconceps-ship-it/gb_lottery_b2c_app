// leaderboard_multigame.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/widgets/default_top_navigation_bar.dart';
import 'package:gb_lottery/src/leader_board/bloc/leaderboard_bloc.dart';
import 'package:gb_lottery/src/leader_board/bloc/leaderboard_event.dart';
import 'package:gb_lottery/src/leader_board/bloc/leaderboard_state.dart';
import 'package:gb_lottery/src/leader_board/view/widgets/leaderboard_list_item.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class LeaderboardMultigame extends StatefulWidget {
  final bool useScaffold;

  const LeaderboardMultigame({
    super.key,
    this.useScaffold = true,
  });

  @override
  State<LeaderboardMultigame> createState() =>
      _LeaderboardMultigameState();
}

class _LeaderboardMultigameState
    extends State<LeaderboardMultigame> {
  final List<String> _gameTypes = [
    'Classic Rummy',
    'Chess',
    'Ludo',
    'Cricket',
    'Football',
  ];

  String _selectedGame = 'Classic Rummy';

  @override
  Widget build(BuildContext context) {
    final body = SafeArea(
      top: widget.useScaffold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(
              16,
              16,
              16,
              10,
            ),
            width: double.infinity,
            height: 154,
            decoration: BoxDecoration(
              color: const Color(0xFF5643C8),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Image.asset(
                  'assets/images/leader/group.webp',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

          _buildGameTypeSelector(),

          const SizedBox(height: 12),

          Expanded(
            child: Container(
              color: const Color(0xFF24232A),
              child: BlocBuilder<
                  LeaderboardBloc,
                  LeaderboardState>(
                builder: (context, state) {
                  if (state.status ==
                      LeaderboardStatus.loading) {
                    return const Center(
                      child:
                          CircularProgressIndicator(),
                    );
                  }

                  if (state.status ==
                      LeaderboardStatus.failure) {
                    return Center(
                      child: Text(
                        state.message,
                        style: const TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    );
                  }

                  if (state.leaderboard.isEmpty) {
                    return const Center(
                      child: Text(
                        "No Data Found",
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    physics:
                        const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(
                      top: 10,
                      bottom: 120,
                    ),
                    itemCount:
                        state.leaderboard.length,
                    separatorBuilder: (_, __) =>
                        Divider(
                      color: Colors.white
                          .withOpacity(0.05),
                      indent: 16,
                      endIndent: 16,
                      height: 1,
                    ),
                    itemBuilder: (
                      context,
                      index,
                    ) {
                      final item =
                          state.leaderboard[index];

                      final bool isLocalUser =
                          item.rank == 1;

                      return LeaderboardRowItem(
                        rank: item.rank
                            .toString()
                            .padLeft(2, '0'),

                        playerName:
                            item.name.isNotEmpty
                                ? item.name
                                : item.uid,

                        coinCount: item
                            .totalWinnings
                            .toString(),

                        isHighlighted:
                            isLocalUser,
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );

    if (!widget.useScaffold) {
      return body;
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (
        didPop,
        result,
      ) {
        if (didPop) return;

        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/home');
        }
      },
      child: Scaffold(
        backgroundColor:
            const Color(0xFF1A1A1A),

        appBar: DefaultTopNavigationBar(
          title: 'Leaderboard',
          showwallet: true,
          onBackTap: widget.useScaffold
              ? () => context.pop()
              : null,
          actions: const [],
        ),

        body: body,
      ),
    );
  }

  Widget _buildGameTypeSelector() {
  return Theme(
    data: Theme.of(context).copyWith(
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      popupMenuTheme: PopupMenuThemeData(
        color: const Color(0xFF313038),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: Colors.white.withOpacity(0.1),
          ),
        ),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: PopupMenuButton<String>(
        elevation: 4,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black45,
        position: PopupMenuPosition.under,
        offset: const Offset(8, 0),
        constraints: const BoxConstraints(
          minWidth: 150,
          maxWidth: 180,
        ),
        color: const Color(0xFF313038),
        onSelected: (val) {
          if (mounted) {
            setState(() => _selectedGame = val);
          }
        },
        itemBuilder: (context) {
          return _gameTypes.map((type) {
            return PopupMenuItem<String>(
              value: type,
              height: 42,
              child: Text(
                type,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontFamily:
                      GoogleFonts.inter().fontFamily,
                  fontWeight: FontWeight.w400,
                ),
              ),
            );
          }).toList();
        },
        child: Container(
          width: double.infinity,
          height: 42,
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF24232A),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _selectedGame,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontFamily:
                      GoogleFonts.inter().fontFamily,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down,
                color: Colors.white,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
}