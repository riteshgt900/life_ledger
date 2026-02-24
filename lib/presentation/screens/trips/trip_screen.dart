import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_state.dart';
import '../../../domain/entities/entities.dart';
import 'add_trip_screen.dart';
import 'trip_detail_screen.dart';

class TripScreen extends StatelessWidget {
  const TripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    final trips = state.trips;
    final activeTrips = trips.where((t) => t.status != 'completed').toList();
    final pastTrips = trips.where((t) => t.status == 'completed').toList();

    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            backgroundColor: AnalysisColors.layer0,
            title: Text('Trips', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          ),
          SliverToBoxAdapter(
            child: _buildSummaryCard(trips),
          ),
          if (activeTrips.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Text('Active & Upcoming', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AnalysisColors.textPrimary)),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _buildTripCard(context, activeTrips[index]),
                childCount: activeTrips.length,
              ),
            ),
          ],
          if (pastTrips.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Text('Past Trips', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AnalysisColors.textTertiary)),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _buildTripCard(context, pastTrips[index], isPast: true),
                childCount: pastTrips.length,
              ),
            ),
          ],
          SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AddTripScreen())),
        backgroundColor: AnalysisColors.accentPurple,
        icon: Icon(Icons.add_rounded, color: AnalysisColors.layer0),
        label: Text('New Trip', style: TextStyle(color: AnalysisColors.layer0, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildSummaryCard(List<Trip> trips) {
    // Calculate total trip spending
    final totalSpent = trips.fold(0.0, (sum, t) => sum + t.totalSpent);
    final activeCount = trips.where((t) => t.status == 'active').length;

    return Container(
      margin: EdgeInsets.all(20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AnalysisColors.divider),
        boxShadow: [
          BoxShadow(color: AnalysisColors.layer0.withOpacity(0.5), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total Trip Spending', style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 13)),
                  SizedBox(height: 4),
                  Text(
                    NumberFormat.currency(symbol: 'â‚¹', decimalDigits: 0).format(totalSpent),
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AnalysisColors.textPrimary),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AnalysisColors.accentPurple.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.flight_takeoff_rounded, color: AnalysisColors.accentPurple),
              ),
            ],
          ),
          SizedBox(height: 20),
          Row(
            children: [
              _buildStatBadge(Icons.explore, '$activeCount Active', AnalysisColors.accentPrimary),
              SizedBox(width: 12),
              _buildStatBadge(Icons.map, '${trips.length} Total', AnalysisColors.catEntertainment),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatBadge(IconData icon, String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: color)),
        ],
      ),
    );
  }

  Widget _buildTripCard(BuildContext context, Trip trip, {bool isPast = false}) {
    final progress = (trip.budget != null && trip.budget! > 0) 
        ? (trip.totalSpent / trip.budget!).clamp(0.0, 1.0) 
        : 0.0;
    
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => TripDetailScreen(trip: trip))),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AnalysisColors.layer2,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AnalysisColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.name,
                        style: TextStyle(
                          fontSize: 18, 
                          fontWeight: FontWeight.w600,
                          color: isPast ? AnalysisColors.textTertiary : AnalysisColors.textPrimary,
                          decoration: isPast ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      if (trip.destination != null) ...[
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.location_on, size: 12, color: AnalysisColors.textTertiary),
                            SizedBox(width: 4),
                            Text(trip.destination!, style: TextStyle(fontSize: 12, color: AnalysisColors.textTertiary)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                _buildStatusChip(trip.status),
              ],
            ),
            SizedBox(height: 16),
            if (trip.budget != null) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Spent: ${NumberFormat.simpleCurrency(name: 'INR', decimalDigits: 0).format(trip.totalSpent)}',
                    style: TextStyle(fontSize: 13, color: AnalysisColors.textTertiary),
                  ),
                  Text(
                    'Budget: ${NumberFormat.simpleCurrency(name: 'INR', decimalDigits: 0).format(trip.budget)}',
                    style: TextStyle(fontSize: 13, color: AnalysisColors.textPrimary),
                  ),
                ],
              ),
              SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AnalysisColors.layer3,
                  valueColor: AlwaysStoppedAnimation(
                    progress > 0.9 ? AnalysisColors.expense : AnalysisColors.accentPurple,
                  ),
                  minHeight: 6,
                ),
              ),
            ] else
              Text(
                'Spent: ${NumberFormat.simpleCurrency(name: 'INR', decimalDigits: 0).format(trip.totalSpent)}',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AnalysisColors.accentPurple),
              ),
            
            if (trip.startDate != null) ...[
              SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 12, color: AnalysisColors.textTertiary),
                  SizedBox(width: 6),
                  Text(
                    '${DateFormat('MMM d').format(trip.startDate!)}${trip.endDate != null ? ' - ${DateFormat('MMM d').format(trip.endDate!)}' : ''}',
                    style: TextStyle(fontSize: 12, color: AnalysisColors.textTertiary),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'active': color = AnalysisColors.income; break;
      case 'completed': color = AnalysisColors.textTertiary; break;
      default: color = AnalysisColors.accentPrimary;
    }
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }
}
