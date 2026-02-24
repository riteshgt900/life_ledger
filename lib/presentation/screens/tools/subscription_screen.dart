import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../infrastructure/database/app_database.dart';
import '../../../../core/theme/color_tokens.dart';
import '../../../../core/theme/text_tokens.dart';
import '../../../../core/components/glass_card.dart';
import 'add_subscription_screen.dart';

class SubscriptionScreen extends StatefulWidget {
  @override
  _SubscriptionScreenState createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  final AppDatabase _db = AppDatabase();
  List<Subscription> _subscriptions = [];
  bool _isLoading = true;

  double get _monthlyBurnRate {
    double total = 0;
    for (var sub in _subscriptions) {
      if (!sub.isActive) continue;
      if (sub.billingCycle == 'Daily') total += sub.amount * 30;
      else if (sub.billingCycle == 'Weekly') total += sub.amount * 4.33;
      else if (sub.billingCycle == 'Monthly') total += sub.amount;
      else if (sub.billingCycle == 'Yearly') total += sub.amount / 12;
    }
    return total;
  }

  @override
  void initState() {
    super.initState();
    _loadSubs();
  }

  Future<void> _loadSubs() async {
    final data = await _db.getSubscriptions();
    setState(() {
      _subscriptions = data.map((e) => Subscription.fromMap(e)).toList();
      _isLoading = false;
    });
  }

  Future<void> _deleteSub(String id) async {
    await _db.deleteSubscription(id);
    _loadSubs();
  }

  Future<void> _toggleSub(Subscription sub) async {
    final updated = Subscription(
      id: sub.id,
      name: sub.name,
      amount: sub.amount,
      currency: sub.currency,
      category: sub.category,
      billingCycle: sub.billingCycle,
      nextBillingDate: sub.nextBillingDate,
      isActive: !sub.isActive,
      createdAt: sub.createdAt,
      updatedAt: DateTime.now(),
    );
    await _db.upsertSubscription(updated);
    _loadSubs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Subscriptions', style: TextStyle(color: AnalysisColors.textPrimary)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AnalysisColors.textPrimary),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => AddSubscriptionScreen()));
          _loadSubs();
        },
        backgroundColor: AnalysisColors.accentPrimary,
        child: Icon(Icons.add, color: AnalysisColors.layer0),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AnalysisColors.accentPrimary))
          : Column(
              children: [
                _buildHeader(),
                Expanded(child: _buildList()),
              ],
            ),
    );
  }

  Widget _buildHeader() {
    final format = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    return Padding(
      padding: EdgeInsets.all(24),
      child: GlassCard(
        borderRadius: 24,
        gradient: LinearGradient(
          colors: [AnalysisColors.expense, AnalysisColors.expenseDim],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            children: [
              Text('Monthly Burn Rate', style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 16)),
              SizedBox(height: 8),
              Text(
                format.format(_monthlyBurnRate),
                style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 36, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Calculated across active subscriptions',
                style: TextStyle(color: AnalysisColors.textPrimary.withOpacity(0.7), fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList() {
    if (_subscriptions.isEmpty) {
      return Center(
        child: Text('No subscriptions added yet.', style: TextStyle(color: AnalysisColors.textSecondary)),
      );
    }

    final format = NumberFormat.currency(symbol: '₹', decimalDigits: 2);
    final dateFormat = DateFormat('MMM dd, yyyy');

    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      itemCount: _subscriptions.length,
      separatorBuilder: (_, __) => SizedBox(height: 16),
      itemBuilder: (context, index) {
        final sub = _subscriptions[index];
        return Dismissible(
          key: Key(sub.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: AnalysisColors.expense,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.delete, color: AnalysisColors.textPrimary),
          ),
          onDismissed: (_) => _deleteSub(sub.id),
          child: GlassCard(
            borderRadius: 12,
            gradient: LinearGradient(
              colors: [AnalysisColors.layer2, AnalysisColors.layer3],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            child: ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              leading: Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AnalysisColors.layer1,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.autorenew_rounded, color: AnalysisColors.accentTertiary),
              ),
              title: Text(sub.name, style: TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 4),
                  Text('Next: ${dateFormat.format(sub.nextBillingDate)}', 
                      style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 12)),
                  Text(sub.billingCycle, 
                      style: TextStyle(color: AnalysisColors.accentPrimary, fontSize: 12)),
                ],
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(format.format(sub.amount), style: TextStyle(color: sub.isActive ? AnalysisColors.textPrimary : AnalysisColors.textTertiary, fontSize: 16, fontWeight: FontWeight.bold)),
                  Switch(
                    value: sub.isActive,
                    onChanged: (val) => _toggleSub(sub),
                    activeColor: AnalysisColors.accentPrimary,
                    inactiveThumbColor: AnalysisColors.textTertiary,
                    inactiveTrackColor: AnalysisColors.layer1,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
