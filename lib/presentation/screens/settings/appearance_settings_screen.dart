import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:life_ledger/core/theme/text_tokens.dart';
import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:life_ledger/core/theme/spacing.dart';
import 'package:life_ledger/core/components/glass_card.dart';
import 'package:life_ledger/core/utils/app_state.dart';

class AppearanceSettingsScreen extends StatelessWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Appearance', style: TextTokens.textTheme.headlineMedium),
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(SpacingTokens.p4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('THEME PRESETS', style: TextTokens.textTheme.labelSmall),
                SizedBox(height: SpacingTokens.p2),
                
                _buildThemeCard(
                  context: context,
                  presetKey: 'midnight',
                  title: 'Midnight Blue',
                  description: 'The classic Life Ledger deep dark experience.',
                  primaryColor: Color(0xFF4F8EF7),
                  secondaryColor: Color(0xFF13171F),
                  isSelected: appState.currentThemePreset == 'midnight',
                  onTap: () => appState.setThemePreset('midnight'),
                ),
                
                _buildThemeCard(
                  context: context,
                  presetKey: 'cyberpunk',
                  title: 'Cyberpunk',
                  description: 'High-contrast neon purples and hot pinks.',
                  primaryColor: Color(0xFFFF007F),
                  secondaryColor: Color(0xFF1F0042),
                  isSelected: appState.currentThemePreset == 'cyberpunk',
                  onTap: () => appState.setThemePreset('cyberpunk'),
                ),

                _buildThemeCard(
                  context: context,
                  presetKey: 'forest',
                  title: 'Midnight Forest',
                  description: 'Calm earthy greens overlaying a dark canopy.',
                  primaryColor: Color(0xFF4CAF50),
                  secondaryColor: Color(0xFF14241B),
                  isSelected: appState.currentThemePreset == 'forest',
                  onTap: () => appState.setThemePreset('forest'),
                ),
                
                _buildThemeCard(
                  context: context,
                  presetKey: 'sunrise',
                  title: 'Burnt Sunrise',
                  description: 'Warm, deep mahogany backed by fiery oranges.',
                  primaryColor: Color(0xFFFF6D00),
                  secondaryColor: Color(0xFF30151C),
                  isSelected: appState.currentThemePreset == 'sunrise',
                  onTap: () => appState.setThemePreset('sunrise'),
                ),

                _buildThemeCard(
                  context: context,
                  presetKey: 'ocean',
                  title: 'Deep Ocean',
                  description: 'Cool aquatic blues with bright cyan streaks.',
                  primaryColor: Color(0xFF00E5FF),
                  secondaryColor: Color(0xFF112236),
                  isSelected: appState.currentThemePreset == 'ocean',
                  onTap: () => appState.setThemePreset('ocean'),
                ),

                _buildThemeCard(
                  context: context,
                  presetKey: 'royal',
                  title: 'Royal Amethyst',
                  description: 'Rich dark purples with brilliant gold highlights.',
                  primaryColor: Color(0xFFFFD700),
                  secondaryColor: Color(0xFF261036),
                  isSelected: appState.currentThemePreset == 'royal',
                  onTap: () => appState.setThemePreset('royal'),
                ),

                SizedBox(height: SpacingTokens.p6),
                
                // Custom Theme Entry Point
                _buildThemeCard(
                  context: context,
                  presetKey: 'custom',
                  title: 'Custom Recipe',
                  description: 'Build your own fully dynamic color engine.',
                  primaryColor: Colors.grey,
                  secondaryColor: AnalysisColors.layer1,
                  isSelected: appState.currentThemePreset == 'custom',
                  onTap: () {
                    if (appState.currentThemePreset != 'custom') {
                      // Navigate to the editor directly if not already selected
                      Navigator.pushNamed(context, '/custom_theme');
                    } else {
                      // Open editor directly
                      Navigator.pushNamed(context, '/custom_theme');
                    }
                  },
                  isCustom: true,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildThemeCard({
    required BuildContext context,
    required String presetKey,
    required String title,
    required String description,
    required Color primaryColor,
    required Color secondaryColor,
    required bool isSelected,
    required VoidCallback onTap,
    bool isCustom = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        margin: EdgeInsets.only(bottom: SpacingTokens.p3),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor.withOpacity(0.1) : AnalysisColors.layer2,
          borderRadius: BorderRadius.circular(SpacingTokens.r3),
          border: Border.all(
            color: isSelected ? primaryColor : AnalysisColors.borderDefault,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Color preview swatch
              Container(
                width: 64,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primaryColor, secondaryColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(SpacingTokens.r3 - 1),
                    bottomLeft: Radius.circular(SpacingTokens.r3 - 1),
                  ),
                ),
                child: isCustom 
                    ? Center(child: Icon(Icons.tune_rounded, color: Colors.white, size: 28))
                    : isSelected 
                      ? Center(child: Icon(Icons.check_circle, color: Colors.white, size: 28))
                      : null,
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(SpacingTokens.p4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title, 
                        style: TextTokens.textTheme.titleMedium?.copyWith(
                          color: isSelected ? primaryColor : AnalysisColors.textPrimary,
                        )
                      ),
                      SizedBox(height: 4),
                      Text(
                        description,
                        style: TextTokens.textTheme.bodySmall?.copyWith(
                          color: AnalysisColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
