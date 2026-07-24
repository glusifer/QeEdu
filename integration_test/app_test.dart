import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:qe_edu/main.dart' as app;

void main() {
  patrolTest('app launches and shows home screen', ($) async {
    app.main();
    await $.pumpAndSettle();

    // Assuming we have tabs for Home, Search, Stats, Profile
    expect($('Home'), findsWidgets);

    // Tap on Stats tab
    await $('Statistics').tap();
    await $.pumpAndSettle();
    expect($('Reviews today'), findsWidgets);
  });
}
