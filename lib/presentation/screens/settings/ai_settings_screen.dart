import 'package:flutter/material.dart';
import 'package:life_ledger/core/theme/text_tokens.dart';
import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:life_ledger/core/theme/spacing.dart';
import 'package:life_ledger/core/components/glass_card.dart';
import 'package:life_ledger/core/components/premium_button.dart';
import 'package:life_ledger/core/services/secure_storage_service.dart';
import 'package:life_ledger/core/services/ai_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'package:life_ledger/core/utils/app_state.dart';
import 'package:life_ledger/domain/entities/entities.dart';

class AISettingsScreen extends StatefulWidget {
  const AISettingsScreen({super.key});

  @override
  State<AISettingsScreen> createState() => _AISettingsScreenState();
}

class _AISettingsScreenState extends State<AISettingsScreen> {
  final _apiKeyController = TextEditingController();
  final _apiLimitController = TextEditingController(text: '1500');
  bool _isLoading = false;
  bool _isObscured = true;
  String? _savedKey;
  String _selectedModel = 'gemini-1.5-flash';
  int _apiCallsToday = 0;
  int _apiLimit = 1500;

  // Dynamic models handled by AppState

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final key = await SecureStorageService.instance.getApiKey();
    final model = await SecureStorageService.instance.getModel();
    final calls = await SecureStorageService.instance.getApiCallCount();
    final limit = await SecureStorageService.instance.getApiLimit();
    
    setState(() {
      if (key != null && key.isNotEmpty) {
        _savedKey = key;
        _apiKeyController.text = key;
      }
      if (model != null && model.isNotEmpty) {
        _selectedModel = model;
      }
      _apiCallsToday = calls;
      _apiLimit = limit;
      _apiLimitController.text = limit.toString();
    });
  }

  Future<void> _saveApiKey() async {
    final key = _apiKeyController.text.trim();
    if (key.isEmpty) return;

    final limit = int.tryParse(_apiLimitController.text.trim()) ?? 1500;

    setState(() => _isLoading = true);

    try {
      await SecureStorageService.instance.saveApiKey(key);
      await SecureStorageService.instance.saveModel(_selectedModel);
      await SecureStorageService.instance.saveApiLimit(limit);
      
      // Re-initialize service with new key/model
      final aiService = AIService(); 
      await aiService.initialize();

      setState(() {
        _savedKey = key;
        _apiLimit = limit;
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('AI Settings updated successfully!'),
            backgroundColor: AnalysisColors.accentSecondary,
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(SpacingTokens.p4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving settings: $e'),
            backgroundColor: AnalysisColors.expense,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(SpacingTokens.p4),
          ),
        );
      }
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteApiKey() async {
    setState(() => _isLoading = true);
    await SecureStorageService.instance.deleteApiKey();
    setState(() {
      _savedKey = null;
      _apiKeyController.clear();
      _selectedModel = 'gemini-1.5-flash';
      _isLoading = false;
    });
  }

  Future<void> _launchGeminiConsole() async {
    final url = Uri.parse('https://aistudio.google.com/app/apikey');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  Future<void> _saveModelSelection(String modelName) async {
    setState(() => _selectedModel = modelName);
    await SecureStorageService.instance.saveModel(modelName);
    if (_savedKey != null) {
      final aiService = AIService();
      await aiService.initialize();
    }
  }

  void _showAddModelDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AnalysisColors.layer1,
        title: Text('Add Custom Model', style: TextTokens.textTheme.titleMedium),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: AnalysisColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'e.g. gemini-1.5-pro-vision',
            filled: true,
            fillColor: AnalysisColors.layer2,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.accentPrimary),
            onPressed: () async {
              final val = controller.text.trim();
              if (val.isNotEmpty) {
                await Provider.of<AppState>(context, listen: false).saveAIModel(name: val);
              }
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Add', style: TextStyle(color: AnalysisColors.textInverse)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteModel(BuildContext context, AppState appState, AIModel model) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AnalysisColors.layer1,
        title: Text('Delete Model?', style: TextTokens.textTheme.titleMedium),
        content: Text('Are you sure you want to remove ${model.name}?', style: TextTokens.textTheme.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              await appState.deleteAIModel(model.id);
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: AnalysisColors.expense)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('AI Configuration', style: TextTokens.textTheme.headlineMedium),
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AnalysisColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(SpacingTokens.p4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(SpacingTokens.p4),
                child: Column(
                  children: [
                    const Icon(Icons.auto_awesome, size: 48, color: AnalysisColors.accentPrimary),
                    const SizedBox(height: SpacingTokens.p4),
                    Text(
                      'Power up Life Ledger',
                      style: TextTokens.textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: SpacingTokens.p2),
                    Text(
                      'Enable intelligent features like Smart Entry, Spending Insights, and Auto-Categorization using Google Gemini.',
                      style: TextTokens.textTheme.bodyMedium?.copyWith(
                        color: AnalysisColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: SpacingTokens.p4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AnalysisColors.layer2,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.data_usage_rounded, size: 16, color: _apiCallsToday >= _apiLimit ? AnalysisColors.expense : AnalysisColors.accentPrimary),
                          const SizedBox(width: 8),
                          Text(
                            'API Limit Used: $_apiCallsToday / $_apiLimit (Custom Limit)',
                            style: TextTokens.textTheme.labelSmall?.copyWith(
                              color: _apiCallsToday >= _apiLimit ? AnalysisColors.expense : AnalysisColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: SpacingTokens.p6),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('AVAILABLE AI MODELS', style: TextTokens.textTheme.labelSmall),
                TextButton.icon(
                  onPressed: _showAddModelDialog,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add Model'),
                  style: TextButton.styleFrom(
                    foregroundColor: AnalysisColors.accentPrimary,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 0),
                    alignment: Alignment.centerRight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: SpacingTokens.p2),
            Consumer<AppState>(
              builder: (context, appState, child) {
                if (appState.aiModels.isEmpty) {
                   return const Text('No models available. Add one above.', style: TextStyle(color: AnalysisColors.textSecondary));
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: appState.aiModels.length,
                  itemBuilder: (context, index) {
                    final model = appState.aiModels[index];
                    final isSelected = model.name == _selectedModel;
                    
                    return Container(
                      margin: const EdgeInsets.only(bottom: SpacingTokens.p2),
                      decoration: BoxDecoration(
                        color: isSelected ? AnalysisColors.accentPrimary.withOpacity(0.1) : AnalysisColors.layer2,
                        borderRadius: BorderRadius.circular(SpacingTokens.r3),
                        border: Border.all(
                          color: isSelected ? AnalysisColors.accentPrimary : AnalysisColors.borderDefault,
                        ),
                      ),
                      child: ListTile(
                        leading: Icon(
                          isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                          color: isSelected ? AnalysisColors.accentPrimary : AnalysisColors.textSecondary,
                        ),
                        title: Text(
                          model.name,
                          style: TextTokens.textTheme.bodyMedium?.copyWith(
                            color: isSelected ? AnalysisColors.accentPrimary : AnalysisColors.textPrimary,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                        trailing: appState.aiModels.length > 1 ? IconButton(
                          icon: const Icon(Icons.delete_outline, color: AnalysisColors.expense, size: 20),
                          onPressed: () => _confirmDeleteModel(context, appState, model),
                        ) : null,
                        onTap: () => _saveModelSelection(model.name),
                      ),
                    );
                  },
                );
              },
            ),

            const SizedBox(height: SpacingTokens.p2),
            Text(
              'Select "flash" for faster responses or "pro" for higher intelligence. You can add your own model tags if supported by the gemini API.',
              style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textTertiary),
            ),

            const SizedBox(height: SpacingTokens.p4),
            
            Text('GEMINI API KEY', style: TextTokens.textTheme.labelSmall),
            const SizedBox(height: SpacingTokens.p2),
            
            TextField(
              controller: _apiKeyController,
              obscureText: _isObscured,
              style: const TextStyle(color: AnalysisColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Enter your API Key',
                filled: true,
                fillColor: AnalysisColors.layer2,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(SpacingTokens.r3),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isObscured ? Icons.visibility : Icons.visibility_off,
                    color: AnalysisColors.textSecondary,
                  ),
                  onPressed: () => setState(() => _isObscured = !_isObscured),
                ),
              ),
            ),
            
            const SizedBox(height: SpacingTokens.p4),

            Text('DAILY REQUEST LIMIT', style: TextTokens.textTheme.labelSmall),
            const SizedBox(height: SpacingTokens.p2),
            
            TextField(
              controller: _apiLimitController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AnalysisColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'e.g. 1500',
                filled: true,
                fillColor: AnalysisColors.layer2,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(SpacingTokens.r3),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: SpacingTokens.p4),
            
            if (_isLoading)
              const Center(child: CircularProgressIndicator(color: AnalysisColors.accentPrimary))
            else
              Row(
                children: [
                  Expanded(
                    child: PremiumButton(
                      label: _savedKey != null ? 'Update Settings' : 'Save Settings',
                      icon: Icons.save,
                      onTap: _saveApiKey,
                    ),
                  ),
                  if (_savedKey != null) ...[
                    const SizedBox(width: SpacingTokens.p3),
                    IconButton(
                      icon: const Icon(Icons.delete, color: AnalysisColors.expense),
                      onPressed: _deleteApiKey,
                      tooltip: 'Remove Key',
                    ),
                  ],
                ],
              ),
// ... remnants of previous logic sanitized below

             const SizedBox(height: SpacingTokens.p6),
             
             Center(
               child: TextButton(
                 onPressed: _launchGeminiConsole,
                 child: Text(
                   'Get a free Gemini API Key',
                   style: TextTokens.textTheme.bodyMedium?.copyWith(
                     color: AnalysisColors.accentSecondary,
                     decoration: TextDecoration.underline,
                   ),
                 ),
               ),
             ),
             
             const SizedBox(height: SpacingTokens.p4),
             if (_savedKey != null)
                Container(
                  padding: const EdgeInsets.all(SpacingTokens.p3),
                  decoration: BoxDecoration(
                    color: AnalysisColors.income.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(SpacingTokens.r3),
                    border: Border.all(color: AnalysisColors.income.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: AnalysisColors.income, size: 20),
                      const SizedBox(width: SpacingTokens.p3),
                      Expanded(
                        child: Text(
                          'AI Features are active', 
                          style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.income),
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
