// 90-day program additions: an honest opening audit, a check-in every 15 days
// and a day-90 review next to where you started. Saved under cq_ keys so it
// travels in the export.
import 'dart:convert';
import 'package:flutter/material.dart';
import 'store.dart';
import 'theme.dart';

const _auditKey = 'cq_p90_audit';
const _reviewKey = 'cq_p90_review';
const _checkKey = 'cq_p90_checkins';

const auditQuestions = <(String, String)>[
  ('Where am I right now?', 'The honest version: money, health, emotions, what you actually do each day, and what you do just to feel busy.'),
  ('Where should I be?', 'The life you know you are capable of: your routine, income, health and how disciplined you want to be.'),
  ('How did I get here?', 'The decisions, patterns and excuses that led here, without blaming anyone else.'),
];

const checkInQuestions = <String>[
  'What have I done in the last 15 days to get closer to the life I want?',
  'What still holds me back?',
  'What will I change starting tomorrow?',
];

List<String> _list(Store p, String k) {
  try {
    return (jsonDecode(p.getString(k) ?? '[]') as List).map((e) => e.toString()).toList();
  } catch (_) {
    return [];
  }
}

Map<String, List<String>> _checkins(Store p) {
  try {
    final m = jsonDecode(p.getString(_checkKey) ?? '{}') as Map;
    return {for (final e in m.entries) '${e.key}': [for (final v in e.value as List) '$v']};
  } catch (_) {
    return {};
  }
}

List<int> dueCheckIns(Store p, int day) {
  final done = _checkins(p);
  return [for (var c = 15; c <= 90; c += 15) if (day >= c && !done.containsKey('$c')) c];
}

/// Shown on Today: prompts for the audit, a due check-in or the day-90 review.
class Program90Card extends StatelessWidget {
  final Store prefs;
  final int day;
  final VoidCallback onChanged;
  const Program90Card({super.key, required this.prefs, required this.day, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final audit = _list(prefs, _auditKey);
    final due = dueCheckIns(prefs, day);
    final review = _list(prefs, _reviewKey);
    String? title;
    String? sub;
    Future<void> Function()? go;
    if (audit.isEmpty) {
      title = 'Start with an honest audit';
      sub = 'Three questions about where you are, where you should be and how you got here. About 15 minutes.';
      go = () => openAnswers(context, prefs, end: false);
    } else if (day >= 90 && review.isEmpty) {
      title = 'Your day 90 review is ready';
      sub = 'Answer the audit again and see it next to where you started.';
      go = () => openAnswers(context, prefs, end: true);
    } else if (due.isNotEmpty) {
      title = 'Day ${due.first} check-in';
      sub = 'Three honest questions, about 5 minutes.';
      go = () => openCheckIn(context, prefs, due.first);
    }
    if (title == null) return const SizedBox.shrink();
    return Card(
      elevation: 0,
      color: tint(context, const Color(0xFFFFF8E6)),
      margin: const EdgeInsets.only(top: 10),
      child: ListTile(
        leading: const Icon(Icons.flag_outlined, color: Color(0xFFB7791F)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(sub!),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          await go!();
          onChanged();
        },
      ),
    );
  }
}

Future<void> openAnswers(BuildContext context, Store p, {required bool end}) async {
  final saved = await Navigator.push<List<String>>(
      context,
      MaterialPageRoute(
          builder: (_) => _AnswersPage(
                title: end ? 'Day 90 review' : 'Your honest audit',
                intro: end
                    ? 'Answer the same three questions again. Then compare with where you started.'
                    : 'Write the honest version. No sugarcoating and no blaming. Only you will see this.',
                questions: [for (final q in auditQuestions) q.$1],
                hints: [for (final q in auditQuestions) q.$2],
                initial: _list(p, end ? _reviewKey : _auditKey),
              )));
  if (saved != null) await p.setString(end ? _reviewKey : _auditKey, jsonEncode(saved));
}

Future<void> openCheckIn(BuildContext context, Store p, int c) async {
  final saved = await Navigator.push<List<String>>(
      context,
      MaterialPageRoute(
          builder: (_) => _AnswersPage(
                title: 'Day $c check-in',
                intro: 'Fifteen more days done. Be honest about what moved and what didn’t.',
                questions: checkInQuestions,
                hints: const ['', '', ''],
                initial: _checkins(p)['$c'] ?? const [],
              )));
  if (saved == null) return;
  final m = _checkins(p)..['$c'] = saved;
  await p.setString(_checkKey, jsonEncode(m));
}

/// Everything in one place: the audit, check-ins and the review.
class Program90Page extends StatefulWidget {
  final Store prefs;
  final int day;
  const Program90Page({super.key, required this.prefs, required this.day});
  @override
  State<Program90Page> createState() => _Program90PageState();
}

class _Program90PageState extends State<Program90Page> {
  Store get p => widget.prefs;

  Widget _qa(String q, String a) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(q, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(a.isEmpty ? '(left blank)' : a),
        ]),
      );

  Widget _box(List<Widget> kids) => Card(
        elevation: 0,
        color: cardBg(context),
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: kids)),
      );

  Future<void> _clear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear audit and check-ins?'),
        content: const Text('Use this when you start a new 90 days. It cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear')),
        ],
      ),
    );
    if (ok != true) return;
    for (final k in [_auditKey, _reviewKey, _checkKey]) {
      await p.remove(k);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final audit = _list(p, _auditKey);
    final review = _list(p, _reviewKey);
    final checks = _checkins(p);
    final keys = checks.keys.toList()..sort((a, b) => (int.tryParse(a) ?? 0) - (int.tryParse(b) ?? 0));
    return Scaffold(
      appBar: AppBar(title: const Text('Audit and check-ins'), actions: [
        IconButton(tooltip: 'Clear for a new 90 days', onPressed: _clear, icon: const Icon(Icons.delete_outline)),
      ]),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Text('Day ${widget.day} of 90. An honest audit to start, a check-in every 15 days and a review at the end.', style: const TextStyle(fontSize: 15, height: 1.4)),
        const SizedBox(height: 12),
        _box([
          const Text('Your starting point', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          if (audit.isEmpty) const Padding(padding: EdgeInsets.only(top: 6), child: Text('Not done yet.')),
          for (var i = 0; i < auditQuestions.length && audit.isNotEmpty; i++) _qa(auditQuestions[i].$1, i < audit.length ? audit[i] : ''),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: () async { await openAnswers(context, p, end: false); setState(() {}); }, child: Text(audit.isEmpty ? 'Start the audit' : 'Edit')),
        ]),
        _box([
          Text('Check-ins (${checks.length} of 6)', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          for (var c = 15; c <= 90; c += 15)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(checks.containsKey('$c') ? Icons.check_circle : (widget.day >= c ? Icons.radio_button_checked : Icons.circle_outlined), color: const Color(0xFF21877C)),
              title: Text('Day $c'),
              subtitle: Text(checks.containsKey('$c') ? 'Done. Tap to read or edit.' : (widget.day >= c ? 'Ready now' : 'Opens on day $c')),
              enabled: widget.day >= c || checks.containsKey('$c'),
              onTap: () async { await openCheckIn(context, p, c); setState(() {}); },
            ),
          for (final k in keys) ...[
            const Divider(),
            Text('Day $k', style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF21877C))),
            for (var i = 0; i < checkInQuestions.length; i++) _qa(checkInQuestions[i], i < checks[k]!.length ? checks[k]![i] : ''),
          ],
        ]),
        _box([
          const Text('Day 90 review', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          if (review.isEmpty)
            Padding(padding: const EdgeInsets.only(top: 6), child: Text(widget.day >= 90 ? 'Ready when you are.' : 'Opens on day 90.'))
          else
            for (var i = 0; i < auditQuestions.length; i++) ...[
              const SizedBox(height: 10),
              Text(auditQuestions[i].$1, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('Then: ${i < audit.length && audit[i].isNotEmpty ? audit[i] : '(blank)'}', style: const TextStyle(color: Colors.grey)),
              Text('Now: ${i < review.length && review[i].isNotEmpty ? review[i] : '(blank)'}'),
            ],
          if (widget.day >= 90) ...[
            const SizedBox(height: 8),
            OutlinedButton(onPressed: () async { await openAnswers(context, p, end: true); setState(() {}); }, child: Text(review.isEmpty ? 'Do the review' : 'Edit review')),
          ],
        ]),
      ]),
    );
  }
}

class _AnswersPage extends StatefulWidget {
  final String title, intro;
  final List<String> questions, hints, initial;
  const _AnswersPage({required this.title, required this.intro, required this.questions, required this.hints, required this.initial});
  @override
  State<_AnswersPage> createState() => _AnswersPageState();
}

class _AnswersPageState extends State<_AnswersPage> {
  late final List<TextEditingController> _c = [
    for (var i = 0; i < widget.questions.length; i++) TextEditingController(text: i < widget.initial.length ? widget.initial[i] : '')
  ];

  @override
  void dispose() {
    for (final c in _c) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: ListView(padding: const EdgeInsets.all(18), children: [
          Text(widget.intro, style: const TextStyle(fontSize: 15, height: 1.4)),
          for (var i = 0; i < widget.questions.length; i++) ...[
            const SizedBox(height: 18),
            Text(widget.questions[i], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            if (widget.hints[i].isNotEmpty) Text(widget.hints[i], style: const TextStyle(fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 8),
            TextField(controller: _c[i], minLines: 3, maxLines: 10, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(border: OutlineInputBorder())),
          ],
          const SizedBox(height: 20),
          FilledButton(onPressed: () => Navigator.pop(context, [for (final c in _c) c.text.trim()]), child: const Text('Save')),
        ]),
      );
}
