import 'package:flutter/material.dart';
import 'core/lifecycle/app_lifecycle_observer.dart';
import 'app.dart';

void main() {
   WidgetsFlutterBinding.ensureInitialized();

  WidgetsBinding.instance.addObserver(AppLifecycleObserver());
  
  runApp(const App());
}
