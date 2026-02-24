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
      backgroundColor: AppTheme.primaryDark,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            backgroundColor: AppTheme.primaryDark,
            title: Text('Trips', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          ),
          SliverToBoxAdapter(
            child: _buildSummaryCard(trips),
          ),
          if (activeTrips.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Text('Active & Upcoming', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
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
                child: Text('Past Trips', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textMuted)),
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
        backgroundColor: AppTheme.accentPurple,
        icon: Icon(Icons.add_rounded, color: Colors.white),
        label: Text('New Trip', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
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
        border: Border.all(color: AppTheme.dividerColor),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: Offset(0, 4)),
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
                  Text('Total Trip Spending', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                  SizedBox(height: 4),
                  Text(
                    NumberFormat.currency(symbol: '₹', decimalDigits: 0).format(totalSpent),
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.flight_takeoff_rounded, color: AppTheme.accentPurple),
              ),
            ],
          ),
          SizedBox(height: 20),
          Row(
            children: [
              _buildStatBadge(Icons.explore, '$activeCount Active', AppTheme.accentBlue),
              SizedBox(width: 12),
              _buildStatBadge(Icons.map, '${trips.length} Total', AppTheme.accentPink),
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
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.dividerColor),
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
                          color: isPast ? AppTheme.textMuted : AppTheme.textPrimary,
                          decoration: isPast ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      if (trip.destination != null) ...[
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.location_on, size: 12, color: AppTheme.textMuted),
                            SizedBox(width: 4),
                            Text(trip.destination!, style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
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
                    style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
                  ),
                  Text(
                    'Budget: ${NumberFormat.simpleCurrency(name: 'INR', decimalDigits: 0).format(trip.budget)}',
                    style: TextStyle(fontSize: 13, color: AppTheme.textPrimary),
                  ),
                ],
              ),
              SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AppTheme.surfaceDark,
                  valueColor: AlwaysStoppedAnimation(
                    progress > 0.9 ? AppTheme.accentRed : AppTheme.accentPurple,
                  ),
                  minHeight: 6,
                ),
              ),
            ] else
              Text(
                'Spent: ${NumberFormat.simpleCurrency(name: 'INR', decimalDigits: 0).format(trip.totalSpent)}',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.accentPurple),
              ),
            
            if (trip.startDate != null) ...[
              SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 12, color: AppTheme.textMuted),
                  SizedBox(width: 6),
                  Text(
                    '${DateFormat('MMM d').format(trip.startDate!)}${trip.endDate != null ? ' - ${DateFormat('MMM d').format(trip.endDate!)}' : ''}',
                    style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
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
      case 'active': color = AppTheme.accentGreen; break;
      case 'completed': color = AppTheme.textMuted; break;
      default: color = AppTheme.accentBlue;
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
