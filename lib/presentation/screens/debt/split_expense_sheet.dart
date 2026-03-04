import 'package:flutter/material.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../infrastructure/database/app_database.dart';
import '../../../../core/theme/color_tokens.dart';
import '../../../../presentation/widgets/person_input_dialog.dart';
import '../../../../core/utils/app_state.dart';
import 'package:provider/provider.dart';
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

  final Map<String, double> _splits = {};
  final Map<String, TextEditingController> _controllers = {};
  
  double get _totalAmount => widget.originalEvent.financialDetail?.amount ?? 0;
  double get _assignedAmount => _splits.values.fold(0, (sum, val) => sum + val);
  double get _yourShare => _totalAmount - _assignedAmount;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final persons = await _db.getPersons();
    final splits = await _db.getSplitsForEvent(widget.originalEvent.id);
    
    setState(() {
      _availablePersons = persons;
      for (var s in splits) {
        // Find person ID by name if needed, but SplitTransaction should ideally store personId
        // The current SplitTransaction table stores person_name
        // Let's find the person by name in _availablePersons
        final p = _availablePersons.firstWhere((element) => element.name == s.personName, orElse: () => Person(id: 'unknown', name: s.personName, createdAt: DateTime.now(), updatedAt: DateTime.now()));
        if (p.id != 'unknown') {
          _splits[p.id] = s.shareAmount;
          _controllers[p.id] = TextEditingController(text: s.shareAmount.toStringAsFixed(2));
        }
      }
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadPersons() async {
    final list = await _db.getPersons();
    setState(() {
      _availablePersons = list;
    });
  }

  void _addPerson(Person person) {
    if (_splits.containsKey(person.id)) return;
    setState(() {
      double splitLeft = _yourShare;
      if (splitLeft < 0) splitLeft = 0;
      _splits[person.id] = splitLeft;
      _controllers[person.id] = TextEditingController(text: splitLeft.toStringAsFixed(2));
    });
  }

  void _removePerson(String personId) {
    setState(() {
      _splits.remove(personId);
      _controllers[personId]?.dispose();
      _controllers.remove(personId);
    });
  }

  void _splitEqually() {
    if (_splits.isEmpty) return;
    double each = _totalAmount / (_splits.length + 1);
    setState(() {
      for (final k in _splits.keys) {
        _splits[k] = each;
        _controllers[k]?.text = each.toStringAsFixed(2);
      }
    });
  }

  Future<void> _processSplit() async {
    if (_splits.isEmpty) return;

    final now = DateTime.now();
    final state = Provider.of<AppState>(context, listen: false);

    // Step 1: Clear all existing unsettled splits for this event to prevent duplicates
    await _db.clearUnsettledSplitsForEvent(widget.originalEvent.id);

    // Step 2: Insert fresh split records
    for (final entry in _splits.entries) {
      final personId = entry.key;
      final amount = entry.value;
      if (amount <= 0) continue;

      final person = _availablePersons.firstWhere((p) => p.id == personId);

      // Insert split_transaction record
      final splitRecord = SplitTransaction(
        id: const Uuid().v4(),
        transactionId: widget.originalEvent.id,
        personName: person.name,
        shareAmount: amount,
      );
      await _db.insertSplitTransaction(splitRecord);

      // Create a debt sub-event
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
        transactionType: TransactionType.debit,
        isReimbursable: true,
        forPersonId: personId,
        linkedEventId: widget.originalEvent.id,
      );

      await _db.insertEvent(debtEvent, financial: debtFin);

      final link = EventLink(
        id: const Uuid().v4(),
        sourceEventId: widget.originalEvent.id,
        targetEventId: debtEvent.id,
        linkType: EventLinkType.related,
        createdAt: now,
      );
      await _db.insertEventLink(link);
    }

    // Step 3: Refresh state so home screen totals are correct
    await state.refreshData();

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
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
        ? SizedBox(height: 200, child: Center(child: CircularProgressIndicator()))
        : ListView(
            shrinkWrap: true,
            children: [
              Text('Split ${widget.originalEvent.title}',
                  style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('Total: ₹${_totalAmount.toStringAsFixed(2)}',
                  style: TextStyle(color: AnalysisColors.accentPrimary, fontSize: 16)),
              SizedBox(height: 16),
              Text('Add People to Split:', style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 14)),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ..._availablePersons.map((p) {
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
                        _removePerson(p.id);
                      }
                    },
                  );
                }).toList(),
                  ActionChip(
                    avatar: Icon(Icons.add, size: 16, color: AnalysisColors.accentPurple),
                    label: Text('Add Person', style: TextStyle(color: AnalysisColors.accentPurple, fontSize: 12)),
                    backgroundColor: AnalysisColors.accentPurple.withValues(alpha: 0.1),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: AnalysisColors.accentPurple.withValues(alpha: 0.2))),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => PersonInputDialog(
                          onAdd: (name, phone) async {
                            final state = Provider.of<AppState>(context, listen: false);
                            await state.addPerson(name, phone: phone);
                            await _loadPersons(); // Refresh local list
                            // Find the newly added person and select them
                            final newList = await _db.getPersons();
                            final newlyAdded = newList.firstWhere((p) => p.name == name);
                            _addPerson(newlyAdded);
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),

              if (_splits.isNotEmpty) ...[
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Adjust Shares:', style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 14)),
                    TextButton(
                      onPressed: _splitEqually,
                      child: Text('Split Equally', style: TextStyle(color: AnalysisColors.accentPrimary)),
                    ),
                  ],
                ),
                ..._splits.keys.map((pid) {
                  final p = _availablePersons.firstWhere((x) => x.id == pid);
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(p.name, style: TextStyle(color: AnalysisColors.textPrimary)),
                        SizedBox(
                          width: 100,
                          child: TextFormField(
                            controller: _controllers[pid],
                            keyboardType: TextInputType.numberWithOptions(decimal: true),
                            style: TextStyle(color: AnalysisColors.textPrimary),
                            textAlign: TextAlign.right,
                            decoration: InputDecoration(
                              prefixText: '₹ ',
                              prefixStyle: TextStyle(color: AnalysisColors.textSecondary),
                              isDense: true,
                              border: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.accentPrimary.withOpacity(0.3))),
                              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.accentPrimary.withOpacity(0.1))),
                            ),
                            onChanged: (val) {
                              setState(() {
                                final amt = double.tryParse(val) ?? 0;
                                _splits[pid] = amt;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                Divider(color: AnalysisColors.textPrimary.withOpacity(0.1), height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Your Share:', style: TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.bold)),
                    Text('₹${_yourShare.toStringAsFixed(2)}', 
                        style: TextStyle(color: _yourShare >= 0 ? AnalysisColors.accentSecondary : AnalysisColors.expense, fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                if (_yourShare < 0) 
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('Note: Shares exceed total amount', style: TextStyle(color: AnalysisColors.expense, fontSize: 10)),
                  ),
              ],

              SizedBox(height: 24),
              ElevatedButton(
                onPressed: _splits.isEmpty ? null : _processSplit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AnalysisColors.accentPrimary,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  disabledBackgroundColor: AnalysisColors.layer2,
                ),
                child: Text('Confirm Split', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
    );
  }
}
