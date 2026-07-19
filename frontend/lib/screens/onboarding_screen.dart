import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'feed_screen.dart';
import '../services/api_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final List<Map<String, dynamic>> _messages = [];
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  int _currentStep = 0;
  bool _isLoading = false;
  bool _isOnboardingCompleted = false;

  @override
  void initState() {
    super.initState();
    _fetchNextMessage();
  }

  Future<void> _fetchNextMessage({String? userInput}) async {
    setState(() {
      _isLoading = true;
    });

    // If there is user input, show it in the chat immediately
    if (userInput != null && userInput.trim().isNotEmpty) {
      _messages.add({
        "sender": "user",
        "text": userInput,
        "time": DateTime.now(),
      });
      _scrollToBottom();
    }

    // Call API
    final response = await ApiService.getOnboardingMessage(_currentStep, userInput);
    
    if (mounted) {
      setState(() {
        _currentStep = response['step'] ?? _currentStep;
        _isOnboardingCompleted = response['is_completed'] ?? false;
        _isLoading = false;
        
        _messages.add({
          "sender": "ai",
          "text": response['message'] ?? "I'm having some trouble connecting. Can you say that again?",
          "time": DateTime.now(),
        });
      });
      _scrollToBottom();
    }
  }

  void _sendMessage() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    _inputController.clear();
    _fetchNextMessage(userInput: text);
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // 5 steps total for onboarding progress bar
    double progress = _currentStep / 5.0;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D0614), Color(0xFF1B0B2E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header & Progress Info
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  border: Border(
                    bottom: BorderSide(color: Colors.white.withOpacity(0.05)),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: const Color(0xFFFF2A54).withOpacity(0.2),
                          child: const Icon(
                            Icons.psychology_outlined,
                            color: Color(0xFFFF2A54),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Aura Matchmaker AI",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              "Online • Calibrating Preferences",
                              style: TextStyle(
                                color: Color(0xFF00FF87),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.white12,
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFF2A54)),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),

              // Chat Messages
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final msg = _messages[index];
                    final isAi = msg['sender'] == 'ai';
                    return Align(
                      alignment: isAi ? Alignment.centerLeft : Alignment.centerRight,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.75,
                        ),
                        decoration: BoxDecoration(
                          color: isAi
                              ? Colors.white.withOpacity(0.07)
                              : const Color(0xFFFF2A54).withOpacity(0.85),
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(20),
                            topRight: const Radius.circular(20),
                            bottomLeft: isAi ? const Radius.circular(0) : const Radius.circular(20),
                            bottomRight: isAi ? const Radius.circular(20) : const Radius.circular(0),
                          ),
                          border: isAi 
                              ? Border.all(color: Colors.white.withOpacity(0.08))
                              : null,
                          boxShadow: isAi 
                              ? [] 
                              : [
                                  BoxShadow(
                                    color: const Color(0xFFFF2A54).withOpacity(0.2),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  )
                                ],
                        ),
                        child: Text(
                          msg['text'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Typing Loader
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SpinKitThreeBounce(
                        color: Color(0xFFFF2A54),
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        "Aura is typing...",
                        style: TextStyle(color: Colors.white30, fontSize: 13),
                      )
                    ],
                  ),
                ),

              // Footer: Chat Input or Completed Action Button
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black38,
                  border: Border(
                    top: BorderSide(color: Colors.white.withOpacity(0.05)),
                  ),
                ),
                child: _isOnboardingCompleted
                    ? Container(
                        width: double.infinity,
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF2A54), Color(0xFF8E2DE2)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(builder: (context) => const FeedScreen()),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Reveal My Match Feed",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, color: Colors.white),
                            ],
                          ),
                        ),
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _inputController,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: "Type your answer...",
                                hintStyle: const TextStyle(color: Colors.white24),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.06),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: const BorderSide(color: Color(0xFFFF2A54)),
                                ),
                              ),
                              onSubmitted: (_) => _sendMessage(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: const Color(0xFFFF2A54),
                            child: IconButton(
                              onPressed: _sendMessage,
                              icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
