import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class MoodCalendarScreen extends StatefulWidget {
  const MoodCalendarScreen({super.key});

  @override
  State<MoodCalendarScreen> createState() => _MoodCalendarScreenState();
}

class _MoodCalendarScreenState extends State<MoodCalendarScreen> {

  double _moodScore = 3.0;
  final TextEditingController _notesController = TextEditingController();

  final List<String> _emotions = ['Happy', 'Anxious', 'Stressed', 'Grateful', 'Tired', 'Focused', 'Sad'];
  final Set<String> _selectedEmotions = {};

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      body: SafeArea(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(SpacingTokens.p4),
                  children: [
                    _buildLogMoodCard(),
                    const SizedBox(height: SpacingTokens.p6),
                    Text('Today\'s Check-ins', style: TextTokens.textTheme.titleMedium),
                    const SizedBox(height: SpacingTokens.p4),
                    _buildTodayLogs(),
                  ],
                ),
              ),
            ],
          ),
        ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SpacingTokens.p2, vertical: SpacingTokens.p2),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
          Text('Mood & Energy', style: TextTokens.textTheme.titleMedium),
        ],
      ),
    );
  }

  Widget _buildLogMoodCard() {
    return GlassCard(
      padding: const EdgeInsets.all(SpacingTokens.p5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.mood_rounded, color: AnalysisColors.catFood),
              const SizedBox(width: SpacingTokens.p3),
              Text('How are you feeling?', style: TextTokens.textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: SpacingTokens.p6),
          
          Center(
             child: Icon(_getMoodIcon(_moodScore.toInt()), size: 48, color: AnalysisColors.catFood),
          ),
          const SizedBox(height: SpacingTokens.p2),
          Center(
             child: Text(_getMoodLabel(_moodScore.toInt()), style: TextTokens.textTheme.labelLarge),
          ),
          const SizedBox(height: SpacingTokens.p4),

          Slider(
            value: _moodScore,
            min: 1,
            max: 5,
            divisions: 4,
            activeColor: AnalysisColors.catFood,
            onChanged: (val) => setState(() => _moodScore = val),
          ),
          const SizedBox(height: SpacingTokens.p4),
          
          Text('Tags', style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.textSecondary)),
          const SizedBox(height: SpacingTokens.p2),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _emotions.map((tag) {
               final isSel = _selectedEmotions.contains(tag);
               return FilterChip(
                 label: Text(tag),
                 selected: isSel,
                 onSelected: (val) {
                   setState(() {
                     if (val) _selectedEmotions.add(tag);
                     else _selectedEmotions.remove(tag);
                   });
                 },
                 selectedColor: AnalysisColors.catFood.withOpacity(0.3),
                 checkmarkColor: AnalysisColors.textPrimary,
                 backgroundColor: AnalysisColors.layer1,
               );
            }).toList(),
          ),
          
          const SizedBox(height: SpacingTokens.p4),
          TextField(
            controller: _notesController,
            decoration: InputDecoration(
              hintText: 'Any notes? (Optional)',
              filled: true,
              fillColor: AnalysisColors.layer1,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
            maxLines: 2,
            style: TextTokens.textTheme.bodyMedium,
          ),

          const SizedBox(height: SpacingTokens.p5),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AnalysisColors.catFood,
                padding: const EdgeInsets.symmetric(vertical: SpacingTokens.p3),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _saveData,
              child: Text('Save Entry', style: TextTokens.textTheme.labelLarge?.copyWith(color: Colors.white)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTodayLogs() {
    final entries = context.watch<AppState>().todayMoodEntries;
    if (entries.isEmpty) {
      return Center(child: Text('No mood check-ins today.', style: TextTokens.textTheme.bodyMedium?.copyWith(color: AnalysisColors.textSecondary)));
    }

    return Column(
      children: entries.map((e) {
         return Padding(
           padding: const EdgeInsets.only(bottom: SpacingTokens.p3),
           child: GlassCard(
             padding: const EdgeInsets.all(SpacingTokens.p4),
             child: Row(
                children: [
                                    Icon(_getMoodIcon(e.moodScore), size: 32, color: AnalysisColors.catFood),
                  const SizedBox(width: SpacingTokens.p4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_getMoodLabel(e.moodScore), style: TextTokens.textTheme.titleMedium),
                        if (e.emotionTags != null && e.emotionTags!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(e.emotionTags!, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
                          ),
                        if (e.notes != null && e.notes!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(e.notes!, style: TextTokens.textTheme.bodyMedium),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: AnalysisColors.expenseDim),
                    onPressed: () {
                      context.read<AppState>().deleteMoodEntry(e.id);
                    },
                  )
                ],
             ),
           ),
         );
      }).toList(),
    );
  }

  void _saveData() {
    final now = context.read<AppState>().selectedDate;

    final entry = MoodEntry(
      id: const Uuid().v4(),
      date: now,
      moodScore: _moodScore.toInt(),
      emotionTags: _selectedEmotions.isNotEmpty ? _selectedEmotions.join(', ') : null,
      notes: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
    );

    context.read<AppState>().saveMoodEntry(entry);
    
    // reset form
    setState(() {
       _moodScore = 3.0;
       _selectedEmotions.clear();
       _notesController.clear();
    });
  }

  String _getMoodLabel(int score) {
    switch (score) {
      case 1: return 'Terrible';
      case 2: return 'Poor';
      case 3: return 'Okay';
      case 4: return 'Good';
      case 5: return 'Excellent';
      default: return 'Unknown';
    }
  }

  IconData _getMoodIcon(int score) {
    switch (score) {
      case 1: return Icons.sentiment_very_dissatisfied_rounded;
      case 2: return Icons.sentiment_dissatisfied_rounded;
      case 3: return Icons.sentiment_neutral_rounded;
      case 4: return Icons.sentiment_satisfied_rounded;
      case 5: return Icons.sentiment_very_satisfied_rounded;
      default: return Icons.sentiment_neutral_rounded;
    }
  }
}
