import 'package:flutter/widgets.dart';

import 'app_view_model.dart';

/// Propagates the single [AppViewModel] down the tree without a dependency
/// on an external state-management package. Any widget calling [AppScope.of]
/// inside its `build()` is automatically rebuilt on `notifyListeners()`.
class AppScope extends InheritedNotifier<AppViewModel> {
  const AppScope({
    super.key,
    required AppViewModel viewModel,
    required super.child,
  }) : super(notifier: viewModel);

  static AppViewModel of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found in context');
    return scope!.notifier!;
  }
}
