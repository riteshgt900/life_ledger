import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final TextEditingController _contentController = TextEditingController();
  String _entryType = 'Free'; // Free, Gratitude

  @override
  void dispose() {
    _contentController.dispose();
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
                    _buildEditorCard(),
                    const SizedBox(height: SpacingTokens.p6),
                    Text('Today\'s Journals', style: TextTokens.textTheme.titleMedium),
                    const SizedBox(height: SpacingTokens.p4),
                    _buildTodayJournals(),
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
          Text('Journal', style: TextTokens.textTheme.titleMedium),
        ],
      ),
    );
  }

  Widget _buildEditorCard() {
    return GlassCard(
      padding: const EdgeInsets.all(SpacingTokens.p5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FilterChip(
                label: const Text('Free Form'),
                selected: _entryType == 'Free',
                onSelected: (val) => setState(() => _entryType = 'Free'),
                selectedColor: AnalysisColors.income,
                checkmarkColor: AnalysisColors.textPrimary,
              ),
              const SizedBox(width: SpacingTokens.p3),
              FilterChip(
                label: const Text('Gratitude'),
                selected: _entryType == 'Gratitude',
                onSelected: (val) => setState(() => _entryType = 'Gratitude'),
                selectedColor: AnalysisColors.income,
                checkmarkColor: AnalysisColors.textPrimary,
              ),
            ],
          ),
          const SizedBox(height: SpacingTokens.p4),
          TextField(
            controller: _contentController,
            decoration: InputDecoration(
              hintText: _entryType == 'Gratitude' ? 'What are you grateful for today?' : 'Brain dump your thoughts...',
              filled: true,
              fillColor: AnalysisColors.layer1,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
            maxLines: 8,
            minLines: 4,
            style: TextTokens.textTheme.bodyMedium,
          ),
          const SizedBox(height: SpacingTokens.p4),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AnalysisColors.income,
                padding: const EdgeInsets.symmetric(vertical: SpacingTokens.p3),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _contentController.text.trim().isNotEmpty ? _saveEntry : null,
              child: Text('Save Entry', style: TextTokens.textTheme.labelLarge?.copyWith(color: Colors.white)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTodayJournals() {
    final entries = context.watch<AppState>().todayJournalEntries;
    if (entries.isEmpty) {
      return Center(child: Text('No entries today.', style: TextTokens.textTheme.bodyMedium?.copyWith(color: AnalysisColors.textSecondary)));
    }

    return Column(
      children: entries.map((e) {
         final timeStr = DateFormat('h:mm a').format(e.date);
         final isGratitude = e.entryType == 'Gratitude';
         
         return Padding(
           padding: const EdgeInsets.only(bottom: SpacingTokens.p3),
           child: GlassCard(
             padding: const EdgeInsets.all(SpacingTokens.p4),
             child: Column(
               crossAxisAlignment: CrossAxisAlignment.start,
               children: [
                 Row(
                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                   children: [
                     Row(
                       children: [
                         Icon(isGratitude ? Icons.volunteer_activism_rounded : Icons.history_edu_rounded, color: AnalysisColors.income, size: 20),
                         const SizedBox(width: SpacingTokens.p2),
                         Text(e.entryType, style: TextTokens.textTheme.labelMedium),
                       ],
                     ),
                     Text(timeStr, style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textTertiary)),
                   ],
                 ),
                 const SizedBox(height: SpacingTokens.p3),
                 Text(e.content, style: TextTokens.textTheme.bodyMedium),
                 const SizedBox(height: SpacingTokens.p2),
                 Align(
                   alignment: Alignment.centerRight,
                   child: IconButton(
                     padding: EdgeInsets.zero,
                     constraints: const BoxConstraints(),
                     icon: Icon(Icons.delete_outline, size: 20, color: AnalysisColors.expenseDim),
                     onPressed: () {
                        context.read<AppState>().deleteJournalEntry(e.id);
                     },
                   ),
                 )
               ],
             ),
           ),
         );
      }).toList(),
    );
  }

  void _saveEntry() {
    final now = DateTime.now();
    // Use selected date date, but current time
    final stateDate = context.read<AppState>().selectedDate;
    final logDate = DateTime(stateDate.year, stateDate.month, stateDate.day, now.hour, now.minute);

    final entry = JournalEntry(
      id: const Uuid().v4(),
      date: logDate,
      content: _contentController.text.trim(),
      entryType: _entryType,
    );

    context.read<AppState>().saveJournalEntry(entry);
    
    // clear memory
    setState(() {
      _contentController.clear();
      FocusScope.of(context).unfocus();
    });
  }
}
