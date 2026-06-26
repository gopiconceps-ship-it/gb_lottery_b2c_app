import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/register/bloc/register_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gb_lottery/src/app/app_theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    nameController.text = "";
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  void _onSavePressed(BuildContext context) {
    final name = nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Please enter your name"),
          backgroundColor: theme.context.of(context).colorScheme.error,
        ),
      );
      return;
    }
    context.read<RegisterBloc>().add(SubmitRegister(name: name));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<RegisterBloc>(),
      child: BlocListener<RegisterBloc, RegisterState>(
        listener: (context, state) {
          print("🔵 STATE STATUS: ${state.status}");

          if (state.status == RegisterStatus.success) {
            print("🟢 NAVIGATING TO SUCCESS PAGE");

            context.go("/success");
          } else if (state.status == RegisterStatus.failure) {
            print("🔴 ERROR: ${state.message}");

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        child: BlocBuilder<RegisterBloc, RegisterState>(
          builder: (context, state) {
            final isLoading = state.status == RegisterStatus.loading;
            return Scaffold(
              backgroundColor: theme.context
                  .of(context)
                  .scaffoldBackgroundColor,
              body: Stack(
                children: [
                  SafeArea(
                    child: SingleChildScrollView(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.18,
                                ),
                                Image.asset(
                                  "assets/images/auth/icon_name.png",
                                  width: 110,
                                  height: 110,
                                  // colorFilter: const ColorFilter.mode(
                                  //   theme.context.of(context).primaryColor,
                                  //   BlendMode.srcIn,
                                  // ),
                                ),
                                SizedBox(height: 32),
                                Text(
                                  "You’re all set to Play!",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.5,
                                    height: 1.97,
                                    fontFamily: GoogleFonts.inter().fontFamily,
                                    color: theme.context
                                        .of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.color,
                                  ),
                                ),
                                SizedBox(height: 12),
                                SizedBox(
                                  width: 293,
                                  child: Text(
                                    "Lorem Ipsum has been the industry's standard dummy text ever since the 1500s",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontFamily:
                                          GoogleFonts.inter().fontFamily,
                                      fontWeight: FontWeight.w500,
                                      height: 1.43,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 48),
                                _buildNameTextField(context),
                                SizedBox(height: 40),
                                _buildSaveButton(context, isLoading),
                                SizedBox(height: 40),
                              ],
                            ),
                          ),
                        ),
                      ),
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
            );
          },
        ),
      ),
    );
  }

  Widget _buildNameTextField(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: ColorScheme.dark(
          primary: theme.context.of(context).primaryColor,
        ),
      ),
      child: TextField(
        controller: nameController,
        style: TextStyle(
          color: theme.context.of(context).textTheme.bodyLarge?.color,
          fontSize: 16,
          height: 1.43,
        ),
        decoration: InputDecoration(
          counterText: "",
          labelText: "Enter Your Name",
          labelStyle: TextStyle(
            color: theme.context.of(context).textTheme.bodyLarge?.color,
            height: 1.43,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 20,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: theme.context.of(context).focusColor,
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: theme.context.of(context).primaryColor,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton(BuildContext context, bool isLoading) {
    return GestureDetector(
      onTap: isLoading ? null : () => _onSavePressed(context),
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              theme.context.of(context).primaryColor,
              theme.context.of(context).primaryColor.withOpacity(0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(9.58),
        ),
        alignment: Alignment.center,
        child: Text(
          "Save Name",
          textAlign: TextAlign.center,
          style: GoogleFonts.roboto(
            color: Colors.white,
            fontSize: 16.77,
            fontWeight: FontWeight.w600,
            height: 1.43,
          ),
        ),
      ),
    );
  }
}
