import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/presentation/app_restart_scope.dart';

final _counter = StateProvider<int>((ref) => 0);
var _disposed = 0;
final _resource = Provider<String>((ref) {
  ref.onDispose(() => _disposed++);
  return 'db';
});

/// After a restore the app restarts its providers in place instead of
/// killing the process with exit(0) (audit F-16).
void main() {
  testWidgets('restart rebuilds every provider and disposes the old ones', (
    tester,
  ) async {
    await tester.pumpWidget(
      AppRestartScope(
        createContainer: ProviderContainer.new,
        child: MaterialApp(
          home: Consumer(
            builder: (context, ref, _) {
              ref.watch(_resource);
              return Column(
                children: [
                  Text('count ${ref.watch(_counter)}'),
                  TextButton(
                    onPressed: () => ref.read(_counter.notifier).state++,
                    child: const Text('inc'),
                  ),
                  TextButton(
                    onPressed: () => AppRestartScope.restart(context),
                    child: const Text('restart'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('inc'));
    await tester.pump();
    expect(find.text('count 1'), findsOneWidget);

    await tester.tap(find.text('restart'));
    await tester.pump();
    await tester.pump();

    expect(find.text('count 0'), findsOneWidget);
    expect(_disposed, 1);
  });
}
