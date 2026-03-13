import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/material.dart';
import 'package:life_ledger/core/utils/formatting_utils.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/components/timeline_event_card.dart';
import '../../../core/utils/haptic_system.dart';
import '../../../core/enums/app_enums.dart';
import '../../../domain/entities/entities.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  String _searchQuery = '';
  // ... existing code ...
  String _filterType = 'All'; // All, Income, Expense
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<LifeEvent> _filterEvents(List<LifeEvent> allEvents) {
    return allEvents.where((event) {
      // 1. Filter by Type
      if (_filterType == 'Income' && event.eventType != EventType.income) return false;
      if (_filterType == 'Expense' && event.eventType != EventType.expense) return false;

      // 2. Filter by Search
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchesTitle = event.title.toLowerCase().contains(q);
        final matchesCat = event.category.toLowerCase().contains(q);
        final matchesNote = event.description?.toLowerCase().contains(q) ?? false;
        final matchesAmount = event.financialDetail?.amount.toString().contains(q) ?? false;
        if (!matchesTitle && !matchesCat && !matchesNote && !matchesAmount) return false;
      }

      return true;
    }).toList();
  }

  Map<DateTime, List<LifeEvent>> _groupEventsByMonth(List<LifeEvent> events) {
    final Map<DateTime, List<LifeEvent>> groups = {};
    for (var event in events) {
      final date = DateTime(event.eventDateTime.year, event.eventDateTime.month);
      if (groups[date] == null) groups[date] = [];
      groups[date]!.add(event);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final filteredEvents = _filterEvents(state.allEvents);
        final groupedEvents = _groupEventsByMonth(filteredEvents);
        final sortedKeys = groupedEvents.keys.toList()..sort((a, b) => b.compareTo(a));

        return Scaffold(
          backgroundColor: AnalysisColors.layer0,
          body: CustomScrollView(
            slivers: [
              _buildAppBar(),
              _buildFilterBar(),
              
              if (filteredEvents.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded, size: 48, color: AnalysisColors.textSecondary.withOpacity(0.5)),
                        SizedBox(height: SpacingTokens.p4),
                        Text('No transactions found', style: TextTokens.textTheme.bodyMedium?.copyWith(color: AnalysisColors.textSecondary)),
                      ],
                    ),
                  ),
                )
              else
                ...sortedKeys.map((monthDate) {
                  final monthEvents = groupedEvents[monthDate]!;
                  final monthTotal = monthEvents.fold(0.0, (sum, e) {
                      final amount = e.financialDetail?.amount ?? 0.0;
                      return e.financialDetail?.transactionType == TransactionType.debit ? sum - amount : sum + amount;
                  });

                  return SliverMainAxisGroup(
                    slivers: [
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _StickyHeaderDelegate(
                          minHeight: 40,
                          maxHeight: 40,
                          child: _buildMonthHeader(monthDate, monthTotal),
                        ),
                      ),
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final event = monthEvents[index];
                            return Animate(
                              child: TimelineEventCard(
                                event: event,
                                onTap: () {
                                  HapticSystem.lightTap();
                                  // Navigate to edit/detail
                                },
                                onDelete: () {
                                  HapticSystem.heavyDelete();
                                  state.deleteEvent(event.id);
                                },
                              ),
                            ).fadeIn(duration: 500.ms, delay: (index % 10 * 50).ms)
                             .slideY(begin: 0.1, end: 0, curve: Curves.easeOutQuad);
                          },
                          childCount: monthEvents.length,
                        ),
                      ),
                    ],
                  );
                }),
                
              SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      backgroundColor: AnalysisColors.layer0,
      floating: true,
      pinned: true,
      elevation: 0,
      expandedHeight: 120,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: EdgeInsets.zero,
        background: Padding(
          padding: EdgeInsets.only(top: 50, left: 16, right: 16, bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ledger', style: TextTokens.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
              SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) {
                    HapticSystem.lightTap();
                    setState(() => _searchQuery = v);
                  },
                  style: TextStyle(color: AnalysisColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Search transactions...',
                    hintStyle: TextStyle(color: AnalysisColors.textTertiary),
                    prefixIcon: Icon(Icons.search_rounded, color: AnalysisColors.textSecondary),
                    filled: true,
                    fillColor: AnalysisColors.layer2,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: EdgeInsets.symmetric(vertical: 0),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(0), 
        child: SizedBox(), // Space for bottom widget if needed
      ),
    );
  }
  
  Widget _buildFilterBar() {
    final filters = ['All', 'Income', 'Expense'];
    return SliverToBoxAdapter(
      child: Container(
        height: 50,
        margin: EdgeInsets.only(bottom: 8),
        child: ListView.separated(
          padding: EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: filters.length,
          separatorBuilder: (_, _) => SizedBox(width: 8),
          itemBuilder: (context, index) {
            final filter = filters[index];
            final isSelected = _filterType == filter;
            return ChoiceChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (_) {
                HapticSystem.lightTap();
                setState(() => _filterType = filter);
              },
              selectedColor: AnalysisColors.accentPrimary.withOpacity(0.2),
              backgroundColor: AnalysisColors.layer2,
              labelStyle: TextStyle(
                color: isSelected ? AnalysisColors.accentPrimary : AnalysisColors.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              side: BorderSide(
                color: isSelected ? AnalysisColors.accentPrimary : AnalysisColors.borderDefault,
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              showCheckmark: false,
            );
          },
        ),
      ),
    );
  }

  Widget _buildMonthHeader(DateTime date, double total) {
    return Container(
      color: AnalysisColors.layer0.withOpacity(0.95), // Glass-like background for stickiness
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            DateFormat('MMMM yyyy').format(date).toUpperCase(),
            style: TextTokens.textTheme.labelSmall?.copyWith(
              color: AnalysisColors.textTertiary,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            AppFormat.smartCurrency(total),
            style: TextTokens.amountS.copyWith(
              color: total >= 0 ? AnalysisColors.income : AnalysisColors.expense,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final Widget child;

  _StickyHeaderDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  @override
  double get maxExtent => maxHeight;

  @override
  double get minExtent => minHeight;

  @override
  bool shouldRebuild(_StickyHeaderDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}
