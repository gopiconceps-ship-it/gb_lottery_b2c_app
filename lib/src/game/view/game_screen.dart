import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/app/color_palette.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/game/bloc/game_bloc.dart';
import 'package:gb_lottery/src/common/models/game_model.dart';
import 'package:gb_lottery/src/app/app_theme.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<GameBloc>()..add(const LoadGames()),
      child: BlocBuilder<GameBloc, GameState>(
        builder: (context, state) {
          if (state.status == GameStatus.loading) {
            return Center(
              child: Padding(
                padding: EdgeInsets.only(top: 100),
                child: CircularProgressIndicator(color: theme.context.of(context).primaryColor),
              ),
            );
          }

          if (state.status == GameStatus.failure) {
            return Center(
              child: Text(
                state.message,
                style: TextStyle(color: Colors.red),
              ),
            );
          }

          final games = state.games;

          if (games.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.only(top: 100),
                child: Text('No games found', style: TextStyle(color: Colors.white)),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                ...List.generate((games.length / 4).ceil(), (rowIndex) {
                  final startIdx = rowIndex * 4;
                  final items = games
                      .asMap()
                      .entries
                      .where((e) => e.key >= startIdx && e.key < startIdx + 4)
                      .toList();

                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: rowIndex < (games.length / 4).ceil() - 1 ? 12 : 0,
                    ),
                    child: Row(
                      children: items.map((e) {
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: e.key % 4 == 0 ? 0 : 6,
                              right: e.key % 4 == 3 ? 0 : 6,
                            ),
                            child: _PureLuckCard(
                              game: e.value,
                              gameNumber: e.key + 1,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}


class _PureLuckCard extends StatelessWidget {
  const _PureLuckCard({required this.game, required this.gameNumber});

  final GameModel game;
  final int gameNumber;

  @override
  Widget build(BuildContext context) {
    final goldColor = theme.context.of(context).primaryColor;
    const cardRadius = 12.0;
    const borderWidth = 1.5;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(cardRadius),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(cardRadius),
                border: Border.all(color: goldColor, width: borderWidth),
                boxShadow: [
                  BoxShadow(
                    color: goldColor.withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(cardRadius - 0.5),
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                      child: Image.asset(
                        game.image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, Object? e, StackTrace? st) =>
                            Container(
                              color: theme.context.of(context).cardColor,
                              child: Icon(
                                Icons.casino_rounded,
                                color: goldColor,
                                size: 32,
                              ),
                            ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.75),
                          ],
                        ),
                      ),
                      child: Text(
                        game.state,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 9,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Game ${gameNumber.toString().padLeft(2, '0')}',
              style: TextStyle(
                fontSize: 11,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
