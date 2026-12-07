import 'package:material_ui/material_ui.dart';

import 'rules_screen.dart';
import '../../core/theme/app_theme.dart';

/// Opens the full rules screen.
Future<void> showRulesDialog(BuildContext context) =>
    Navigator.of(context).push(AppRoute(builder: (_) => const RulesScreen()));
