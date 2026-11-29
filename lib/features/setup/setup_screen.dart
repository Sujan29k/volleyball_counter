import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../state/app_controller.dart';
import '../../ui/common.dart';
import '../../ui/design.dart';
import '../match/match.dart';
import '../match/scoreboard_screen.dart';

class SetupScreen extends StatefulWidget {
  final AppController c;
  final VolleyMatch? rematch;
  const SetupScreen(this.c, {super.key, this.rematch});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _form = GlobalKey<FormState>();
  final _rng = Random();
  late TextEditingController _a, _b, _normal, _decider, _cap, _reminder;
  late bool _standard, _two, _capped, _remind;
  late int _best;
  int _serve = 0;
  late List<int> _colors;

  @override
  void initState() {
    super.initState();
    final r = widget.rematch?.rules ?? widget.c.custom;
    _standard = widget.rematch?.rules.standard ?? true;
    _best = r.bestOf;
    _two = r.winByTwo;
    _capped = r.cap != null;
    _remind = r.endChange != null;
    _a = TextEditingController(text: widget.rematch?.names[0] ?? 'Team A');
    _b = TextEditingController(text: widget.rematch?.names[1] ?? 'Team B');
    _normal = TextEditingController(text: '${r.target}');
    _decider = TextEditingController(text: '${r.decider}');
    _cap = TextEditingController(text: '${r.cap ?? 25}');
    _reminder = TextEditingController(
      text: '${r.endChange ?? (r.decider / 2).ceil()}',
    );
    _colors = List.of(
      widget.rematch?.colors ?? [teamPalette[0].value, teamPalette[1].value],
    );
  }

  @override
  void dispose() {
    for (final t in [_a, _b, _normal, _decider, _cap, _reminder]) {
      t.dispose();
    }
    super.dispose();
  }

  MatchRules get _rules => _standard
      ? MatchRules.standardIndoor
      : MatchRules(
          standard: false,
          bestOf: _best,
          target: int.tryParse(_normal.text) ?? 0,
          decider: int.tryParse(_decider.text) ?? 0,
          winByTwo: _two,
          cap: _capped ? int.tryParse(_cap.text) ?? 0 : null,
          endChange: _best > 1 && _remind
              ? int.tryParse(_reminder.text) ?? 0
              : null,
        );

  void _applyPreset(MatchRules preset) {
    setState(() {
      _standard = preset.standard;
      _best = preset.bestOf;
      _two = preset.winByTwo;
      _capped = preset.cap != null;
      _remind = preset.endChange != null;
      _normal.text = '${preset.target}';
      _decider.text = '${preset.decider}';
      if (preset.cap != null) _cap.text = '${preset.cap}';
      if (preset.endChange != null) _reminder.text = '${preset.endChange}';
    });
  }

  void _coinToss() {
    final winner = _rng.nextInt(2);
    setState(() => _serve = winner);
    if (widget.c.haptics) HapticFeedback.selectionClick();
    final name = winner == 0 ? _a.text.trim() : _b.text.trim();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            'Coin toss: ${name.isEmpty ? (winner == 0 ? 'Team A' : 'Team B') : name} serves first',
          ),
        ),
      );
  }

  Widget _numberField(
    String label,
    TextEditingController controller, {
    bool suggest = false,
  }) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      keyboardType: TextInputType.number,
      validator: (v) => (int.tryParse(v ?? '') ?? 0) < 1
          ? 'Enter a positive whole number'
          : null,
      onChanged: (_) => setState(() {
        if (suggest) {
          _reminder.text = '${((int.tryParse(controller.text) ?? 1) / 2).ceil()}';
        }
      }),
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.c,
    builder: (context, _) {
      final rules = _rules;
      final validationError = rules.validate();
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.rematch == null ? 'New match' : 'Rematch'),
        ),
        body: Form(
          key: _form,
          child: PageBody(
            children: [
              const SectionLabel('Match setup', color: electric),
              const SizedBox(height: 6),
              Text(
                'Make it your match',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 18),

              // Format selector
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: true,
                    icon: Icon(Icons.verified_outlined, size: 16),
                    label: Text('Standard indoor'),
                  ),
                  ButtonSegment(
                    value: false,
                    icon: Icon(Icons.tune_rounded, size: 16),
                    label: Text('Custom friendly'),
                  ),
                ],
                selected: {_standard},
                onSelectionChanged: (s) => setState(() => _standard = s.first),
              ),
              const SizedBox(height: 20),

              // Teams section
              const SectionLabel('Teams & jersey colors'),
              const SizedBox(height: 10),
              for (int team = 0; team < 2; team++) ...[
                _TeamSetupCard(
                  label: 'Team ${team == 0 ? 'A' : 'B'}',
                  controller: team == 0 ? _a : _b,
                  selectedColor: _colors[team],
                  onNameChanged: () => setState(() {}),
                  onColorSelected: (color) =>
                      setState(() => _colors[team] = color),
                ),
                const SizedBox(height: 12),
              ],

              const SizedBox(height: 8),

              // First serve + coin toss
              Row(
                children: [
                  const Expanded(
                    child: SectionLabel('First serve (after the toss)'),
                  ),
                  TextButton.icon(
                    onPressed: _coinToss,
                    icon: const Icon(Icons.casino_outlined, size: 16),
                    label: const Text('Coin toss'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  for (int team = 0; team < 2; team++) ...[
                    if (team == 1) const SizedBox(width: 10),
                    Expanded(
                      child: _ServeOptionTile(
                        teamCode: team == 0 ? 'A' : 'B',
                        name: (team == 0 ? _a.text : _b.text).trim().isEmpty
                            ? 'Team ${team == 0 ? 'A' : 'B'}'
                            : (team == 0 ? _a.text : _b.text).trim(),
                        color: Color(_colors[team]),
                        selected: _serve == team,
                        onTap: () => setState(() => _serve = team),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 20),

              // Custom rules card
              if (!_standard) ...[
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SectionLabel(
                        'Custom rules · Friendly match',
                        color: amber,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ActionChip(
                            label: const Text('Short 15'),
                            onPressed: () =>
                                _applyPreset(MatchRules.shortFriendly),
                          ),
                          ActionChip(
                            label: const Text('Beach 21'),
                            onPressed: () => _applyPreset(MatchRules.beach21),
                          ),
                          ActionChip(
                            label: const Text('Single set 25'),
                            onPressed: () => _applyPreset(MatchRules.singleSet),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Match length',
                        style: TextStyle(
                          color: muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<int>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(value: 1, label: Text('Best of 1')),
                          ButtonSegment(value: 3, label: Text('Best of 3')),
                          ButtonSegment(value: 5, label: Text('Best of 5')),
                        ],
                        selected: {_best},
                        onSelectionChanged: (s) =>
                            setState(() => _best = s.first),
                      ),
                      _numberField(
                        'Normal-set target (e.g. 11, 15, 21, 25)',
                        _normal,
                      ),
                      if (_best > 1)
                        _numberField(
                          'Deciding-set target',
                          _decider,
                          suggest: true,
                        ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Win by 2'),
                        subtitle: const Text(
                          'Reach the target AND lead by 2. When off, first to the target wins.',
                        ),
                        value: _two,
                        onChanged: (v) => setState(() => _two = v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Maximum score cap'),
                        subtitle: const Text(
                          'First to the cap wins, even with a one-point lead.',
                        ),
                        value: _capped,
                        onChanged: (v) => setState(() => _capped = v),
                      ),
                      if (_capped)
                        _numberField(
                          'Cap (at least all applicable targets)',
                          _cap,
                        ),
                      if (_best > 1) ...[
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Decider end-change reminder'),
                          subtitle: const Text(
                            'Suggested: half the deciding target, rounded up.',
                          ),
                          value: _remind,
                          onChanged: (v) => setState(() => _remind = v),
                        ),
                        if (_remind)
                          _numberField('Remind at this many points', _reminder),
                      ],
                      const SizedBox(height: 6),
                      const Text(
                        'A decider is used only when both teams are one set from winning. Best of 1 uses the normal target.',
                        style: TextStyle(color: muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Rule summary card
              SurfaceCard(
                backgroundColor: elevated.withValues(alpha: 0.45),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _standard
                              ? Icons.verified_rounded
                              : Icons.tune_rounded,
                          size: 16,
                          color: _standard ? electric : amber,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _standard
                                ? 'Standard indoor rules'
                                : 'Custom friendly rules',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      rules.summary,
                      style: const TextStyle(color: muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
              if (validationError != null) ...[
                const SizedBox(height: 10),
                Text(
                  validationError,
                  style: const TextStyle(color: coral, fontSize: 13),
                ),
              ],
              SaveError(widget.c),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: ink,
            border: Border(top: BorderSide(color: borderSubtle)),
          ),
          child: SafeArea(
            top: false,
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: widget.c.busy
                          ? null
                          : () async {
                              if (!_form.currentState!.validate() ||
                                  rules.validate() != null) {
                                return;
                              }
                              final now = DateTime.now();
                              final m = VolleyMatch(
                                id: '${now.microsecondsSinceEpoch}',
                                createdAt: now.toIso8601String(),
                                names: [_a.text.trim(), _b.text.trim()],
                                colors: List.of(_colors),
                                rules: rules,
                                initialServer: _serve,
                              );
                              if (await widget.c.create(m) && context.mounted) {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ScoreboardScreen(widget.c),
                                  ),
                                );
                              }
                            },
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Start match'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _TeamSetupCard extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final int selectedColor;
  final VoidCallback onNameChanged;
  final ValueChanged<int> onColorSelected;

  const _TeamSetupCard({
    required this.label,
    required this.controller,
    required this.selectedColor,
    required this.onNameChanged,
    required this.onColorSelected,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Color(selectedColor);
    return SurfaceCard(
      borderColor: accent.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  color: accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: controller,
            maxLength: 40,
            decoration: InputDecoration(
              labelText: '$label name',
              counterText: '',
            ),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Enter a team name' : null,
            onChanged: (_) => onNameChanged(),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              for (final option in teamPalette)
                Semantics(
                  label: '$label color ${option.name}',
                  selected: selectedColor == option.value,
                  button: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => onColorSelected(option.value),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(option.value).withValues(alpha: 0.18),
                        border: Border.all(
                          color: selectedColor == option.value
                              ? Color(option.value)
                              : borderSubtle,
                          width: selectedColor == option.value ? 2.5 : 1,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          selectedColor == option.value
                              ? Icons.check_rounded
                              : Icons.circle,
                          size: selectedColor == option.value ? 18 : 14,
                          color: Color(option.value),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ServeOptionTile extends StatelessWidget {
  final String teamCode;
  final String name;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _ServeOptionTile({
    required this.teamCode,
    required this.name,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? color.withValues(alpha: 0.15) : panel,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(
        color: selected ? color : borderSubtle,
        width: selected ? 1.8 : 1,
      ),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.sports_volleyball
                  : Icons.radio_button_unchecked,
              size: 18,
              color: selected ? color : muted,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$teamCode · $name',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: selected ? chalk : muted,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
