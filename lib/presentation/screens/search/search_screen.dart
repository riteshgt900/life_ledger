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
      backgroundColor: AppTheme.primaryDark,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryDark,
        title: TextField(
          controller: _controller,
          autofocus: true,
          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16),
          decoration: InputDecoration(
            hintText: 'Search events, categories, notes...',
            hintStyle: const TextStyle(color: AppTheme.textMuted, fontSize: 15),
            border: InputBorder.none,
            suffixIcon: _controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded, color: AppTheme.textMuted, size: 20),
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
          return const Center(child: CircularProgressIndicator(color: AppTheme.accentBlue));
        }

        if (!_hasSearched) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    color: AppTheme.accentPurple.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.search_rounded, size: 36, color: AppTheme.accentPurple),
                ),
                const SizedBox(height: 16),
                const Text('Search your life', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                const SizedBox(height: 6),
                const Text('Find events by title, category, or notes', style: TextStyle(color: AppTheme.textMuted)),
              ],
            ),
          );
        }

        if (_results.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.sentiment_dissatisfied_rounded, size: 48, color: AppTheme.textMuted),
                const SizedBox(height: 12),
                Text(
                  'No results for "${_controller.text}"',
                  style: const TextStyle(fontSize: 16, color: AppTheme.textMuted),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                '${_results.length} result${_results.length == 1 ? '' : 's'}',
                style: const TextStyle(fontSize: 12, color: AppTheme.textMuted, fontWeight: FontWeight.w500),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                itemCount: _results.length,
                itemBuilder: (ctx, i) {
                  final event = _results[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Dismissible(
                      key: Key(event.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: AppTheme.accentRed.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.delete_outline, color: AppTheme.accentRed),
                      ),
                      onDismissed: (direction) {
                        state.deleteEvent(event.id);
                        setState(() {
                          _results.removeAt(i);
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Transaction deleted')),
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
    final amountColor = isExpense ? AppTheme.accentRed : (isIncome ? AppTheme.accentGreen : AppTheme.accentBlue);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        title: _HighlightText(text: event.title, query: query),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: AppTheme.accentBlue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                child: _HighlightText(text: event.category, query: query, fontSize: 10, baseColor: AppTheme.accentBlue),
              ),
              const SizedBox(width: 8),
              Text(
                DateFormat('dd MMM yyyy').format(event.eventDateTime),
                style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
              ),
            ]),
            if (event.notes != null && event.notes!.isNotEmpty) ...[
              const SizedBox(height: 4),
              _HighlightText(text: event.notes!, query: query, fontSize: 11, baseColor: AppTheme.textMuted, maxLines: 2),
            ],
          ],
        ),
        trailing: fd != null
            ? Text(
                '${isExpense ? '-' : '+'}₹${fd.amount.toStringAsFixed(0)}',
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
  final Color baseColor;
  final int? maxLines;

  const _HighlightText({
    required this.text,
    required this.query,
    this.fontSize = 14,
    this.baseColor = AppTheme.textPrimary,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) {
      return Text(text, style: TextStyle(color: baseColor, fontSize: fontSize), maxLines: maxLines, overflow: maxLines != null ? TextOverflow.ellipsis : null);
    }

    final lower = text.toLowerCase();
    final queryLower = query.toLowerCase();
    final spans = <TextSpan>[];
    int start = 0;

    while (true) {
      final idx = lower.indexOf(queryLower, start);
      if (idx == -1) {
        spans.add(TextSpan(text: text.substring(start), style: TextStyle(color: baseColor, fontSize: fontSize)));
        break;
      }
      if (idx > start) {
        spans.add(TextSpan(text: text.substring(start, idx), style: TextStyle(color: baseColor, fontSize: fontSize)));
      }
      spans.add(TextSpan(
        text: text.substring(idx, idx + query.length),
        style: TextStyle(color: AppTheme.accentPurple, fontWeight: FontWeight.w700, fontSize: fontSize, backgroundColor: AppTheme.accentPurple.withValues(alpha: 0.12)),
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
