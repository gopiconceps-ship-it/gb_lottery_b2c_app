import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/common/widgets/default_top_navigation_bar.dart';
import 'package:gb_lottery/src/drawer_menu/view/drawer_menu.dart'
    show DrawerMenu;
import 'package:gb_lottery/src/suggestion/bloc/suggestion_bloc.dart';
import 'package:gb_lottery/src/suggestion/view/suggestion_success_screen.dart';
import 'package:go_router/go_router.dart' show GoRouterHelper;
import 'package:google_fonts/google_fonts.dart';

class SuggestionBoxScreen extends StatefulWidget {
  const SuggestionBoxScreen({super.key});

  @override
  State<SuggestionBoxScreen> createState() => _SuggestionBoxScreenState();
}

class _SuggestionBoxScreenState extends State<SuggestionBoxScreen> {
  final TextEditingController _controller = TextEditingController();
  final String suggestionIcon =
      "assets/images/menu_drawer/suggestion_icon.webp";
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onFormSubmit(BuildContext context) {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      context.read<SuggestionBloc>().add(
        SubmitSuggestion(suggestionText: text),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a suggestion.'),
          backgroundColor: theme.context.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<SuggestionBloc>(),
      child: BlocListener<SuggestionBloc, SuggestionState>(
        listener: (context, state) {
          if (state.status == SuggestionStatus.success) {
            _controller.clear();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SuggestionSuccessScreen(),
              ),
            );
          } else if (state.status == SuggestionStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: theme.context.of(context).colorScheme.error,
              ),
            );
          }
        },
        child: BlocBuilder<SuggestionBloc, SuggestionState>(
          builder: (context, state) {
            final isLoading = state.status == SuggestionStatus.loading;
            return SafeArea(
              child: Scaffold(
                key: _scaffoldKey,
                backgroundColor: theme.context.of(context).scaffoldBackgroundColor,
                drawer: const DrawerMenu(),
                appBar: DefaultTopNavigationBar(
                  title: 'Suggestions',
                  showwallet: true,
                  onBackTap: () => context.pop(),
                  actions: [],
                ),
                body: Stack(
                  children: [
                    SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: theme.context.of(context).cardColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              children: [
                                SizedBox(height: 32),
                                Container(
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    color: theme.context.of(context).scaffoldBackgroundColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Image.asset(
                                    suggestionIcon,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                SizedBox(height: 20),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 30,
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        "We'd Love To Hear From You!",
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.inter(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Share your suggestions with us & we will make it happen',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.inter(
                                          color: Colors.white.withValues(
                                            alpha: 0.6,
                                          ),
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 32),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: TextField(
                                    controller: _controller,
                                    maxLines: 6,
                                    style: TextStyle(color: Colors.white),
                                    decoration: InputDecoration(
                                      hintText: 'Write your message here',
                                      fillColor: theme.context.of(context).scaffoldBackgroundColor,
                                      filled: true,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 24),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    0,
                                    16,
                                    24,
                                  ),
                                  child: GestureDetector(
                                    onTap: isLoading
                                        ? null
                                        : () => _onFormSubmit(context),
                                    child: Container(
                                      width: double.infinity,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.centerRight,
                                          end: Alignment.centerLeft,
                                          colors: [
                                            theme.context.of(context).primaryColor,
                                            theme.context.of(context).primaryColor.withValues(alpha: 0.8),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Center(
                                        child: Text(
                                          'Submit',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isLoading)
                      Container(
                        color: Colors.black.withValues(alpha: 0.6),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: theme.context.of(context).primaryColor,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
