import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/theme_schedule.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/utils/app_toast.dart';
import 'custom_theme_screen.dart';

class AppearanceSettingsScreen extends StatelessWidget {
  const AppearanceSettingsScreen({super.key});

  static const List<Map<String, dynamic>> _presets = [
    {'key': 'midnight',    'name': 'Midnight Blue',   'desc': 'Deep navy & electric blue', 'p': Color(0xFF4F8EF7), 's': Color(0xFF26D9A8), 'b': Color(0xFF0A0C10), 'c': Color(0xFF13171F)},
    {'key': 'cyberpunk',   'name': 'Cyberpunk',       'desc': 'Neon pink & cyan on black', 'p': Color(0xFFFF007F), 's': Color(0xFF00FFCC), 'b': Color(0xFF0F001A), 'c': Color(0xFF1F0042)},
    {'key': 'forest',      'name': 'Forest',          'desc': 'Deep green & earthy amber', 'p': Color(0xFF4CAF50), 's': Color(0xFF81C784), 'b': Color(0xFF0C1810), 'c': Color(0xFF14241B)},
    {'key': 'sunrise',     'name': 'Sunrise',         'desc': 'Deep orange & golden glow', 'p': Color(0xFFFF6D00), 's': Color(0xFFFFD600), 'b': Color(0xFF1A0B0E), 'c': Color(0xFF30151C)},
    {'key': 'ocean',       'name': 'Ocean Depth',     'desc': 'Brilliant cyan & acid green', 'p': Color(0xFF00E5FF), 's': Color(0xFF76FF03), 'b': Color(0xFF05121F), 'c': Color(0xFF112236)},
    {'key': 'royal',       'name': 'Royal Amethyst',  'desc': 'Royal gold on deep purple', 'p': Color(0xFFFFD700), 's': Color(0xFF69F0AE), 'b': Color(0xFF100518), 'c': Color(0xFF261036)},
    {'key': 'sakura',      'name': 'Sakura Night',    'desc': 'Cherry blossom pink & lavender', 'p': Color(0xFFFF7EB3), 's': Color(0xFF86EFAC), 'b': Color(0xFF120810), 'c': Color(0xFF281522)},
    {'key': 'volcanic',    'name': 'Volcanic',        'desc': 'Lava red & molten amber', 'p': Color(0xFFFF4500), 's': Color(0xFFFFB347), 'b': Color(0xFF120A06), 'c': Color(0xFF2C180C)},
    {'key': 'arctic',      'name': 'Arctic Frost',    'desc': 'Glacial ice blue & teal', 'p': Color(0xFF80D4FF), 's': Color(0xFF40E0D0), 'b': Color(0xFF04080F), 'c': Color(0xFF0D1829)},
    {'key': 'neon_matrix', 'name': 'Neon Matrix',     'desc': 'Terminal green on true black', 'p': Color(0xFF00FF41), 's': Color(0xFF00FFFF), 'b': Color(0xFF000300), 'c': Color(0xFF001000)},
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        return Scaffold(
          backgroundColor: AnalysisColors.layer0,
          appBar: AppBar(
            backgroundColor: AnalysisColors.layer0,
            title: Text('Appearance', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            elevation: 0,
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              // ── OLED MODE ──────────────────────────────────────────────────
              _sectionHeader('Display'),
              _oledTile(context, state),
              const SizedBox(height: 20),

              // ── FONT PICKER ────────────────────────────────────────────────
              _sectionHeader('Typography'),
              _fontPicker(context, state),
              const SizedBox(height: 20),

              // ── THEME PRESETS ──────────────────────────────────────────────
              _sectionHeader('Colour Preset'),
              ...List.generate(_presets.length, (i) {
                final p = _presets[i];
                return _presetCard(context, state, p);
              }),
              // Custom recipe
              _customPresetCard(context, state),
              const SizedBox(height: 20),

              // ── SCHEDULED THEMES ───────────────────────────────────────────
              _sectionHeader('Auto Schedule'),
              _scheduleSection(context, state),
              const SizedBox(height: 20),

              // ── THEME CODE ─────────────────────────────────────────────────
              _sectionHeader('Share Theme'),
              _themeCodeCard(context, state),
            ],
          ),
        );
      },
    );
  }

  // ── SECTION HEADER ──────────────────────────────────────────────────────────
  Widget _sectionHeader(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 10, left: 4),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AnalysisColors.textTertiary, letterSpacing: 1.2),
      ),
    );
  }

  // ── OLED TILE ───────────────────────────────────────────────────────────────
  Widget _oledTile(BuildContext context, AppState state) {
    return Container(
      decoration: BoxDecoration(
        color: AnalysisColors.layer2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: state.oledMode ? AnalysisColors.accentPrimary.withValues(alpha: 0.5) : AnalysisColors.divider),
      ),
      child: SwitchListTile(
        value: state.oledMode,
        onChanged: (v) => state.setOledMode(v),
        activeColor: AnalysisColors.accentPrimary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Row(children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AnalysisColors.accentPrimary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.brightness_1_rounded, color: AnalysisColors.accentPrimary, size: 16),
          ),
          const SizedBox(width: 12),
          Text('OLED Mode', style: TextStyle(fontWeight: FontWeight.w600, color: AnalysisColors.textPrimary)),
        ]),
        subtitle: Padding(
          padding: const EdgeInsets.only(left: 40),
          child: Text('Pure black background · saves AMOLED battery', style: TextStyle(fontSize: 11, color: AnalysisColors.textTertiary)),
        ),
      ),
    );
  }

  // ── FONT PICKER ─────────────────────────────────────────────────────────────
  Widget _fontPicker(BuildContext context, AppState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AnalysisColors.layer2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AnalysisColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Font Family', style: TextStyle(fontWeight: FontWeight.w600, color: AnalysisColors.textPrimary, fontSize: 14)),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: AppFonts.all.map((font) {
                final selected = state.selectedFont == font.key;
                return GestureDetector(
                  onTap: () => state.setFont(font.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? AnalysisColors.accentPrimary.withValues(alpha: 0.15) : AnalysisColors.layer3,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected ? AnalysisColors.accentPrimary : AnalysisColors.divider,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(font.displayName,
                          style: TextStyle(
                            fontFamily: AppFonts.getFontFamily(font.key),
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: selected ? AnalysisColors.accentPrimary : AnalysisColors.textPrimary,
                          ),
                        ),
                        Text(font.sample,
                          style: TextStyle(
                            fontFamily: AppFonts.getFontFamily(font.key),
                            fontSize: 10,
                            color: AnalysisColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ── PRESET CARD ─────────────────────────────────────────────────────────────
  Widget _presetCard(BuildContext context, AppState state, Map<String, dynamic> preset) {
    final isSelected = state.currentThemePreset == preset['key'];
    final p = preset['p'] as Color;
    final s = preset['s'] as Color;
    final b = preset['b'] as Color;
    final c = preset['c'] as Color;

    return GestureDetector(
      onTap: () => state.setThemePreset(preset['key'] as String),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AnalysisColors.layer2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? p.withValues(alpha: 0.8) : AnalysisColors.divider,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            // Mini preview
            Container(
              width: 64, height: 44,
              decoration: BoxDecoration(color: b, borderRadius: BorderRadius.circular(10)),
              child: Stack(children: [
                Positioned(left: 0, top: 0, bottom: 0,
                  child: Container(width: 18, decoration: BoxDecoration(
                    color: c, borderRadius: const BorderRadius.horizontal(left: Radius.circular(10)),
                  ))),
                Positioned(right: 6, top: 8,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Container(width: 16, height: 3, decoration: BoxDecoration(color: p, borderRadius: BorderRadius.circular(2))),
                      const SizedBox(width: 2),
                      Container(width: 8, height: 3, decoration: BoxDecoration(color: c.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(2))),
                    ]),
                    const SizedBox(height: 4),
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Container(width: 6, height: 6, decoration: BoxDecoration(color: p, shape: BoxShape.circle)),
                      const SizedBox(width: 3),
                      Container(width: 6, height: 6, decoration: BoxDecoration(color: s, shape: BoxShape.circle)),
                    ]),
                  ]),
                ),
              ]),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(preset['name'] as String, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: isSelected ? p : AnalysisColors.textPrimary)),
                const SizedBox(height: 2),
                Text(preset['desc'] as String, style: TextStyle(fontSize: 11, color: AnalysisColors.textTertiary)),
              ],
            )),
            if (isSelected)
              Container(
                width: 22, height: 22,
                decoration: BoxDecoration(color: p, shape: BoxShape.circle),
                child: Icon(Icons.check_rounded, color: AnalysisColors.textOnAccent, size: 14),
              )
            else
              Container(
                width: 22, height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AnalysisColors.divider),
                ),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _customPresetCard(BuildContext context, AppState state) {
    final isSelected = state.currentThemePreset == 'custom';
    return GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CustomThemeScreen())),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AnalysisColors.layer2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AnalysisColors.accentPrimary.withValues(alpha: 0.8) : AnalysisColors.divider,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(
              width: 64, height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: LinearGradient(
                  colors: [AnalysisColors.accentPrimary, AnalysisColors.accentSecondary],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
              ),
              child: Icon(Icons.palette_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Custom Recipe', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: isSelected ? AnalysisColors.accentPrimary : AnalysisColors.textPrimary)),
                const SizedBox(height: 2),
                Text('Build your own colour palette', style: TextStyle(fontSize: 11, color: AnalysisColors.textTertiary)),
              ],
            )),
            Icon(Icons.chevron_right_rounded, color: AnalysisColors.textTertiary, size: 20),
          ]),
        ),
      ),
    );
  }

  // ── SCHEDULE SECTION ────────────────────────────────────────────────────────
  Widget _scheduleSection(BuildContext context, AppState state) {
    final rules = state.scheduleRules;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AnalysisColors.layer2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: state.scheduleEnabled ? AnalysisColors.accentPrimary.withValues(alpha: 0.4) : AnalysisColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Auto Theme by Time', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AnalysisColors.textPrimary)),
                Text('Switch themes automatically at set hours', style: TextStyle(fontSize: 11, color: AnalysisColors.textTertiary)),
              ],
            )),
            Switch(
              value: state.scheduleEnabled,
              onChanged: (v) => state.setScheduleEnabled(v),
              activeColor: AnalysisColors.accentPrimary,
            ),
          ]),
          if (state.scheduleEnabled) ...[
            const SizedBox(height: 12),
            Divider(color: AnalysisColors.divider, height: 1),
            const SizedBox(height: 12),
            ...List.generate(rules.length, (i) {
              final rule = ThemeScheduleRule.fromJson(rules[i]);
              final preset = _presets.firstWhere(
                (p) => p['key'] == rule.presetKey,
                orElse: () => {'name': rule.presetKey, 'p': AnalysisColors.accentPrimary},
              );
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AnalysisColors.layer3,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(children: [
                  Icon(Icons.access_time_rounded, color: AnalysisColors.accentPrimary, size: 16),
                  const SizedBox(width: 8),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(rule.timeLabel, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AnalysisColors.textPrimary)),
                      Text(preset['name'] as String, style: TextStyle(fontSize: 11, color: AnalysisColors.textTertiary)),
                    ],
                  )),
                  GestureDetector(
                    onTap: () => state.removeScheduleRule(i),
                    child: Icon(Icons.close_rounded, color: AnalysisColors.textTertiary, size: 18),
                  ),
                ]),
              );
            }),
            if (rules.length < 4)
              TextButton.icon(
                onPressed: () => _showAddRuleDialog(context, state),
                icon: Icon(Icons.add_rounded, size: 16, color: AnalysisColors.accentPrimary),
                label: Text('Add Rule', style: TextStyle(color: AnalysisColors.accentPrimary, fontWeight: FontWeight.w600)),
              ),
          ],
        ],
      ),
    );
  }

  void _showAddRuleDialog(BuildContext context, AppState state) {
    int startHour = 22;
    int endHour = 7;
    String selectedPreset = 'midnight';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: AnalysisColors.layer2,
          title: Text('Add Schedule Rule', style: TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.w700)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Start Hour (0–23)', style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 12)),
              Slider(
                value: startHour.toDouble(),
                min: 0, max: 23, divisions: 23,
                activeColor: AnalysisColors.accentPrimary,
                label: '${startHour}:00',
                onChanged: (v) => setS(() => startHour = v.toInt()),
              ),
              Text('End Hour (0–23)', style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 12)),
              Slider(
                value: endHour.toDouble(),
                min: 0, max: 23, divisions: 23,
                activeColor: AnalysisColors.accentSecondary,
                label: '${endHour}:00',
                onChanged: (v) => setS(() => endHour = v.toInt()),
              ),
              const SizedBox(height: 8),
              Text('Apply Theme', style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 12)),
              const SizedBox(height: 8),
              DropdownButton<String>(
                value: selectedPreset,
                isExpanded: true,
                dropdownColor: AnalysisColors.layer3,
                style: TextStyle(color: AnalysisColors.textPrimary),
                underline: const SizedBox(),
                items: _presets.map((p) => DropdownMenuItem<String>(
                  value: p['key'] as String,
                  child: Text(p['name'] as String),
                )).toList(),
                onChanged: (v) => setS(() => selectedPreset = v ?? 'midnight'),
              ),
              const SizedBox(height: 8),
              Text(
                ThemeScheduleRule(startHour: startHour, endHour: endHour, presetKey: selectedPreset).timeLabel,
                style: TextStyle(color: AnalysisColors.accentPrimary, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AnalysisColors.textTertiary))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.accentPrimary),
              onPressed: () {
                state.addScheduleRule({'startHour': startHour, 'endHour': endHour, 'presetKey': selectedPreset});
                Navigator.pop(ctx);
              },
              child: Text('Add', style: TextStyle(color: AnalysisColors.textOnAccent, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  // ── THEME CODE CARD ─────────────────────────────────────────────────────────
  Widget _themeCodeCard(BuildContext context, AppState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AnalysisColors.layer2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AnalysisColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(color: AnalysisColors.accentPrimary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
              child: Icon(Icons.qr_code_2_rounded, color: AnalysisColors.accentPrimary, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Theme Code', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AnalysisColors.textPrimary)),
                Text('Share your exact theme — preset, font & colors', style: TextStyle(fontSize: 11, color: AnalysisColors.textTertiary)),
              ],
            )),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  final code = state.exportThemeCode();
                  Clipboard.setData(ClipboardData(text: code));
                  AppToast.show(context, 'Theme code copied to clipboard!', type: 'success');
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AnalysisColors.accentPrimary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AnalysisColors.accentPrimary.withValues(alpha: 0.3)),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.copy_rounded, color: AnalysisColors.accentPrimary, size: 16),
                    const SizedBox(width: 8),
                    Text('Export Code', style: TextStyle(color: AnalysisColors.accentPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
                  ]),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () => _showImportDialog(context, state),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AnalysisColors.layer3,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AnalysisColors.divider),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.download_rounded, color: AnalysisColors.textSecondary, size: 16),
                    const SizedBox(width: 8),
                    Text('Import Code', style: TextStyle(color: AnalysisColors.textSecondary, fontWeight: FontWeight.w600, fontSize: 13)),
                  ]),
                ),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  void _showImportDialog(BuildContext context, AppState state) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AnalysisColors.layer2,
        title: Text('Import Theme Code', style: TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Paste a theme code shared by another Life Ledger user:', style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 12, fontFamily: 'monospace'),
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Paste code here...',
                hintStyle: TextStyle(color: AnalysisColors.textTertiary),
                fillColor: AnalysisColors.layer3,
                filled: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AnalysisColors.textTertiary))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.accentPrimary),
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await state.importThemeCode(ctrl.text.trim());
              if (context.mounted) {
                AppToast.show(
                  context,
                  success ? 'Theme imported successfully!' : 'Invalid theme code.',
                  type: success ? 'success' : 'error',
                );
              }
            },
            child: Text('Apply', style: TextStyle(color: AnalysisColors.textOnAccent, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
