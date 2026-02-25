import 'package:life_ledger/core/theme/color_tokens.dart';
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
      backgroundColor: AnalysisColors.layer0,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AnalysisColors.layer0,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(trip.name, style: TextStyle(fontWeight: FontWeight.bold)),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AnalysisColors.accentPurple.withOpacity(0.4),
                      AnalysisColors.layer0,
                    ],
                  ),
                ),
                child: Center(
                  child: Icon(Icons.flight_takeoff, size: 80, color: AnalysisColors.textPrimary.withOpacity(0.1)),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.edit_rounded, size: 20),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => AddTripScreen(initialData: trip.toMap())),
                ),
              ),
              IconButton(
                icon: Icon(Icons.delete_outline_rounded, color: AnalysisColors.expense, size: 20),
                onPressed: () => _showDeleteConfirmation(context, state, trip.id),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBudgetCard(trip),
                  SizedBox(height: 20),
                  Text('Expenses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AnalysisColors.textPrimary)),
                ],
              ),
            ),
          ),
          if (_isLoading)
            SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
          else if (_events.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.receipt_long_outlined, size: 64, color: AnalysisColors.textTertiary.withOpacity(0.5)),
                    SizedBox(height: 16),
                    Text('No expenses yet', style: TextStyle(color: AnalysisColors.textTertiary)),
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
          SliverPadding(padding: EdgeInsets.only(bottom: 80)),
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
        backgroundColor: AnalysisColors.accentPurple,
        icon: Icon(Icons.add),
        label: Text('Add Expense'),
      ),
    );
  }

  Widget _buildBudgetCard(Trip trip) {
    final progress = (trip.budget != null && trip.budget! > 0) 
        ? (trip.totalSpent / trip.budget!).clamp(0.0, 1.0) 
        : 0.0;
    final remaining = (trip.budget != null) ? trip.budget! - trip.totalSpent : 0.0;

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AnalysisColors.layer2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AnalysisColors.divider),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text('Total Spent', style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 13)),
                   SizedBox(height: 4),
                   Text(
                     NumberFormat.simpleCurrency(name: 'INR', decimalDigits: 0).format(trip.totalSpent),
                     style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AnalysisColors.textPrimary),
                   ),
                ],
              ),
              if (trip.budget != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                     Text('Remaining', style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 13)),
                     SizedBox(height: 4),
                     Text(
                       NumberFormat.simpleCurrency(name: 'INR', decimalDigits: 0).format(remaining),
                       style: TextStyle(
                         fontSize: 18, 
                         fontWeight: FontWeight.w600, 
                         color: remaining < 0 ? AnalysisColors.expense : AnalysisColors.income
                       ),
                     ),
                  ],
                ),
            ],
          ),
          if (trip.budget != null) ...[
            SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: AnalysisColors.layer3,
                valueColor: AlwaysStoppedAnimation(
                  progress > 1.0 ? AnalysisColors.expense : 
                  progress > 0.8 ? AnalysisColors.catEntertainment : AnalysisColors.income
                ),
              ),
            ),
            SizedBox(height: 8),
            Text(
              '${(progress * 100).toInt()}% of budget used',
              style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEventItem(LifeEvent event) {
    final amount = event.financialDetail?.amount ?? 0;
    
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AnalysisColors.layer2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AnalysisColors.divider.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AnalysisColors.layer3,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _getCategoryIcon(event.category),
              color: AnalysisColors.accentPrimary,
              size: 22,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: TextStyle(fontWeight: FontWeight.w600, color: AnalysisColors.textPrimary)),
                Text(
                  DateFormat('MMM d, h:mm a').format(event.eventDateTime),
                  style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '-${NumberFormat.simpleCurrency(name: 'INR', decimalDigits: 0).format(amount)}',
            style: TextStyle(fontWeight: FontWeight.bold, color: AnalysisColors.expense),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food': return Icons.restaurant_rounded;
      case 'transport': return Icons.directions_car_rounded;
      case 'bills': return Icons.receipt_long_rounded;
      case 'shopping': return Icons.shopping_bag_rounded;
      case 'entertainment': return Icons.movie_rounded;
      case 'health': return Icons.local_hospital_rounded;
      case 'travel': return Icons.flight_rounded;
      default: return Icons.label_rounded;
    }
  }

  void _showDeleteConfirmation(BuildContext context, AppState state, String tripId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        alignment: Alignment.topCenter,
        backgroundColor: AnalysisColors.layer2,
        title: Text('Delete Trip?'),
        content: Text('This will remove the trip. Expenses linked to this trip will NOT be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              await state.deleteTrip(tripId);
              if (mounted) {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Exit detail screen
              }
            },
            child: Text('Delete', style: TextStyle(color: AnalysisColors.expense)),
          ),
        ],
      ),
    );
  }
}
