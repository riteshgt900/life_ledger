import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class SleepTrackerScreen extends StatefulWidget {
  const SleepTrackerScreen({super.key});

  @override
  State<SleepTrackerScreen> createState() => _SleepTrackerScreenState();
}

class _SleepTrackerScreenState extends State<SleepTrackerScreen> {
  TimeOfDay? _bedtime;
  TimeOfDay? _wakeTime;
  double _quality = 5.0;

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
                    _buildLogSleepCard(),
                    const SizedBox(height: SpacingTokens.p6),
                    Text('Today\'s Log', style: TextTokens.textTheme.titleMedium),
                    const SizedBox(height: SpacingTokens.p4),
                    _buildTodaySleep(),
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
          Text('Sleep Tracker', style: TextTokens.textTheme.titleMedium),
        ],
      ),
    );
  }

  Widget _buildLogSleepCard() {
    final state = context.watch<AppState>();
    final hasLogged = state.todaySleepLog != null;

    if (hasLogged) {
       return GlassCard(
         padding: const EdgeInsets.all(SpacingTokens.p6),
         child: Center(
           child: Column(
             children: [
               Icon(Icons.check_circle_rounded, color: AnalysisColors.income, size: 48),
               const SizedBox(height: SpacingTokens.p3),
               Text('Sleep Logged for Today', style: TextTokens.textTheme.titleMedium),
             ],
           ),
         ),
       );
    }

    return GlassCard(
      padding: const EdgeInsets.all(SpacingTokens.p5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bedtime_rounded, color: AnalysisColors.accentPrimary),
              const SizedBox(width: SpacingTokens.p3),
              Text('Log Last Night\'s Sleep', style: TextTokens.textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: SpacingTokens.p6),
          _buildTimePicker('Bedtime', _bedtime, (t) => setState(() => _bedtime = t)),
          const SizedBox(height: SpacingTokens.p4),
          _buildTimePicker('Wake Time', _wakeTime, (t) => setState(() => _wakeTime = t)),
          const SizedBox(height: SpacingTokens.p6),
          Text('Quality: ${_quality.toInt()}/10', style: TextTokens.textTheme.labelLarge),
          Slider(
            value: _quality,
            min: 1,
            max: 10,
            divisions: 9,
            activeColor: AnalysisColors.accentPrimary,
            onChanged: (val) => setState(() => _quality = val),
          ),
          const SizedBox(height: SpacingTokens.p4),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AnalysisColors.accentPrimary,
                padding: const EdgeInsets.symmetric(vertical: SpacingTokens.p3),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: (_bedtime != null && _wakeTime != null) ? _saveData : null,
              child: Text('Save Log', style: TextTokens.textTheme.labelLarge?.copyWith(color: Colors.white)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTimePicker(String label, TimeOfDay? time, Function(TimeOfDay) onSelect) {
    return GestureDetector(
      onTap: () async {
        final res = await showTimePicker(context: context, initialTime: time ?? TimeOfDay.now());
        if (res != null) onSelect(res);
      },
      child: Container(
        padding: const EdgeInsets.all(SpacingTokens.p4),
        decoration: BoxDecoration(
          color: AnalysisColors.layer1,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AnalysisColors.borderDefault),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextTokens.textTheme.labelLarge),
            Text(time?.format(context) ?? 'Select Time', style: TextTokens.textTheme.bodyMedium?.copyWith(
              color: time != null ? AnalysisColors.textPrimary : AnalysisColors.textTertiary,
              fontWeight: time != null ? FontWeight.bold : FontWeight.normal,
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildTodaySleep() {
    final sleep = context.watch<AppState>().todaySleepLog;
    if (sleep == null) {
      return Center(child: Text('No data for today.', style: TextTokens.textTheme.bodyMedium?.copyWith(color: AnalysisColors.textSecondary)));
    }

    final bed = TimeOfDay.fromDateTime(sleep.bedtime).format(context);
    final wake = TimeOfDay.fromDateTime(sleep.wakeTime).format(context);
    final duration = '${sleep.durationMins ~/ 60}h ${sleep.durationMins % 60}m';

    return GlassCard(
      padding: const EdgeInsets.all(SpacingTokens.p4),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Duration', style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.textSecondary)),
              Text(duration, style: TextTokens.textTheme.titleMedium),
            ],
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Bedtime', style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.textSecondary)),
              Text(bed, style: TextTokens.textTheme.bodyMedium),
            ],
          ),
          const SizedBox(height: SpacingTokens.p2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Wake Time', style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.textSecondary)),
              Text(wake, style: TextTokens.textTheme.bodyMedium),
            ],
          ),
          const SizedBox(height: SpacingTokens.p2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Quality', style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.textSecondary)),
              Row(
                children: [
                  Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                  const SizedBox(width: 4),
                  Text('${sleep.quality}/10', style: TextTokens.textTheme.bodyMedium),
                ],
              ),
            ],
          ),
          const SizedBox(height: SpacingTokens.p4),
          TextButton(
            onPressed: () {
               context.read<AppState>().deleteSleepLog(sleep.id);
            },
            child: Text('Delete Log', style: TextStyle(color: AnalysisColors.expense)),
          )
        ],
      ),
    );
  }

  void _saveData() {
    final now = context.read<AppState>().selectedDate;
    
    // Calculate naive duration
    DateTime bed = DateTime(now.year, now.month, now.day - 1, _bedtime!.hour, _bedtime!.minute);
    DateTime wake = DateTime(now.year, now.month, now.day, _wakeTime!.hour, _wakeTime!.minute);
    
    // Adjust if they slept past midnight
    if (wake.isBefore(bed)) {
      bed = bed.subtract(const Duration(days: 1));
    }

    final durationMins = wake.difference(bed).inMinutes;

    final log = SleepLog(
      id: const Uuid().v4(),
      date: now,
      bedtime: bed,
      wakeTime: wake,
      durationMins: durationMins,
      quality: _quality.toInt(),
    );

    context.read<AppState>().saveSleepLog(log);
  }
}
