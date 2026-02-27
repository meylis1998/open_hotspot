import 'package:flutter/material.dart';

import 'package:open_hotspot/app.dart';
import 'package:open_hotspot/core/dependency_injection/injection_container.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDependencies();
  runApp(const OpenHotspotApp());
}
