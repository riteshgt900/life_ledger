import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_state.dart';
import '../../../domain/entities/entities.dart';
// TransactionType is defined in entities.dart

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  List<LifeEvent> _results = [];
  bool _isSearching = false;
  bool _hasSearched = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search(String query, AppState state) async {
    if (query.trim().length < 2) {
      setState(() { _results = []; _hasSearched = false; });
      return;
    }
    setState(() => _isSearching = true);
    final results = await state.searchEvents(query.trim());
    setState(() {
      _results = results;
      _isSearching = false;
      _hasSearched = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context, listen: false);

    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        backgroundColor: AnalysisColors.layer0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 16),
          decoration: InputDecoration(
            hintText: 'Search events, categories, notes...',
            hintStyle: TextStyle(color: AnalysisColors.textTertiary, fontSize: 15),
            border: InputBorder.none,
            suffixIcon: _controller.text.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.clear_rounded, color: AnalysisColors.textTertiary, size: 20),
                    onPressed: () {
                      _controller.clear();
                      setState(() { _results = []; _hasSearched = false; });
                    },
                  )
                : null,
          ),
          onChanged: (v) => _search(v, state),
        ),
      ),
      body: Builder(builder: (ctx) {
        if (_isSearching) {
          return Center(child: CircularProgressIndicator(color: AnalysisColors.accentPrimary));
        }

        if (!_hasSearched) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    color: AnalysisColors.accentPurple.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(Icons.search_rounded, size: 36, color: AnalysisColors.accentPurple),
                ),
                SizedBox(height: 16),
                Text('Search your life', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AnalysisColors.textPrimary)),
                SizedBox(height: 6),
                Text('Find events by title, category, or notes', style: TextStyle(color: AnalysisColors.textTertiary)),
              ],
            ),
          );
        }

        if (_results.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sentiment_dissatisfied_rounded, size: 48, color: AnalysisColors.textTertiary),
                SizedBox(height: 12),
                Text(
                  'No results for "${_controller.text}"',
                  style: TextStyle(fontSize: 16, color: AnalysisColors.textTertiary),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                '${_results.length} result${_results.length == 1 ? '' : 's'}',
                style: TextStyle(fontSize: 12, color: AnalysisColors.textTertiary, fontWeight: FontWeight.w500),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 100),
                itemCount: _results.length,
                itemBuilder: (ctx, i) {
                  final event = _results[i];
                  return Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Dismissible(
                      key: Key(event.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: AnalysisColors.expense.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(Icons.delete_outline, color: AnalysisColors.expense),
                      ),
                      onDismissed: (direction) {
                        state.deleteEvent(event.id);
                        setState(() {
                          _results.removeAt(i);
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Transaction deleted')),
                        );
                      },
                      child: _SearchResultCard(event: event, query: _controller.text),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  final LifeEvent event;
  final String query;
  const _SearchResultCard({required this.event, required this.query});

  @override
  Widget build(BuildContext context) {
    final fd = event.financialDetail;
    final typeName = fd?.transactionType.name;
    final isExpense = typeName == 'debit';
    final isIncome = typeName == 'credit';
    final amountColor = isExpense ? AnalysisColors.expense : (isIncome ? AnalysisColors.income : AnalysisColors.accentPrimary);

    return Container(
      decoration: BoxDecoration(
        color: AnalysisColors.layer2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AnalysisColors.divider),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        title: _HighlightText(text: event.title, query: query),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 2),
            Row(children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: AnalysisColors.accentPrimary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                child: _HighlightText(text: event.category, query: query, fontSize: 10, baseColor: AnalysisColors.accentPrimary),
              ),
              SizedBox(width: 8),
              Text(
                DateFormat('dd MMM yyyy').format(event.eventDateTime),
                style: TextStyle(fontSize: 11, color: AnalysisColors.textTertiary),
              ),
            ]),
            if (event.notes != null && event.notes!.isNotEmpty) ...[
              SizedBox(height: 4),
              _HighlightText(text: event.notes!, query: query, fontSize: 11, baseColor: AnalysisColors.textTertiary, maxLines: 2),
            ],
          ],
        ),
        trailing: fd != null
            ? Text(
                '${isExpense ? '-' : '+'}â‚¹${fd.amount.toStringAsFixed(0)}',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: amountColor),
              )
            : null,
      ),
    );
  }
}

class _HighlightText extends StatelessWidget {
  final String text;
  final String query;
  final double fontSize;
  final Color? baseColor;
  final int? maxLines;

  const _HighlightText({
    required this.text,
    required this.query,
    this.fontSize = 14,
    this.baseColor,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = baseColor ?? AnalysisColors.textPrimary;

    if (query.isEmpty) {
      return Text(text, style: TextStyle(color: activeColor, fontSize: fontSize), maxLines: maxLines, overflow: maxLines != null ? TextOverflow.ellipsis : null);
    }

    final lower = text.toLowerCase();
    final queryLower = query.toLowerCase();
    final spans = <TextSpan>[];
    int start = 0;

    while (true) {
      final idx = lower.indexOf(queryLower, start);
      if (idx == -1) {
        spans.add(TextSpan(text: text.substring(start), style: TextStyle(color: activeColor, fontSize: fontSize)));
        break;
      }
      if (idx > start) {
        spans.add(TextSpan(text: text.substring(start, idx), style: TextStyle(color: activeColor, fontSize: fontSize)));
      }
      spans.add(TextSpan(
        text: text.substring(idx, idx + query.length),
        style: TextStyle(color: AnalysisColors.accentPrimary, fontWeight: FontWeight.bold, fontSize: fontSize, backgroundColor: AnalysisColors.accentPurple.withValues(alpha: 0.12)),
      ));
      start = idx + query.length;
    }

    return RichText(
      text: TextSpan(children: spans),
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : TextOverflow.clip,
    );
  }
}
