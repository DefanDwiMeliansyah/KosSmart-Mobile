import 'package:flutter/widgets.dart';
import '../storage/token_storage.dart';

class AppLifecycleObserver extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    final rememberMe = await TokenStorage.getRememberMe();

    if (!rememberMe &&
        (state == AppLifecycleState.inactive ||
         state == AppLifecycleState.detached)) {
      await TokenStorage.clear();
    }
  }
}
