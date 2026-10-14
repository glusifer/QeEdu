import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Owns the app's [ProviderContainer] so the app can start over without
/// killing the process, e.g. after a backup restore replaced the database
/// file: [restart] builds a fresh container (which reopens the database)
/// and disposes the old one once the new tree is up.
class AppRestartScope extends StatefulWidget {
  const AppRestartScope({
    super.key,
    required this.createContainer,
    required this.child,
  });

  final ProviderContainer Function() createContainer;
  final Widget child;

  static void restart(BuildContext context) =>
      context.findAncestorStateOfType<_AppRestartScopeState>()!._restart();

  @override
  State<AppRestartScope> createState() => _AppRestartScopeState();
}

class _AppRestartScopeState extends State<AppRestartScope> {
  late ProviderContainer _container = widget.createContainer();
  Key _key = UniqueKey();

  void _restart() {
    final old = _container;
    setState(() {
      _container = widget.createContainer();
      _key = UniqueKey();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  @override
  void dispose() {
    _container.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => UncontrolledProviderScope(
    key: _key,
    container: _container,
    child: widget.child,
  );
}
