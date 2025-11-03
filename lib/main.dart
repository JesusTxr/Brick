import 'package:flutter/material.dart';
import 'package:brick_breaker/src/supabase/supabase_service.dart';

import 'src/widgets/game_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize();
  runApp(const GameApp());
}