import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../services/api_service.dart';

class ChatScreen extends StatefulWidget {
  final String matchName;
  final String matchBio;
  final String matchImageUrl;

  const ChatScreen({
    super.key,
    required this.matchName,
    required this.matchBio,
    required this.matchImageUrl,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<Map<String, dynamic>> _messages = [];
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isGeneratingIcebreaker = false;
  bool _isMatchTyping = false;

  @override
  void initState() {
    super.initState();
    // Add initial status message
    _messages.add({
      "sender": "status",
      "text": "Matched! Start the conversation using Aura's Icebreaker AI.",
      "time": DateTime.now(),
    });
  }

  Future<void> _triggerIcebreaker() async {
    setState(() {
      _isGeneratingIcebreaker = true;
    });

    final icebreakerText = await ApiService.generateIcebreaker(widget.matchName, widget.matchBio);

    if (mounted) {
      setState(() {
        _isGeneratingIcebreaker = false;
      });
      _sendUserMessage(icebreakerText);
    }
  }

  void _sendUserMessage(String text) {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add({
        "sender": "user",
        "text": text,
        "time": DateTime.now(),
      });
    });
    _scrollToBottom();

    // Trigger match response simulator
    _simulateMatchResponse(text);
  }

  Future<void> _simulateMatchResponse(String userMsgText) async {
    setState(() {
      _isMatchTyping = true;
    });

    // Simulate match reading and typing delay
    await Future.delayed(const Duration(seconds: 2));

    String reply = "";
    final msgLower = userMsgText.toLowerCase();

    if (msgLower.contains("neural") || msgLower.contains("techno") || msgLower.contains("network")) {
      reply = "Haha, that is by far the most creative opening line I've gotten! 🤖💻 I'd love to talk neural nets over a cup of coffee. What's your favorite techno sub-genre?";
    } else if (msgLower.contains("lens") || msgLower.contains("espresso") || msgLower.contains("photo")) {
      reply = "📸 Definitely a 50mm portrait lens for that beautiful depth! And I take my espresso double-shot, straight up. Shall we shoot a project together or grab coffee?";
    } else if (msgLower.contains("sushi") || msgLower.contains("climbing")) {
      reply = "🧗‍♀️ Why choose? We can scale a route at the climbing gym to build up a massive appetite, and then eat our weight in sushi! I'm free this Thursday, how about you?";
    } else if (msgLower.contains("signature dish") || msgLower.contains("cook") || msgLower.contains("dog")) {
      reply = "🐕 If I want to impress, it's definitely my slow-cooked Tuscan carbonara! Cooper (my golden retriever) is a harsh food critic, but he'll sit for a bite. You're invited!";
    } else {
      reply = "That sounds like a plan! 😊 I'd love to tell you more about it. What are you up to this weekend?";
    }

    if (mounted) {
      setState(() {
        _isMatchTyping = false;
        _messages.add({
          "sender": "match",
          "text": reply,
          "time": DateTime.now(),
        });
      });
      _scrollToBottom();
    }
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
              // Chat App Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  border: Border(
                    bottom: BorderSide(color: Colors.white.withOpacity(0.05)),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    ClipOval(
                      child: Image.network(
                        widget.matchImageUrl,
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.white12,
                            width: 40,
                            height: 40,
                            child: const Icon(Icons.person, color: Colors.white),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                widget.matchName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.verified, color: Color(0xFF00FF87), size: 16),
                            ],
                          ),
                          const Text(
                            "Vibe Match Status: 98%",
                            style: TextStyle(
                              color: Colors.white30,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // AI Icebreaker Trigger Banner (only if chat has just started)
              if (_messages.length <= 1)
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFFF2A54).withOpacity(0.15),
                          const Color(0xFF8E2DE2).withOpacity(0.15)
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFFF2A54).withOpacity(0.4),
                        width: 1.5,
                      ),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _isGeneratingIcebreaker ? null : _triggerIcebreaker,
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (_isGeneratingIcebreaker)
                                const SpinKitPulse(color: Color(0xFFFF2A54), size: 24)
                              else
                                const Icon(Icons.auto_awesome, color: Color(0xFFFF2A54), size: 20),
                              const SizedBox(width: 10),
                              Text(
                                _isGeneratingIcebreaker
                                    ? "Analyzing bio context..."
                                    : "Generate AI Icebreaker",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // Chat Thread
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final msg = _messages[index];
                    final sender = msg['sender'];

                    if (sender == 'status') {
                      return Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          margin: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.04),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            msg['text'],
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white38, fontSize: 12),
                          ),
                        ),
                      );
                    }

                    final isUser = sender == 'user';
                    return Align(
                      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.75,
                        ),
                        decoration: BoxDecoration(
                          color: isUser
                              ? const Color(0xFFFF2A54).withOpacity(0.85)
                              : Colors.white.withOpacity(0.07),
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(16),
                            topRight: const Radius.circular(16),
                            bottomLeft: isUser ? const Radius.circular(16) : const Radius.circular(0),
                            bottomRight: isUser ? const Radius.circular(0) : const Radius.circular(16),
                          ),
                          border: !isUser 
                              ? Border.all(color: Colors.white.withOpacity(0.08))
                              : null,
                        ),
                        child: Text(
                          msg['text'],
                          style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.3),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Typing status indicator
              if (_isMatchTyping)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    children: [
                      const SpinKitThreeBounce(color: Color(0xFF00FF87), size: 16),
                      const SizedBox(width: 8),
                      Text(
                        "${widget.matchName} is typing...",
                        style: const TextStyle(color: Colors.white30, fontSize: 12),
                      )
                    ],
                  ),
                ),

              // Chat Input Row
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black38,
                  border: Border(
                    top: BorderSide(color: Colors.white.withOpacity(0.05)),
                  ),
                ),
                child: Row(
                  children: [
                    // Inline icebreaker quick button if user wants to generate again
                    if (_messages.length > 1)
                      IconButton(
                        icon: const Icon(Icons.auto_awesome, color: Color(0xFFFF2A54)),
                        tooltip: "Re-generate Icebreaker",
                        onPressed: _isGeneratingIcebreaker ? null : _triggerIcebreaker,
                      ),
                    Expanded(
                      child: TextField(
                        controller: _inputController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: "Say something...",
                          hintStyle: const TextStyle(color: Colors.white24),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                        onSubmitted: (_) {
                          final text = _inputController.text;
                          _inputController.clear();
                          _sendUserMessage(text);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: const Color(0xFFFF2A54),
                      child: IconButton(
                        icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                        onPressed: () {
                          final text = _inputController.text;
                          _inputController.clear();
                          _sendUserMessage(text);
                        },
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
