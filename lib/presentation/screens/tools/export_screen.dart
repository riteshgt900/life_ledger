import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/color_tokens.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/components/glass_card.dart';
import '../../../../core/components/premium_button.dart';
import '../../../../core/services/export_service.dart';

class ExportScreen extends StatefulWidget {
  @override
  _ExportScreenState createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isExporting = false;

  Future<void> _selectDateRange(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: AppTheme.darkTheme.copyWith(
            colorScheme: ColorScheme.dark(
              primary: AnalysisColors.accentPrimary,
              onPrimary: AnalysisColors.layer0,
              surface: AnalysisColors.layer2,
              onSurface: AnalysisColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  Future<void> _handleExport(bool isPdf) async {
    setState(() => _isExporting = true);
    try {
      if (isPdf) {
        await ExportService.instance.exportToPDF(start: _startDate, end: _endDate);
      } else {
        await ExportService.instance.exportToCSV(start: _startDate, end: _endDate);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e'), backgroundColor: AnalysisColors.expense),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    String rangeText = 'All Time';
    if (_startDate != null && _endDate != null) {
      final df = DateFormat('MMM dd, yyyy');
      rangeText = '${df.format(_startDate!)} - ${df.format(_endDate!)}';
    }

    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Export Data', style: TextStyle(color: AnalysisColors.textPrimary)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AnalysisColors.textPrimary),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GlassCard(
                borderRadius: 24,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AnalysisColors.layer3, AnalysisColors.layer2],
                ),
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Date Range',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AnalysisColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 8),
                      InkWell(
                        onTap: () => _selectDateRange(context),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: AnalysisColors.layer0,
                            border: Border.all(color: AnalysisColors.divider),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(rangeText, style: TextStyle(color: AnalysisColors.textPrimary)),
                              Icon(Icons.date_range_rounded, color: AnalysisColors.accentPrimary),
                            ],
                          ),
                        ),
                      ),
                      if (_startDate != null) ...[
                        SizedBox(height: 10),
                        Center(
                          child: TextButton(
                            onPressed: () {
                              setState(() {
                                _startDate = null;
                                _endDate = null;
                              });
                            },
                            child: Text('Clear Filter', style: TextStyle(color: AnalysisColors.textTertiary)),
                          ),
                        ),
                      ]
                    ],
                  ),
                ),
              ),
              Spacer(),
              if (_isExporting)
                Center(child: CircularProgressIndicator(color: AnalysisColors.accentPrimary))
              else ...[
                PremiumButton(
                  onTap: () => _handleExport(false),
                  label: 'Export as Spreadsheet (CSV)',
                  icon: Icons.table_chart_rounded,
                  variant: ButtonVariant.secondary,
                ),
                SizedBox(height: 16),
                PremiumButton(
                  onTap: () => _handleExport(true),
                  label: 'Export as Document (PDF)',
                  icon: Icons.picture_as_pdf_rounded,
                  variant: ButtonVariant.destructive,
                ),
              ],
              SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
