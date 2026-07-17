import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/features/learning/presentation/providers/session_state_provider.dart';
import 'package:qe_edu/features/learning/presentation/widgets/question_card.dart';

class SessionScreen extends ConsumerWidget {
  final SessionArgs args;
  
  const SessionScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sessionStateProvider(args));
    final notifier = ref.read(sessionStateProvider(args).notifier);

    if (state.status == SessionStatus.loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.status == SessionStatus.finished) {
      // In reality we would redirect to Summary screen (S-31)
      return Scaffold(
        appBar: AppBar(title: const Text('Session Finished')),
        body: Center(
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Back to Home'),
          ),
        ),
      );
    }

    final question = state.currentQuestion;
    if (question == null) {
      return const Scaffold(
        body: Center(child: Text('Error: No question found')),
      );
    }

    final progress = (state.currentIndex) / state.queue.length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            // Close flow D-01 could go here
            Navigator.of(context).pop();
          },
        ),
        title: Column(
          children: [
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 4),
            Text('${state.currentIndex + 1} / ${state.queue.length}', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: QuestionCard(
            question: question,
            isRevealed: state.status == SessionStatus.revealed,
            onReveal: (isCorrect) {
              notifier.reveal(isCorrect);
            },
            onNext: () {
              notifier.answer();
            },
          ),
        ),
      ),
    );
  }
}
