import 'package:flutter/material.dart';
import 'package:gb_lottery/src/app/app_theme.dart';
import 'package:gb_lottery/src/common/widgets/custom_success_snackbar.dart';

class BottomChangeAvatar extends StatefulWidget {
  const BottomChangeAvatar({super.key});

  @override
  State<BottomChangeAvatar> createState() => _BottomChangeAvatarState();
}

class _BottomChangeAvatarState extends State<BottomChangeAvatar> {
  final String userMale = "assets/images/myAccount/user_male.webp";
  final String userFemale = "assets/images/myAccount/user_female.webp";
  int selectedGender = 0;
  int selectedAvatar = 0;
  bool isLoading = false;

  final avatars = [
    "assets/images/myAccount/avatar_icons/a1.webp",
    "assets/images/myAccount/avatar_icons/a2.webp",
    "assets/images/myAccount/avatar_icons/a3.webp",
    "assets/images/myAccount/avatar_icons/a4.webp",
    "assets/images/myAccount/avatar_icons/a5.webp",
    "assets/images/myAccount/avatar_icons/a6.webp",
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          decoration: BoxDecoration(
            color: theme.context.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
          ),

          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// TITLE
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: theme.context.of(context).canvasColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Change Avatar",
                      style: TextStyle(
                        color: theme.context.of(context).textTheme.bodyLarge?.color,
                        fontSize: screenWidth * 0.045,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                /// PREVIEW AVATAR
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 3),
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      avatars[selectedAvatar],
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                /// GENDER
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "GENDER",
                    style: TextStyle(
                      color: theme.context.of(context).textTheme.bodySmall?.color,
                      fontSize: 12,
                      letterSpacing: 1,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    Expanded(child: _genderButton("Male", 0, userMale)),

                    const SizedBox(width: 8),

                    Expanded(child: _genderButton("Female", 1, userFemale)),
                  ],
                ),

                const SizedBox(height: 24),

                /// SELECT AVATAR
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "SELECT AVATAR",
                    style: TextStyle(
                      color: theme.context.of(context).textTheme.bodySmall?.color,
                      fontSize: 12,
                      letterSpacing: 1,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                /// AVATAR GRID
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: avatars.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 6,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                  ),
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedAvatar = index;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          border: selectedAvatar == index
                              ? Border.all(color: Colors.white, width: 2)
                              : null,
                          shape: BoxShape.circle,
                        ),
                        child: ClipOval(
                          child: Image.asset(avatars[index], fit: BoxFit.cover),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                /// UPDATE BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.context.of(context).primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),

                    onPressed: () async {
                      setState(() {
                        isLoading = true;
                      });

                      await Future.delayed(const Duration(seconds: 2));

                      setState(() {
                        isLoading = false;
                      });

                      if (!mounted) return;
                      Navigator.pop(context, avatars[selectedAvatar]);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.transparent,
                          elevation: 0,
                          behavior: SnackBarBehavior.floating,
                          // 1. Removed 'const' because 'message' and 'type' are dynamic
                          // 2. Used named parameters 'message:' and 'type:'
                          content: CustomSuccessSnackbar(
                            message: "Changed Avatar Successfully",
                            type: MessageType.success,
                          ),
                        ),
                      );
                    },

                    child: const Text(
                      "Update Avatar",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        /// LOADER
        if (isLoading)
          Container(
            color: Colors.black45,
            child: Center(
              child: CircularProgressIndicator(color: theme.context.of(context).primaryColor),
            ),
          ),
      ],
    );
  }

  Widget _genderButton(String text, int index, String iconPath) {
    final selected = selectedGender == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedGender = index;
        });
      },
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? theme.context.of(context).primaryColor : Colors.white10,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(iconPath, width: 16, height: 16),

            const SizedBox(width: 6),

            Text(
              text,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}