// Journal: a set of prompts for when your mind won't stop replaying things.
import 'package:flutter/material.dart';

const overthinkingPrompts = <String>[
  'What exactly am I replaying? Write it down word for word, then read it back.',
  'What do I actually know for sure, and what am I guessing?',
  'What is the most likely explanation, not the scariest one?',
  'If a friend told me this, what would I tell them?',
  'What part of this can I control? What part can I let go of?',
  'What is the worst that could realistically happen, and how would I handle it?',
  'Will this matter in a week? In a year?',
  'What is my inner critic saying right now? Would I say that to someone I love?',
  'What am I afraid this says about me?',
  'What do I need right now: rest, reassurance, action or distraction?',
  'Is there one small action that would settle this? If not, can I let it rest until tomorrow?',
  'What conversation am I rehearsing? What do I actually want to say, in one sentence?',
  'Which what-if keeps coming back? What would I do if it actually happened?',
  'What evidence do I have that I can handle hard things?',
  'Write the worry down, then write: "I have noted this. I don\'t need to solve it tonight."',
  'What is one thing that went fine today that I skipped over?',
  'Who could I talk this through with instead of looping alone?',
  'What would I think about if this worry were already solved?',
  'Am I trying to predict someone else\'s feelings? What would happen if I simply asked?',
  'What would it feel like to let this be unfinished for now?',
];

/// Opens a sheet of overthinking prompts; tapping one inserts it.
Future<String?> pickOverthinkingPrompt(BuildContext context) => showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (_, controller) => ListView(controller: controller, padding: const EdgeInsets.fromLTRB(18, 0, 18, 24), children: [
          const Text('Overthinking prompts', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Padding(
            padding: EdgeInsets.only(top: 4, bottom: 10),
            child: Text('For when your mind keeps replaying conversations or running what-ifs. Pick one and write until it feels lighter.', style: TextStyle(color: Colors.grey)),
          ),
          for (final q in overthinkingPrompts)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.edit_note, color: Color(0xFF21877C)),
              title: Text(q),
              onTap: () => Navigator.pop(ctx, q),
            ),
        ]),
      ),
    );
