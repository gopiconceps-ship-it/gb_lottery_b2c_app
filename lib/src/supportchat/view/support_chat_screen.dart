import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gb_lottery/src/common/models/supportchat_model.dart';
import 'package:gb_lottery/src/common/services/services_locator.dart';
import 'package:gb_lottery/src/common/widgets/default_top_navigation_bar.dart';
import 'package:gb_lottery/src/drawer_menu/view/drawer_menu.dart'
    show DrawerMenu;
import 'package:gb_lottery/src/supportchat/bloc/supportchat_bloc.dart';
import 'package:go_router/go_router.dart' show GoRouterHelper;
import 'package:gb_lottery/src/app/app_theme.dart';

class SupportChatScreen extends StatefulWidget {
  const SupportChatScreen({super.key});

  @override
  State<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends State<SupportChatScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _onSendMessage(BuildContext context) {
    final text = _messageController.text.trim();
    if (text.isNotEmpty) {
      context.read<SupportchatBloc>().add(SendMessage(message: text));
      _messageController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<SupportchatBloc>()..add(const LoadChatHistory()),
      child: SafeArea(
        child: BlocBuilder<SupportchatBloc, SupportchatState>(
          builder: (context, state) {
            final messages = state.messages;
            final isLoading = state.status == SupportchatStatus.loading;
            return Scaffold(
              key: _scaffoldKey,
               backgroundColor: theme.context.of(context).scaffoldBackgroundColor,
              drawer: const DrawerMenu(),
              appBar: DefaultTopNavigationBar(
                title: 'Support Chat',
                showwallet: true,
                onBackTap: () => context.pop(),
                actions: [],
              ),
              body: Stack(
                children: [
                  Column(
                    children: [
                      const SizedBox(height: 10),
                      const Text(
                        "Today",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Rahul ',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextSpan(
                              text: 'Joined the chat',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: messages.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 20),
                          itemBuilder: (context, index) {
                            return _buildChatBubble(messages[index]);
                          },
                        ),
                      ),
                      _buildMessageInput(context),
                    ],
                  ),
                  if (isLoading)
                    Container(
                      color: Colors.black.withOpacity(0.6),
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

  Widget _buildChatBubble(SupportchatModel msg) {
    bool isMe = msg.isMe;

    return Row(
      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isMe) ...[
          const CircleAvatar(
            radius: 14,
            backgroundColor: Colors.white,
            child: Text(
              "A",
              style: TextStyle(
                color: Colors.black,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        Container(
          width: 256,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: theme.context.of(context).cardColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                msg.text,
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.bottomRight,
                child: Text(
                  msg.time,
                  style: TextStyle(color: Colors.white, fontSize: 8),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMessageInput(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: theme.context.of(context).cardColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const SizedBox(width: 15),
            Expanded(
              child: TextField(
                controller: _messageController,
                style: TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: "Write Something...",
                  hintStyle: TextStyle(color: Colors.white38, fontSize: 14),
                  border: InputBorder.none,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.mic, color: Colors.white54),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: () => _onSendMessage(context),
            ),
          ],
        ),
      ),
    );
  }
}

