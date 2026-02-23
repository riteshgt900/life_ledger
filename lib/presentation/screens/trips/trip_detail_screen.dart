import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_state.dart';
import '../../../domain/entities/entities.dart';
import 'add_trip_screen.dart';
import '../add_event/add_event_screen.dart';

class TripDetailScreen extends StatefulWidget {
  final Trip trip;

  const TripDetailScreen({super.key, required this.trip});

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  List<LifeEvent> _events = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    final state = Provider.of<AppState>(context, listen: false);
    final events = await state.getTripEvents(widget.trip.id);
    if (mounted) {
      setState(() {
        _events = events;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Re-fetch trip from state to get updates
    final state = Provider.of<AppState>(context);
    final trip = state.trips.firstWhere((t) => t.id == widget.trip.id, orElse: () => widget.trip);

    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppTheme.primaryDark,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(trip.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.accentPurple.withOpacity(0.4),
                      AppTheme.primaryDark,
                    ],
                  ),
                ),
                child: Center(
                  child: Icon(Icons.flight_takeoff, size: 80, color: Colors.white.withOpacity(0.1)),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_rounded, size: 20),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => AddTripScreen(initialData: trip.toMap())),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.accentRed, size: 20),
                onPressed: () => _showDeleteConfirmation(context, state, trip.id),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBudgetCard(trip),
                  const SizedBox(height: 20),
                  const Text('Expenses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
              ),
            ),
          ),
          if (_isLoading)
            const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
          else if (_events.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.receipt_long_outlined, size: 64, color: AppTheme.textMuted.withOpacity(0.5)),
                    const SizedBox(height: 16),
                    const Text('No expenses yet', style: TextStyle(color: AppTheme.textMuted)),
                  ],
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _buildEventItem(_events[index]),
                childCount: _events.length,
              ),
            ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
               // AddEventScreen needs to accept initial Trip ID
              builder: (_) => AddEventScreen(), // limiting scope for now, will pass tripId next
            ),
          );
          _loadEvents(); // Reload after return
        },
        backgroundColor: AppTheme.accentPurple,
        icon: const Icon(Icons.add),
        label: const Text('Add Expense'),
      ),
    );
  }

  Widget _buildBudgetCard(Trip trip) {
    final progress = (trip.budget != null && trip.budget! > 0) 
        ? (trip.totalSpent / trip.budget!).clamp(0.0, 1.0) 
        : 0.0;
    final remaining = (trip.budget != null) ? trip.budget! - trip.totalSpent : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const Text('Total Spent', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                   const SizedBox(height: 4),
                   Text(
                     NumberFormat.simpleCurrency(name: 'INR', decimalDigits: 0).format(trip.totalSpent),
                     style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                   ),
                ],
              ),
              if (trip.budget != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                     const Text('Remaining', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                     const SizedBox(height: 4),
                     Text(
                       NumberFormat.simpleCurrency(name: 'INR', decimalDigits: 0).format(remaining),
                       style: TextStyle(
                         fontSize: 18, 
                         fontWeight: FontWeight.w600, 
                         color: remaining < 0 ? AppTheme.accentRed : AppTheme.accentGreen
                       ),
                     ),
                  ],
                ),
            ],
          ),
          if (trip.budget != null) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: AppTheme.surfaceDark,
                valueColor: AlwaysStoppedAnimation(
                  progress > 1.0 ? AppTheme.accentRed : 
                  progress > 0.8 ? AppTheme.accentPink : AppTheme.accentGreen
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${(progress * 100).toInt()}% of budget used',
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEventItem(LifeEvent event) {
    final amount = event.financialDetail?.amount ?? 0;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.dividerColor.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.surfaceDark,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              _getCategoryEmoji(event.category),
              style: const TextStyle(fontSize: 20),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
                Text(
                  DateFormat('MMM d, h:mm a').format(event.eventDateTime),
                  style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '-${NumberFormat.simpleCurrency(name: 'INR', decimalDigits: 0).format(amount)}',
            style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.accentRed),
          ),
        ],
      ),
    );
  }

  String _getCategoryEmoji(String category) {
    switch (category.toLowerCase()) {
      case 'food': return '🍔';
      case 'transport': return '🚕';
      case 'bills': return '💡';
      case 'shopping': return '🛍️';
      case 'entertainment': return '🎬';
      case 'health': return '💊';
      case 'travel': return '✈️';
      default: return '📝';
    }
  }

  void _showDeleteConfirmation(BuildContext context, AppState state, String tripId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        title: const Text('Delete Trip?'),
        content: const Text('This will remove the trip. Expenses linked to this trip will NOT be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              await state.deleteTrip(tripId);
              if (mounted) {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Exit detail screen
              }
            },
            child: const Text('Delete', style: TextStyle(color: AppTheme.accentRed)),
          ),
        ],
      ),
    );
  }
}
