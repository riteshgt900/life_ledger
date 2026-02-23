import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:life_ledger/core/theme/text_tokens.dart';
import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:life_ledger/core/theme/spacing.dart';
import 'package:life_ledger/core/components/glass_card.dart';
import 'package:life_ledger/core/services/ai_service.dart';
import 'package:life_ledger/core/utils/app_state.dart';
import 'package:life_ledger/core/constants/category_constants.dart';
import 'package:life_ledger/domain/models/ai_parsed_response.dart';
import 'widgets/proposed_event_card.dart';

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final AIService _aiService = AIService();
  
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _checkApiKey();
    // Add initial greeting
    _messages.add(ChatMessage(
      text: "Hello! I'm your Life Ledger Assistant. I can help you record transactions, create categories, or analyze your spending. Try saying 'Paid 150 for coffee'.",
      isUser: false,
    ));
  }

  Future<void> _checkApiKey() async {
    await _aiService.initialize();
    if (mounted && !_aiService.isReady) {
      _messages.add(ChatMessage(
        text: "Please configure your Gemini API Key in Settings > Intelligence to enable AI features.",
        isUser: false,
        isError: true,
      ));
      setState(() {});
    }
  }

  Future<void> _handleSubmitted(String text) async {
    if (text.trim().isEmpty) return;
    
    _controller.clear();
    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _isTyping = true;
    });
    _scrollToBottom();

    try {
      if (!_aiService.isReady) {
        throw Exception("AI not configured");
      }

      // Get context from state (categories)
      final state = Provider.of<AppState>(context, listen: false);
      final categories = CategoryConstants.defaultCategories.map((e) => e.fullPath).toList();
      
      // We will refine this later to handle different intents (Entry vs Insight)
      // For now, assume Entry Parsing Intent
      final responseJson = await _aiService.parseEntry(text, DateTime.now().toIso8601String(), categories);
      
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add(ChatMessage(
            text: "I've analyzed that. Please confirm the details below:",
            isUser: false,
            payload: responseJson, // We will render a widget based on this
          ));
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add(ChatMessage(
            text: "Error: ${e.toString()}",
            isUser: false,
            isError: true,
          ));
        });
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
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
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('AI Assistant', style: TextTokens.textTheme.headlineMedium),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AnalysisColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(SpacingTokens.p4),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: SpacingTokens.p4),
                  child: _buildMessageBubble(msg),
                );
              },
            ),
          ),
          if (_isTyping)
            Padding(
              padding: const EdgeInsets.only(left: 16, bottom: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('AI is thinking...', style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textTertiary)),
              ),
            ),
          _buildInputArea(),
        ],
      ),
    );
  }


  Widget _buildMessageBubble(ChatMessage msg) {
    final isUser = msg.isUser;
    
    // If payload exists, render the "Confirmation Card"
    if (msg.payload != null) {
      final parsed = AIParsedResponse.fromJson(msg.payload!);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AnalysisColors.layer2,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AnalysisColors.accentPrimary.withOpacity(0.3)),
              ),
              child: Text(msg.text, style: TextTokens.textTheme.bodyMedium),
            ),
          ),
          const SizedBox(height: 8),
          
          if (parsed.events.isEmpty)
            Padding(
               padding: const EdgeInsets.only(left: 4),
               child: Text("I couldn't identify any clear transactions.", style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.expense)),
            )
          else
            ...parsed.events.map((event) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: ProposedEventCard(
                event: event,
                onSaved: () {
                   // Optional: Global snackbar or logging
                },
                onDiscard: () {
                  // In a real app, we might remove the card from the list or mark as discarded
                  setState(() {
                    // Logic to hide/remove could go here
                  });
                },
              ),
            )),
            
          if (parsed.insight != null && parsed.insight!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                   const Icon(Icons.lightbulb_outline, size: 16, color: AnalysisColors.accentTertiary),
                   const SizedBox(width: 8),
                   Expanded(
                     child: Text(parsed.insight!, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.accentTertiary)),
                   ),
                ],
              ),
            ),
        ],
      );
    }

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUser ? AnalysisColors.accentPrimary.withOpacity(0.2) : AnalysisColors.layer2,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
            bottomRight: isUser ? Radius.zero : const Radius.circular(16),
          ),
          border: Border.all(
            color: msg.isError 
                ? AnalysisColors.expense 
                : (isUser ? AnalysisColors.accentPrimary.withOpacity(0.5) : AnalysisColors.borderDefault),
          ),
        ),
        child: Text(
          msg.text,
          style: TextTokens.textTheme.bodyMedium?.copyWith(
            color: msg.isError ? AnalysisColors.expense : AnalysisColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AnalysisColors.layer1,
        border: Border(top: BorderSide(color: AnalysisColors.borderDefault)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              style: const TextStyle(color: AnalysisColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Type a transaction...',
                filled: true,
                fillColor: AnalysisColors.layer2,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              onSubmitted: _handleSubmitted,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AnalysisColors.accentPrimary,
            ),
            child: IconButton(
              icon: const Icon(Icons.send_rounded, color: AnalysisColors.textInverse),
              onPressed: () => _handleSubmitted(_controller.text),
            ),
          ),
        ],
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final bool isError;
  final String? payload; // JSON payload for structured data

  ChatMessage({
    required this.text,
    required this.isUser,
    this.isError = false,
    this.payload,
  });
}
