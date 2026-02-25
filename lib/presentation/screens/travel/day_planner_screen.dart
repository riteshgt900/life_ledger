import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class DayPlannerScreen extends StatefulWidget {
  final Trip trip;
  const DayPlannerScreen({super.key, required this.trip});
  @override
  State<DayPlannerScreen> createState() => _DayPlannerScreenState();
}

class _DayPlannerScreenState extends State<DayPlannerScreen> {
  List<TripDay> _days = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final days = await context.read<AppState>().getTripDaysForTrip(widget.trip.id);
    if (mounted) setState(() { _days = days; _loading = false; });
  }

  void _showAddDay() {
    final planCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    DateTime selectedDate = DateTime.now();
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, ss) => AlertDialog(
      backgroundColor: AnalysisColors.layer1,
      title: Text('Add Day Entry', style: TextTokens.textTheme.titleLarge),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(contentPadding: EdgeInsets.zero,
          title: Text('Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}', style: TextStyle(color: AnalysisColors.textSecondary)),
          trailing: Icon(Icons.calendar_today_rounded, color: AnalysisColors.accentPrimary, size: 18),
          onTap: () async {
            final d = await showDatePicker(context: ctx, initialDate: selectedDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
            if (d != null) ss(() => selectedDate = d);
          }),
        TextField(controller: planCtrl, maxLines: 3, style: TextStyle(color: AnalysisColors.textPrimary),
          decoration: InputDecoration(labelText: 'Day Plan / Itinerary', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)))),
        const SizedBox(height: 10),
        TextField(controller: notesCtrl, style: TextStyle(color: AnalysisColors.textPrimary),
          decoration: InputDecoration(labelText: 'Notes (optional)', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)))),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.accentTertiary),
          onPressed: () async {
            if (planCtrl.text.trim().isEmpty) return;
            await context.read<AppState>().saveTripDay(TripDay(
              id: const Uuid().v4(), tripId: widget.trip.id, date: selectedDate,
              plan: planCtrl.text.trim(),
              notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
            ));
            Navigator.pop(ctx);
            await _load();
          },
          child: const Text('Save')),
      ],
    )));
  }

  Future<void> _delete(String id) async {
    await context.read<AppState>().deleteTripDay(id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.trip.name, style: TextTokens.textTheme.headlineSmall),
          Text('Day Planner — ${_days.length} days', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
        ]),
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context))),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AnalysisColors.accentTertiary, icon: const Icon(Icons.add), label: const Text('Add Day'),
        onPressed: _showAddDay),
      body: _loading ? const Center(child: CircularProgressIndicator()) :
        _days.isEmpty ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.event_note_rounded, size: 64, color: AnalysisColors.textTertiary),
          const SizedBox(height: 16), Text('No days planned yet', style: TextStyle(color: AnalysisColors.textSecondary)),
          const SizedBox(height: 8), Text('Add your day-by-day itinerary', style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 12)),
        ])) :
        ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          itemCount: _days.length, separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final d = _days[i];
            final weekday = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][d.date.weekday - 1];
            return GlassCard(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: AnalysisColors.accentTertiary.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                    child: Text('Day ${i+1} • $weekday ${d.date.day}/${d.date.month}',
                      style: TextStyle(color: AnalysisColors.accentTertiary, fontWeight: FontWeight.w600, fontSize: 12))),
                ]),
                IconButton(icon: Icon(Icons.delete_outline_rounded, color: AnalysisColors.expenseDim, size: 18), onPressed: () => _delete(d.id)),
              ]),
              const SizedBox(height: 8),
              Text(d.plan ?? '', style: TextTokens.textTheme.bodyMedium?.copyWith(height: 1.5)),
              if (d.notes != null) ...[
                const SizedBox(height: 6),
                Text('📝 ${d.notes}', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textTertiary)),
              ],
            ]));
          },
        ),
    );
  }
}
