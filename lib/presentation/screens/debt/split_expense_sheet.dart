import 'package:flutter/material.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../infrastructure/database/app_database.dart';
import '../../../../core/theme/color_tokens.dart';
import 'package:uuid/uuid.dart';

class SplitExpenseSheet extends StatefulWidget {
  final LifeEvent originalEvent;

  const SplitExpenseSheet({required this.originalEvent, Key? key}) : super(key: key);

  @override
  _SplitExpenseSheetState createState() => _SplitExpenseSheetState();
}

class _SplitExpenseSheetState extends State<SplitExpenseSheet> {
  final AppDatabase _db = AppDatabase();
  List<Person> _availablePersons = [];
  bool _isLoading = true;

  // Key: Person ID (or new name if adding), Value: explicit amount
  final Map<String, double> _splits = {};
  double get _totalAmount => widget.originalEvent.financialDetail?.amount ?? 0;
  double get _assignedAmount => _splits.values.fold(0, (sum, val) => sum + val);

  @override
  void initState() {
    super.initState();
    _loadPersons();
  }

  Future<void> _loadPersons() async {
    final list = await _db.getPersons();
    setState(() {
      _availablePersons = list;
      _isLoading = false;
    });
  }

  void _addPerson(Person person) {
    if (_splits.containsKey(person.id)) return;
    setState(() {
      // Auto-calculate remaining if added
      double splitLeft = _totalAmount - _assignedAmount;
      if (splitLeft < 0) splitLeft = 0;
      _splits[person.id] = splitLeft;
    });
  }

  void _splitEqually() {
    if (_splits.isEmpty) return;
    double each = _totalAmount / (_splits.length + 1); // including self
    setState(() {
      for (final k in _splits.keys) {
        _splits[k] = each;
      }
    });
  }

  Future<void> _processSplit() async {
    if (_splits.isEmpty) return;

    // 1. Ensure persons exist. For simplicity, we assume they chose from existing here, 
    // or add logic to onboard a new person. (In this basic version, only existing persons are added).

    final now = DateTime.now();

    for (final entry in _splits.entries) {
      final personId = entry.key;
      final amount = entry.value;
      if (amount <= 0) continue;

      final person = _availablePersons.firstWhere((p) => p.id == personId);

      // 2. Create SplitTransaction record
      final splitRecord = SplitTransaction(
        id: const Uuid().v4(),
        transactionId: widget.originalEvent.id,
        personName: person.name,
        shareAmount: amount,
      );
      await _db.insertSplitTransaction(splitRecord);

      // 3. Create a Debt Event so it shows up in Debt Manager
      final debtEvent = LifeEvent.create(
        title: 'Split: ${widget.originalEvent.title}',
        category: 'Debt',
        deviceId: widget.originalEvent.deviceId,
        description: 'Split share for ${widget.originalEvent.title}',
        eventType: EventType.general,
      );

      final debtFin = FinancialDetail(
        id: const Uuid().v4(),
        eventId: debtEvent.id,
        amount: amount,
        transactionType: TransactionType.debit, // Debt manager picks up any type if is_reimbursable=1
        isReimbursable: true,
        forPersonId: personId,
        linkedEventId: widget.originalEvent.id,
      );

      await _db.insertEvent(debtEvent, financial: debtFin);

      // 4. Link them
      final link = EventLink(
        id: const Uuid().v4(),
        sourceEventId: widget.originalEvent.id,
        targetEventId: debtEvent.id,
        linkType: EventLinkType.related,
        createdAt: now,
      );
      await _db.insertEventLink(link);
    }

    if (mounted) {
      Navigator.pop(context, true); // True to indicate success
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AnalysisColors.layer1,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: _isLoading 
        ? const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()))
        : ListView(
            shrinkWrap: true,
            children: [
              Text('Split ${widget.originalEvent.title}', style: const TextStyle(color: AnalysisColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Total: ₹${_totalAmount.toStringAsFixed(2)}', style: const TextStyle(color: AnalysisColors.accentPrimary, fontSize: 16)),
              const SizedBox(height: 16),
              
              const Text('Add People to Split:', style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 14)),
              Wrap(
                spacing: 8,
                children: _availablePersons.map((p) {
                  final isSelected = _splits.containsKey(p.id);
                  return FilterChip(
                    label: Text(p.name, style: TextStyle(color: isSelected ? Colors.white : AnalysisColors.textPrimary)),
                    selected: isSelected,
                    selectedColor: AnalysisColors.accentPurple,
                    backgroundColor: AnalysisColors.layer2,
                    onSelected: (val) {
                      if (val) {
                        _addPerson(p);
                      } else {
                        setState(() => _splits.remove(p.id));
                      }
                    },
                  );
                }).toList(),
              ),

              if (_splits.isNotEmpty) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Adjust Shares:', style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 14)),
                    TextButton(
                      // Only split equally if there's someone selected
                      onPressed: _splitEqually,
                      child: const Text('Split Equally', style: TextStyle(color: AnalysisColors.accentPrimary)),
                    ),
                  ],
                ),
                ..._splits.keys.map((pid) {
                  final p = _availablePersons.firstWhere((x) => x.id == pid);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(p.name, style: const TextStyle(color: AnalysisColors.textPrimary)),
                        SizedBox(
                          width: 100,
                          child: TextFormField(
                            initialValue: _splits[pid]!.toStringAsFixed(2),
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            style: const TextStyle(color: AnalysisColors.textPrimary),
                            decoration: const InputDecoration(
                              prefixText: '₹ ',
                              prefixStyle: TextStyle(color: AnalysisColors.textSecondary),
                              isDense: true,
                            ),
                            onChanged: (val) {
                              final amt = double.tryParse(val) ?? 0;
                              _splits[pid] = amt;
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ],

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _splits.isEmpty ? null : _processSplit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AnalysisColors.accentPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  disabledBackgroundColor: AnalysisColors.layer2,
                ),
                child: const Text('Confirm Split', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
    );
  }
}
