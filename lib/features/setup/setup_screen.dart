import 'package:flutter/material.dart';
import '../../state/app_controller.dart';
import '../../ui/common.dart';
import '../../ui/design.dart';
import '../match/match.dart';
import '../match/scoreboard_screen.dart';
import 'widgets/coin_toss.dart';

class SetupScreen extends StatefulWidget {
  final AppController c;
  final VolleyMatch? rematch;
  const SetupScreen(this.c, {super.key, this.rematch});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _form = GlobalKey<FormState>();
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
          _reminder.text =
              '${((int.tryParse(controller.text) ?? 1) / 2).ceil()}';
        }
      }),
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.c,
    builder: (context, _) {
      final p = context.palette;
      final rules = _rules;
      final validationError = rules.validate();
      final nameA = _a.text.trim().isEmpty ? 'Team A' : _a.text.trim();
      final nameB = _b.text.trim().isEmpty ? 'Team B' : _b.text.trim();

      return Scaffold(
        appBar: AppBar(
          title: Text(widget.rematch == null ? 'New match' : 'Rematch'),
        ),
        body: Form(
          key: _form,
          child: PageBody(
            children: [
              // Format choice
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: true, label: Text('Standard')),
                  ButtonSegment(value: false, label: Text('Custom')),
                ],
                selected: {_standard},
                onSelectionChanged: (s) => setState(() => _standard = s.first),
              ),
              const SizedBox(height: 20),

              // Teams
              for (int team = 0; team < 2; team++) ...[
                TextFormField(
                  controller: team == 0 ? _a : _b,
                  maxLength: 40,
                  decoration: InputDecoration(
                    labelText: 'Team ${team == 0 ? 'A' : 'B'}',
                    counterText: '',
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Enter a team name' : null,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    for (final option in teamPalette)
                      Semantics(
                        label:
                            'Team ${team == 0 ? 'A' : 'B'} color ${option.name}',
                        selected: _colors[team] == option.value,
                        button: true,
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _colors[team] = option.value),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(option.value),
                            ),
                            child: _colors[team] == option.value
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 18,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
              ],

              // Centered, larger Coin Toss & First Serve card
              GroupedCard(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'First serve toss',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: CoinToss(
                        names: [nameA, nameB],
                        colors: _colors,
                        selected: _serve,
                        haptics: widget.c.haptics,
                        size: 96,
                        onResult: (winner) => setState(() => _serve = winner),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SegmentedButton<int>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: 0,
                          label: Text(nameA, overflow: TextOverflow.ellipsis),
                        ),
                        ButtonSegment(
                          value: 1,
                          label: Text(nameB, overflow: TextOverflow.ellipsis),
                        ),
                      ],
                      selected: {_serve},
                      onSelectionChanged: (s) =>
                          setState(() => _serve = s.first),
                    ),
                  ],
                ),
              ),

              // Custom rules (only when needed)
              if (!_standard) ...[
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 20),
                Text(
                  'Match length',
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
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
                  onSelectionChanged: (s) => setState(() => _best = s.first),
                ),
                _numberField('Set target (e.g. 15, 21, 25)', _normal),
                if (_best > 1)
                  _numberField('Deciding-set target', _decider, suggest: true),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Win by 2'),
                  value: _two,
                  onChanged: (v) => setState(() => _two = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Score cap'),
                  value: _capped,
                  onChanged: (v) => setState(() => _capped = v),
                ),
                if (_capped) _numberField('Maximum score cap', _cap),
                if (_best > 1) ...[
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Decider court-change reminder'),
                    value: _remind,
                    onChanged: (v) => setState(() => _remind = v),
                  ),
                  if (_remind) _numberField('Remind at points', _reminder),
                ],
              ],

              const SizedBox(height: 18),
              Text(
                rules.summary,
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textMuted, fontSize: 13),
              ),
              if (validationError != null) ...[
                const SizedBox(height: 8),
                Text(
                  validationError,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.danger, fontSize: 13),
                ),
              ],
              SaveError(widget.c),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: p.background,
            border: Border(top: BorderSide(color: p.hairline)),
          ),
          child: SafeArea(
            top: false,
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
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
                      child: const Text('Start match'),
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
