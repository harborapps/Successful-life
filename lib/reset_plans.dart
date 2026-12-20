// Step-by-step reset plans (moved from Spark, Dec 2026). Ticked steps are
// saved on this device under cq_plan_<id> so they travel in the export.
import 'dart:convert';
import 'package:flutter/material.dart';
import 'goal_actions.dart';
import 'planner.dart';
import 'store.dart';

class PlanSection {
  final String heading;
  final List<String> steps;
  const PlanSection(this.heading, this.steps);
}

class ResetPlan {
  final String id;
  final String title;
  final String blurb;
  final List<PlanSection> sections;
  const ResetPlan(this.id, this.title, this.blurb, this.sections);
}

/// A simple daily routine that can be added to Goals as repeating goals.
const routineSet = <(String, String)>[
  ('Phone-free first 30–60 minutes', 'Water, daylight, a little movement. Your first win comes from you.'),
  ('One task done before breakfast', 'Chosen last night, under 20 minutes.'),
  ('Move my body', 'A walk, a workout or a stretch. 10 minutes counts.'),
  ('Deep work block', 'Phone out of reach, one task, a timer on.'),
  ('Earn rewards, don\'t take them early', 'The good stuff comes after the work.'),
  ('Night audit', 'Today I finished… My hardest moment was… Tomorrow I will…'),
];

Future<int> addRoutineSet(Store p) async {
  final existing = (jsonDecode(p.getString('goals') ?? '[]') as List).map((g) => '${(g as Map)['title']}').toSet();
  var n = 0;
  for (final r in routineSet) {
    if (existing.contains(r.$1)) continue;
    await addGoal(p, title: r.$1, note: r.$2, rep: 'daily', area: 'physical');
    n++;
  }
  return n;
}

const resetPlans = <ResetPlan>[
  ResetPlan('weekend', 'One-weekend reset',
      'No January, no 90-day challenge. One focused weekend to clear your head and set up the week.', [
    PlanSection('Friday night', [
      'Clear and clean the room you wake up in',
      'Brain dump: write down everything on your mind',
    ]),
    PlanSection('Saturday', [
      'Walk 60–90 minutes somewhere green, no phone',
      'Clean up your feed: unfollow or mute what drains you',
      'Plan next week: one priority, three key tasks, time blocks',
    ]),
    PlanSection('Sunday', [
      'Write a few lines about who you are becoming',
      'Pick one habit and tie it to a cue ("after coffee, I read 10 pages")',
      'Set a 15-minute weekly check-in so the reset keeps going',
    ]),
  ]),
  ResetPlan('14day', '14-day reset',
      'Two weeks of simple rules for your mind, discipline and energy. Tick each once you are doing it daily.', [
    PlanSection('Reset your mind', [
      'Cut added sugar, fizzy drinks and sweet coffees',
      'Write what excites you, what you would fight for, and how you could help others',
      'No mindless scrolling or background noise',
    ]),
    PlanSection('Build discipline', [
      'Give one skill or project 1–3 focused hours a day',
      'Train daily (new to it? push-ups, squats and planks)',
      'Build meals around protein, whole foods and plenty of plants',
    ]),
    PlanSection('Recharge', [
      '7–9 hours of sleep: dark room, screens off an hour before bed, same wake time',
      'Finish one book in the 14 days',
      '20–30 minutes a day with no music or podcasts',
    ]),
    PlanSection('Lock it in', [
      'On day 14, write down what improved',
      'Decide which rules you keep from now on',
    ]),
  ]),
  ResetPlan('30day', '30-day reset',
      'Four weeks, one layer at a time. Do not start the next week until the last one feels normal.', [
    PlanSection('Week 1 · Foundation', [
      'Same wake time every day',
      'A 10-minute walk outside every morning',
      'Last hour before bed phone-free',
    ]),
    PlanSection('Week 2 · Upgrade', [
      'Journal for 10 minutes a day, even if it is messy',
      'Read 5 pages daily, any book',
      'Reset your room every Sunday',
    ]),
    PlanSection('Week 3 · Push through', [
      'Choose one skill and practice it daily',
      'Do one hard thing each day',
      'Spend less time with what drains you, more with what grows you',
    ]),
    PlanSection('Week 4 · Lock in', [
      'Write your goals down and keep them where you see them',
      'Review the month honestly',
      'Choose what continues next month',
    ]),
  ]),
  ResetPlan('sunday', 'Sunday 10-minute plan',
      'Run this every week so the week does not run you. Untick everything with Reset when you start fresh.', [
    PlanSection('Plan the week', [
      'Brain dump everything onto the page first',
      'Rate last week 1–10: energy, work, people, home, mind',
      'Pick your one priority for the week',
      'Choose the big three tasks that move it forward',
      'Give each of the three a time slot',
      'Decide what you will protect and what you will say no to',
    ]),
  ]),
  ResetPlan('evening', 'Home tired at 7 pm',
      'An evening routine for long workdays, so the night does not disappear into the couch.', [
    PlanSection('7:00 – 9:00 pm', [
      'Change clothes the moment you walk in',
      'Eat a real meal before you sit on the couch',
      'Take a 20-minute walk or stretch',
      'Do one small thing for your home',
    ]),
    PlanSection('9:00 – 10:30 pm', [
      'Prepare tomorrow in 10 minutes: clothes, bag, food, list',
      'Screens off 30–60 minutes before bed',
      'Read or do the night audit, then sleep',
    ]),
  ]),
  ResetPlan('shutdown', '5-minute night shutdown',
      'Three steps that help your mind switch off.', [
    PlanSection('Every night', [
      'Write tomorrow’s to-do list',
      'Make each item specific ("send the draft to Mike", not "work on project")',
      'Circle the one task that matters most',
    ]),
  ]),
  ResetPlan('mind7', '7-day mind reset',
      'A calm week to clear the noise. Tick each rule once you have kept it for all seven days.', [
    PlanSection('Rules for all 7 days', [
      'Wake at the same time, drink water, get daylight',
      'Eat lunch offline',
      'One walk outside every day',
      'Real meals, no grazing in front of a screen',
      'One in-person conversation a day',
      'No screens after 9 pm',
      'Five minutes of writing before bed',
    ]),
  ]),
  ResetPlan('last31', 'The last 31 days of the year',
      'One afternoon to plan a strong finish to the year, so January starts with momentum instead of a promise.', [
    PlanSection('Set the targets', [
      'Write three things you want done by December 31',
      'Pick two or three small, realistic body goals (bed by 11:30, walk daily, more water)',
      'Decide how you will protect your mind: less drama, better feeds, daily reading',
      'Write one thing that would make you proud of your work by year end',
    ]),
    PlanSection('Live a little', [
      'Plan a few things you will actually enjoy: dinners, friends, a day outside',
      'Book one of them on the calendar now',
    ]),
    PlanSection('Leave things behind', [
      'Write the habits and inputs you are leaving in this year',
      'Take a photo and write a note today; compare on December 31',
      'Write a letter to yourself for next December',
    ]),
  ]),
];

class PlanPage extends StatefulWidget {
  final ResetPlan plan;
  final Store prefs;
  const PlanPage({super.key, required this.plan, required this.prefs});
  @override
  State<PlanPage> createState() => _PlanPageState();
}

Set<String> planDone(Store p, String id) {
  try {
    return (jsonDecode(p.getString('cq_plan_$id') ?? '[]') as List).map((e) => e.toString()).toSet();
  } catch (_) {
    return {};
  }
}

class _PlanPageState extends State<PlanPage> {
  Store get p => widget.prefs;
  String get _key => 'cq_plan_${widget.plan.id}';

  Future<void> _toggle(String id, bool on) async {
    final s = planDone(p, widget.plan.id);
    on ? s.add(id) : s.remove(id);
    await p.setString(_key, jsonEncode(s.toList()));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    final done = planDone(p, plan.id);
    return Scaffold(
      appBar: AppBar(title: Text(plan.title), actions: [
        TextButton(
          onPressed: done.isEmpty
              ? null
              : () async {
                  await p.setString(_key, '[]');
                  setState(() {});
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Plan cleared. Fresh start.')));
                },
          child: const Text('Clear'),
        ),
      ]),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Text(plan.blurb, style: const TextStyle(fontSize: 16, height: 1.4)),
        const SizedBox(height: 4),
        const Text('Tick steps as you go. Tap + to add a step to your goals.', style: TextStyle(fontSize: 12, color: Colors.grey)),
        for (var si = 0; si < plan.sections.length; si++) ...[
          Padding(
            padding: const EdgeInsets.only(top: 18, bottom: 4),
            child: Text(plan.sections[si].heading, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF21877C))),
          ),
          for (var i = 0; i < plan.sections[si].steps.length; i++)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: done.contains('${si}_$i'),
              onChanged: (v) => _toggle('${si}_$i', v ?? false),
              title: Text(plan.sections[si].steps[i],
                  style: TextStyle(decoration: done.contains('${si}_$i') ? TextDecoration.lineThrough : null)),
              secondary: IconButton(
                tooltip: 'Add to my goals',
                icon: const Icon(Icons.add_task),
                onPressed: () => addToGoalsSheet(context, p, plan.sections[si].steps[i], note: plan.title),
              ),
            ),
        ],
      ]),
    );
  }
}
