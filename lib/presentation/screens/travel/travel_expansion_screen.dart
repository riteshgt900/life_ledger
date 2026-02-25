import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';
import 'packing_list_screen.dart';
import 'forex_tracker_screen.dart';
import 'day_planner_screen.dart';

class TravelExpansionScreen extends StatelessWidget {
  const TravelExpansionScreen({super.key});

  void _nav(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  void _selectTrip(BuildContext context, List<Trip> trips, String feature) {
    if (trips.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('Create a Trip first in the Trips screen'), backgroundColor: AnalysisColors.layer2),
      );
      return;
    }
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: AnalysisColors.layer1,
      title: Text('Select Trip for $feature', style: TextTokens.textTheme.titleLarge),
      content: SizedBox(width: double.maxFinite, child: ListView.builder(
        shrinkWrap: true,
        itemCount: trips.length,
        itemBuilder: (_, i) {
          final trip = trips[i];
          return ListTile(
            leading: Icon(Icons.flight_takeoff_rounded, color: AnalysisColors.accentPrimary, size: 20),
            title: Text(trip.name, style: TextStyle(color: AnalysisColors.textPrimary)),
            subtitle: Text(trip.destination ?? '', style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 12)),
            onTap: () {
              Navigator.pop(ctx);
              if (feature == 'Packing') _nav(context, PackingListScreen(trip: trip));
              if (feature == 'Planner') _nav(context, DayPlannerScreen(trip: trip));
            },
          );
        },
      )),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Travel+', style: TextTokens.textTheme.headlineSmall),
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context)),
      ),
      body: Consumer<AppState>(builder: (ctx, state, _) {
        return ListView(
          padding: const EdgeInsets.all(SpacingTokens.p4),
          children: [
            Text('Travel Tools', style: TextTokens.textTheme.titleLarge),
            const SizedBox(height: SpacingTokens.p4),
            _tile(context, 'Packing Lists', 'Checklist synced to your trip', Icons.checklist_rounded, AnalysisColors.accentPrimary,
              () => _selectTrip(context, state.trips, 'Packing')),
            const SizedBox(height: SpacingTokens.p3),
            _tile(context, 'Forex Tracker', 'Track exchange rates per trip', Icons.currency_exchange_rounded, AnalysisColors.income,
              () => _nav(context, const ForexTrackerScreen())),
            const SizedBox(height: SpacingTokens.p3),
            _tile(context, 'Day Planner', 'Day-by-day itinerary per trip', Icons.event_note_rounded, AnalysisColors.accentTertiary,
              () => _selectTrip(context, state.trips, 'Planner')),
          ],
        );
      }),
    );
  }

  Widget _tile(BuildContext context, String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.all(SpacingTokens.p4),
        child: Row(children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: color, size: 26)),
          const SizedBox(width: SpacingTokens.p4),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextTokens.textTheme.titleMedium),
            const SizedBox(height: 2),
            Text(subtitle, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
          ])),
          Icon(Icons.chevron_right_rounded, color: AnalysisColors.textTertiary),
        ]),
      ),
    );
  }
}
