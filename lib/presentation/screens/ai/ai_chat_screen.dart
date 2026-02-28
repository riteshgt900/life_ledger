import 'package:life_ledger/core/theme/color_tokens.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:life_ledger/core/theme/text_tokens.dart';
import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:life_ledger/core/theme/spacing.dart';
import 'package:life_ledger/core/services/ai_service.dart';
import 'package:life_ledger/core/services/permission_service.dart';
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
  final stt.SpeechToText _speech = stt.SpeechToText();
  
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;
  bool _isListening = false;
  XFile? _selectedImage;

  Future<void> _pickImage() async {
    if (!await PermissionService.requestGallery(context)) return;
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _selectedImage = image);
    }
  }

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
    
    if (_isListening) {
      setState(() => _isListening = false);
      _speech.stop();
    }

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

      // Get context from state (categories & user snapshot)
      final state = Provider.of<AppState>(context, listen: false);
      final categories = CategoryConstants.defaultCategories.map((e) => e.fullPath).toList();
      final userContext = await state.extractFinancialContext();
      
      String responseJson;
      if (_selectedImage != null) {
         final bytes = await _selectedImage!.readAsBytes();
         final mime = _selectedImage!.mimeType ?? 'image/jpeg';
         responseJson = await _aiService.parseReceipt(bytes, mime, text, DateTime.now().toIso8601String(), categories, userContext);
         _selectedImage = null; // clear after sending
      } else {
         responseJson = await _aiService.parseEntryWithContext(text, DateTime.now().toIso8601String(), categories, userContext);
      }
      
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add(ChatMessage(
            text: "Based on your input and current financial context, here is my analysis:",
            isUser: false,
            payload: responseJson,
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

  void _listen() async {
    if (!_isListening) {
      // Request microphone permission before starting
      if (!await PermissionService.requestMicrophone(context)) return;
      bool available = await _speech.initialize(
        onStatus: (val) {
          if (val == 'done' || val == 'notListening') {
            if (mounted) setState(() => _isListening = false);
          }
        },
        onError: (val) {
          if (mounted) setState(() => _isListening = false);
        },
      );
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (val) {
             if (mounted) {
               setState(() {
                 _controller.text = val.recognizedWords;
               });
             }
          },
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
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
          icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.all(SpacingTokens.p4),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return Padding(
                  padding: EdgeInsets.only(bottom: SpacingTokens.p4),
                  child: _buildMessageBubble(msg),
                );
              },
            ),
          ),
          if (_isTyping)
            Padding(
              padding: EdgeInsets.only(left: 16, bottom: 8),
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
      AIParsedResponse? parsed;
      try {
        parsed = AIParsedResponse.fromJson(msg.payload!);
      } catch (e) {
        // Fallback for conversational plain-text or broken JSON
      }

      if (parsed != null) {
        return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AnalysisColors.layer2,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AnalysisColors.accentPrimary.withOpacity(0.3)),
              ),
              child: Text(msg.text, style: TextTokens.textTheme.bodyMedium),
            ),
          ),
          SizedBox(height: 8),
          
          if (parsed.events.isEmpty)
            Padding(
               padding: EdgeInsets.only(left: 4),
               child: Text("I couldn't identify any clear transactions.", style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.expense)),
            )
          else
            ...parsed.events.map((event) => Padding(
              padding: EdgeInsets.only(bottom: 8.0),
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
              padding: EdgeInsets.all(8.0),
              child: Row(
                children: [
                   Icon(Icons.lightbulb_outline, size: 16, color: AnalysisColors.accentTertiary),
                   SizedBox(width: 8),
                   Expanded(
                     child: Text(parsed.insight!, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.accentTertiary)),
                   ),
                 ],
               ),
             ),
        ],
      );
      } else {
        // Fallback bubble if JSON failed to parse
        return Align(
          alignment: Alignment.centerLeft,
          child: Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AnalysisColors.layer2,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomLeft: Radius.zero,
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Text(msg.payload ?? msg.text, style: TextTokens.textTheme.bodyMedium),
          ),
        );
      }
    }

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUser ? AnalysisColors.accentPrimary.withOpacity(0.2) : AnalysisColors.layer2,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: isUser ? Radius.circular(16) : Radius.zero,
            bottomRight: isUser ? Radius.zero : Radius.circular(16),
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
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AnalysisColors.layer1,
        border: Border(top: BorderSide(color: AnalysisColors.borderDefault)),
      ),
      child: Column(
        children: [
          if (_selectedImage != null)
            Padding(
              padding: EdgeInsets.only(bottom: 8.0),
              child: Row(
                children: [
                  Stack(
                    alignment: Alignment.topRight,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(File(_selectedImage!.path), height: 60, width: 60, fit: BoxFit.cover),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _selectedImage = null),
                        child: Container(
                          decoration: BoxDecoration(color: AnalysisColors.layer0.withOpacity(0.54), shape: BoxShape.circle),
                          child: Icon(Icons.close, size: 16, color: AnalysisColors.textPrimary),
                        ),
                      )
                    ],
                  ),
                ],
              ),
            ),
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.add_photo_alternate_rounded, color: AnalysisColors.textSecondary),
                onPressed: _pickImage,
              ),
              Expanded(
                child: TextField(
                  controller: _controller,
                  onChanged: (val) => setState((){}),
                  style: TextStyle(color: AnalysisColors.textPrimary),
                  minLines: 1,
                  maxLines: 5,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    hintText: _isListening ? 'Listening...' : 'Type a transaction or ask advice...',
                    filled: true,
                    fillColor: AnalysisColors.layer2,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  ),
                  onSubmitted: _handleSubmitted,
                ),
              ),
              SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isListening ? AnalysisColors.expense : AnalysisColors.accentPrimary,
                ),
                child: IconButton(
                  icon: Icon(
                    _controller.text.trim().isEmpty ? (_isListening ? Icons.mic : Icons.mic_none) : Icons.send_rounded, 
                    color: AnalysisColors.textInverse
                  ),
                  onPressed: () {
                    if (_controller.text.trim().isEmpty) {
                      _listen();
                    } else {
                      _handleSubmitted(_controller.text);
                    }
                  }
                ),
              ),
            ],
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
