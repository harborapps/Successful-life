// Get unstuck: rewrite a limiting belief, a daily discomfort challenge, a
// hesitation audit and an accountability check-in. Saved under cq_ keys so it
// travels in the export.
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'goal_actions.dart';
import 'store.dart';
import 'theme.dart';

const _teal = Color(0xFF21877C);

String _dk(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

List<Map<String, dynamic>> _readList(Store p, String k) {
  try {
    return [for (final e in jsonDecode(p.getString(k) ?? '[]') as List) Map<String, dynamic>.from(e as Map)];
  } catch (_) {
    return [];
  }
}

Future<void> _writeList(Store p, String k, List<Map<String, dynamic>> v) => p.setString(k, jsonEncode(v));

Widget _box(BuildContext context, List<Widget> kids) => Card(
      elevation: 0,
      color: cardBg(context),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: kids)),
    );

// ---------------- Limiting beliefs ----------------

/// (belief, why it isn't the whole truth, a realistic rewrite to start from)
const commonBeliefs = <(String, String, String)>[
  ('I don’t have enough time', 'Most people have some time; it is just spent on autopilot. Small blocks add up.', 'I have 15 minutes a day for what matters most, and I can protect them.'),
  ('I’m too old to start something new', 'People learn skills, change careers and get fit at every age. Starting later just means starting now.', 'I can start now and make steady progress for years.'),
  ('I’ve failed before, so I’ll fail again', 'Past attempts teach you what to change. Most skills come after several failures.', 'Each past attempt taught me something I can use this time.'),
  ('My past will always hold me back', 'Your past shaped you, but it also gave you experience others don’t have.', 'My past is part of my story, not the end of it.'),
  ('I don’t have the resources', 'You rarely need everything at the start. Most things begin with what is already at hand.', 'I can start with what I have and find the next piece when I need it.'),
  ('No big progress means I’m failing', 'Real change is mostly small, boring steps that only look big looking back.', 'Small steps done often are progress.'),
  ('Others are so far ahead of me', 'You see their highlights, not their starting point or their struggles.', 'I measure myself against who I was last month.'),
  ('My situation is someone else’s fault', 'Others may have played a part, but waiting for them to fix it keeps you stuck.', 'Whatever caused it, what I do next is up to me.'),
  ('I don’t deserve good things', 'Worth isn’t earned by being perfect. This belief often leads to quietly sabotaging yourself.', 'I am allowed to want good things and work toward them.'),
  ('I worry too much about what people think', 'Most people are busy thinking about themselves. Their opinion changes nothing you can’t handle.', 'What matters most is whether I respect how I acted.'),
  ('I should be perfect, and I’m hard on myself when I’m not', 'Harsh self-criticism tends to make people give up. Self-compassion helps them try again.', 'I can hold myself to a standard and still treat myself like a friend.'),
  ('I have to do everything myself', 'Asking for help is how most things actually get done.', 'Asking for help is a strength, and I will ask this week.'),
  ('I’m not smart enough', 'Most skills are learned through practice, not born.', 'I can learn this one step at a time.'),
  ('I’m not ready yet', 'Readiness usually comes after you start, not before.', 'I can start small now and get ready along the way.'),
];

class BeliefsPage extends StatefulWidget {
  final Store prefs;
  const BeliefsPage({super.key, required this.prefs});
  @override
  State<BeliefsPage> createState() => _BeliefsPageState();
}

class _BeliefsPageState extends State<BeliefsPage> {
  Store get p => widget.prefs;
  static const _key = 'cq_beliefs';

  Future<void> _open({Map<String, dynamic>? existing, int? index, String belief = '', String rewrite = ''}) async {
    final saved = await Navigator.push<Map<String, dynamic>>(
        context, MaterialPageRoute(builder: (_) => _BeliefEditor(prefs: p, existing: existing, belief: belief, rewriteHint: rewrite)));
    if (saved == null) return;
    final list = _readList(p, _key);
    if (index != null) {
      if (saved['__delete'] == true) {
        list.removeAt(index);
      } else {
        list[index] = saved;
      }
    } else {
      list.insert(0, saved);
    }
    await _writeList(p, _key, list);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final mine = _readList(p, _key);
    return Scaffold(
      appBar: AppBar(title: const Text('Rewrite a belief')),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _open(), icon: const Icon(Icons.edit), label: const Text('Write my own')),
      body: ListView(padding: const EdgeInsets.fromLTRB(18, 18, 18, 90), children: [
        const Text('A limiting belief is a thought that sounds like a fact and keeps you stuck. Pick one, look at the evidence on both sides, rewrite it into something realistic, then test it with one small action.',
            style: TextStyle(fontSize: 15, height: 1.4)),
        const SizedBox(height: 4),
        const Text('Aim for realistic, not positive-sounding. A rewrite you can believe works better than one you can’t.', style: TextStyle(fontSize: 12, color: Colors.grey)),
        if (mine.isNotEmpty) ...[
          const Padding(padding: EdgeInsets.only(top: 18, bottom: 6), child: Text('Your rewrites', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
          for (var i = 0; i < mine.length; i++)
            Card(
              elevation: 0,
              color: tint(context, const Color(0xFFE8F4F2)),
              child: ListTile(
                title: Text('${mine[i]['rewrite'] ?? ''}'.isEmpty ? '${mine[i]['belief']}' : '${mine[i]['rewrite']}', style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('Instead of: ${mine[i]['belief']}'),
                onTap: () => _open(existing: mine[i], index: i),
              ),
            ),
        ],
        const Padding(padding: EdgeInsets.only(top: 18, bottom: 6), child: Text('Common ones', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
        for (final b in commonBeliefs)
          Card(
            elevation: 0,
            color: cardBg(context),
            child: ListTile(
              title: Text('“${b.$1}”', style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(b.$2),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(belief: b.$1, rewrite: b.$3),
            ),
          ),
      ]),
    );
  }
}

class _BeliefEditor extends StatefulWidget {
  final Store prefs;
  final Map<String, dynamic>? existing;
  final String belief, rewriteHint;
  const _BeliefEditor({required this.prefs, this.existing, this.belief = '', this.rewriteHint = ''});
  @override
  State<_BeliefEditor> createState() => _BeliefEditorState();
}

class _BeliefEditorState extends State<_BeliefEditor> {
  late final e = widget.existing ?? const {};
  late final _belief = TextEditingController(text: '${e['belief'] ?? widget.belief}');
  late final _for = TextEditingController(text: '${e['for'] ?? ''}');
  late final _against = TextEditingController(text: '${e['against'] ?? ''}');
  late final _rewrite = TextEditingController(text: '${e['rewrite'] ?? ''}');
  late final _action = TextEditingController(text: '${e['action'] ?? ''}');

  @override
  void dispose() {
    for (final c in [_belief, _for, _against, _rewrite, _action]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _field(String label, String help, TextEditingController c, {int lines = 3, String hint = ''}) => Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          Text(help, style: const TextStyle(fontSize: 13, color: Colors.grey)),
          const SizedBox(height: 6),
          TextField(controller: c, minLines: 1, maxLines: lines, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(border: const OutlineInputBorder(), hintText: hint)),
        ]),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Rewrite it'), actions: [
          if (widget.existing != null)
            IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete_outline), onPressed: () => Navigator.pop(context, {'__delete': true})),
        ]),
        body: ListView(padding: const EdgeInsets.all(18), children: [
          _field('1. The belief', 'Write it the way it sounds in your head.', _belief, lines: 2),
          _field('2. Evidence it’s true', 'Be fair. What actually supports it?', _for),
          _field('3. Evidence it’s not the whole truth', 'Times it wasn’t true, things it ignores, what a friend would say.', _against),
          _field('4. A realistic rewrite', 'Something you can actually believe.', _rewrite, hint: widget.rewriteHint),
          if (widget.rewriteHint.isNotEmpty && _rewrite.text.isEmpty)
            Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: () => setState(() => _rewrite.text = widget.rewriteHint), child: const Text('Use the example'))),
          _field('5. One small action that tests it', 'Something you can do this week.', _action, lines: 2),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () {
                if (_action.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Write the action first.')));
                } else {
                  addToGoalsSheet(context, widget.prefs, _action.text.trim(), note: 'Testing: ${_rewrite.text.trim()}', area: 'emotional');
                }
              },
              icon: const Icon(Icons.add_task),
              label: const Text('Add the action to my goals'),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              if (_belief.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Write the belief first.')));
                return;
              }
              Navigator.pop(context, {
                      'd': e['d'] ?? _dk(DateTime.now()),
                      'belief': _belief.text.trim(),
                      'for': _for.text.trim(),
                      'against': _against.text.trim(),
                      'rewrite': _rewrite.text.trim(),
                      'action': _action.text.trim(),
                    });
            },
            child: const Text('Save'),
          ),
        ]),
      );
}

// ---------------- Daily discomfort ----------------

const discomforts = <String>[
  'End your shower with 30 seconds of cold water',
  'Start the task you have been dreading, for 10 minutes',
  'Speak up first in a conversation or meeting',
  'Go one hour with your phone in another room',
  'Take the stairs everywhere today',
  'Ask a stranger a simple question',
  'Eat a meal with no screen',
  'Make the phone call you have been avoiding',
  'Do 20 push-ups or squats right now',
  'Say no to something you would normally say yes to out of guilt',
  'Ask someone for honest feedback on something you made',
  'Walk somewhere you would normally drive',
  'Sit in silence for 10 minutes',
  'Get up 20 minutes earlier than usual',
  'Skip sugar for the whole day',
  'Clean the area you have been ignoring',
  'Give someone a sincere compliment face to face',
  'Write down a goal you’ve been embarrassed to say, and tell one person',
  'Do one thing you have put off for over a month',
  'Go for a walk without headphones',
  'Admit a mistake to someone before they find it',
  'Try a food or activity you have never done',
  'Hold a plank as long as you can',
  'Send the message you have been drafting in your head',
  'Spend the evening with no social media at all',
  'Ask for help with something you normally do alone',
  'Read 20 pages of something challenging',
  'Stretch for 10 minutes, even the parts that are tight',
  'Go to bed on time, even if you want to stay up',
  'Sit with boredom for 15 minutes without reaching for your phone',
];

class DiscomfortPage extends StatefulWidget {
  final Store prefs;
  const DiscomfortPage({super.key, required this.prefs});
  @override
  State<DiscomfortPage> createState() => _DiscomfortPageState();
}

class _DiscomfortPageState extends State<DiscomfortPage> {
  Store get p => widget.prefs;
  static const _logKey = 'cq_discomfort';
  late int _pick = (DateTime.now().difference(DateTime(2026)).inDays) % discomforts.length;

  Map<String, String> _log() {
    try {
      return Map<String, String>.from((jsonDecode(p.getString(_logKey) ?? '{}') as Map).map((k, v) => MapEntry('$k', '$v')));
    } catch (_) {
      return {};
    }
  }

  @override
  Widget build(BuildContext context) {
    final log = _log();
    final today = _dk(DateTime.now());
    final doneToday = log.containsKey(today);
    var streak = 0;
    var d = DateTime.now();
    if (!doneToday) d = d.subtract(const Duration(days: 1));
    while (log.containsKey(_dk(d))) {
      streak++;
      d = d.subtract(const Duration(days: 1));
    }
    final keys = log.keys.toList()..sort((a, b) => b.compareTo(a));
    return Scaffold(
      appBar: AppBar(title: const Text('Daily discomfort')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        const Text('Do one small, deliberately uncomfortable thing a day. Each one is proof that you can do hard things, and that makes the next hard thing easier.', style: TextStyle(fontSize: 15, height: 1.4)),
        const SizedBox(height: 4),
        const Text('Keep it safe. Skip anything that conflicts with your health or medical advice.', style: TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: tint(context, const Color(0xFFE8F4F2)), borderRadius: BorderRadius.circular(14)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(doneToday ? 'DONE TODAY' : 'TODAY’S CHALLENGE', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _teal)),
            const SizedBox(height: 6),
            Text(doneToday ? log[today]! : discomforts[_pick], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, height: 1.3)),
          ]),
        ),
        const SizedBox(height: 10),
        if (!doneToday)
          Row(children: [
            Expanded(
                child: FilledButton.icon(
                    onPressed: () async {
                      final l = _log()..[today] = discomforts[_pick];
                      await p.setString(_logKey, jsonEncode(l));
                      setState(() {});
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('I did it'))),
            const SizedBox(width: 8),
            OutlinedButton.icon(
                onPressed: () => setState(() {
                      var n = Random().nextInt(discomforts.length);
                      if (n == _pick) n = (n + 1) % discomforts.length;
                      _pick = n;
                    }),
                icon: const Icon(Icons.refresh),
                label: const Text('Another')),
          ])
        else
          TextButton(
              onPressed: () async {
                final l = _log()..remove(today);
                await p.setString(_logKey, jsonEncode(l));
                setState(() {});
              },
              child: const Text('Undo')),
        const SizedBox(height: 8),
        Text('Streak: $streak day${streak == 1 ? '' : 's'}  ·  ${log.length} total', style: const TextStyle(color: Colors.grey)),
        if (keys.isNotEmpty) ...[
          const Padding(padding: EdgeInsets.only(top: 18, bottom: 6), child: Text('Done so far', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
          for (final k in keys.take(30)) ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: const Icon(Icons.check_circle, color: _teal), title: Text(log[k]!), subtitle: Text(k)),
        ],
      ]),
    );
  }
}

// ---------------- Hesitation audit ----------------

class HesitationPage extends StatefulWidget {
  final Store prefs;
  const HesitationPage({super.key, required this.prefs});
  @override
  State<HesitationPage> createState() => _HesitationPageState();
}

class _HesitationPageState extends State<HesitationPage> {
  Store get p => widget.prefs;
  static const _key = 'cq_putoff';
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final t = _c.text.trim();
    if (t.isEmpty) return;
    final l = _readList(p, _key)..add({'t': t, 'added': _dk(DateTime.now()), 'started': ''});
    await _writeList(p, _key, l);
    _c.clear();
    setState(() {});
  }

  Future<void> _start(int i) async {
    final l = _readList(p, _key);
    final step = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final s = TextEditingController();
        return AlertDialog(
          title: const Text('Smallest first step?'),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('For "${l[i]['t']}", what could you do in the next five minutes? Open the file, write the first line, find the number.'),
            const SizedBox(height: 10),
            TextField(controller: s, autofocus: true, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(border: OutlineInputBorder())),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, s.text.trim().isEmpty ? 'Started' : s.text.trim()), child: const Text('I did it')),
          ],
        );
      },
    );
    if (step == null) return;
    l[i]['started'] = _dk(DateTime.now());
    l[i]['step'] = step;
    await _writeList(p, _key, l);
    setState(() {});
  }

  Future<void> _remove(int i) async {
    final l = _readList(p, _key)..removeAt(i);
    await _writeList(p, _key, l);
    setState(() {});
  }

  int _daysWaiting(String added) {
    final d = DateTime.tryParse(added);
    return d == null ? 0 : DateTime.now().difference(d).inDays;
  }

  @override
  Widget build(BuildContext context) {
    final l = _readList(p, _key);
    final waiting = [for (var i = 0; i < l.length; i++) if ('${l[i]['started']}'.isEmpty) i];
    final started = [for (var i = 0; i < l.length; i++) if ('${l[i]['started']}'.isNotEmpty) i];
    return Scaffold(
      appBar: AppBar(title: const Text('Hesitation audit')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        const Text('The longer you wait, the louder the excuses get. List what you have been putting off. Then pick one and do the smallest piece within five minutes of deciding.', style: TextStyle(fontSize: 15, height: 1.4)),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: TextField(controller: _c, textCapitalization: TextCapitalization.sentences, onSubmitted: (_) => _add(), decoration: const InputDecoration(hintText: 'Something I keep putting off', border: OutlineInputBorder()))),
          const SizedBox(width: 8),
          IconButton.filled(onPressed: _add, icon: const Icon(Icons.add)),
        ]),
        if (waiting.isNotEmpty) ...[
          const Padding(padding: EdgeInsets.only(top: 18, bottom: 6), child: Text('Waiting on you', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
          for (final i in waiting)
            Card(
              elevation: 0,
              color: cardBg(context),
              child: ListTile(
                title: Text('${l[i]['t']}'),
                subtitle: Text(_daysWaiting('${l[i]['added']}') == 0 ? 'Added today' : 'Waiting ${_daysWaiting('${l[i]['added']}')} days'),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  FilledButton.tonal(onPressed: () => _start(i), child: const Text('Start')),
                  IconButton(tooltip: 'Remove', onPressed: () => _remove(i), icon: const Icon(Icons.close)),
                ]),
              ),
            ),
        ],
        if (started.isNotEmpty) ...[
          const Padding(padding: EdgeInsets.only(top: 18, bottom: 6), child: Text('Started', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
          for (final i in started.reversed)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.play_circle, color: _teal),
              title: Text('${l[i]['t']}'),
              subtitle: Text('${l[i]['started']} · ${l[i]['step'] ?? ''}'),
              trailing: IconButton(
                  tooltip: 'Add the rest to my goals',
                  icon: const Icon(Icons.add_task),
                  onPressed: () => addToGoalsSheet(context, p, '${l[i]['t']}', note: 'Already started: ${l[i]['step'] ?? ''}')),
              onLongPress: () => _remove(i),
            ),
          const Text('Long-press to remove. Tap + to turn the rest into a goal.', style: TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ]),
    );
  }
}

// ---------------- Accountability ----------------

class AccountabilityPage extends StatefulWidget {
  final Store prefs;
  const AccountabilityPage({super.key, required this.prefs});
  @override
  State<AccountabilityPage> createState() => _AccountabilityPageState();
}

class _AccountabilityPageState extends State<AccountabilityPage> {
  Store get p => widget.prefs;
  static const _key = 'cq_accountability';

  Map<String, dynamic> _data() {
    try {
      return Map<String, dynamic>.from(jsonDecode(p.getString(_key) ?? '{}') as Map);
    } catch (_) {
      return {};
    }
  }

  List<String> _openGoals() {
    try {
      final l = jsonDecode(p.getString('goals') ?? '[]') as List;
      return [for (final g in l) if ((g as Map)['done'] != true) '${g['title']}'];
    } catch (_) {
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _data();
    final goals = _openGoals();
    final last = DateTime.tryParse('${d['last'] ?? ''}');
    final days = last == null ? null : DateTime.now().difference(last).inDays;
    final sent = (d['sent'] ?? 0) as int;
    final msg = StringBuffer('My goals this week:\n');
    for (final g in goals.take(5)) {
      msg.writeln('• $g');
    }
    msg.write('\nCan you check in with me at the end of the week and ask how I did?');
    return Scaffold(
      appBar: AppBar(title: const Text('Accountability')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        const Text('People are far more likely to follow through when someone else knows what they committed to and checks in. Pick one person you respect who will be honest with you.',
            style: TextStyle(fontSize: 15, height: 1.4)),
        const SizedBox(height: 14),
        _box(context, [
          const Text('How it works', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          for (final s in [
            'Choose someone who will be honest, not just nice. Someone who is a step ahead of you is even better.',
            'Once a week, send them your goals.',
            'Ask them to check in at the end of the week.',
            'Report back honestly, including what you missed.',
            'Offer to do the same for them.',
          ])
            Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('• $s')),
        ]),
        _box(context, [
          const Text('This week’s message', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          if (goals.isEmpty) const Text('Add a few goals under Today > Goals first, then come back.') else Text(msg.toString()),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: goals.isEmpty
                ? null
                : () async {
                    await Share.share(msg.toString());
                    await p.setString(_key, jsonEncode({'last': DateTime.now().toIso8601String(), 'sent': sent + 1}));
                    if (mounted) setState(() {});
                  },
            icon: const Icon(Icons.ios_share),
            label: const Text('Send to my accountability partner'),
          ),
          const SizedBox(height: 6),
          Text(
              days == null ? 'Not sent yet.' : 'Last sent ${days == 0 ? 'today' : '$days day${days == 1 ? '' : 's'} ago'} · $sent week${sent == 1 ? '' : 's'} so far${days != null && days >= 7 ? ' · time to send this week’s' : ''}',
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ]),
      ]),
    );
  }
}
