import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:squarenumber/app/main_app.dart';
import 'package:squarenumber/app/splash_screen.dart';
import 'package:squarenumber/features/legal/services/privacy_policy_loader.dart';

/// Starts the lightweight bootstrap that owns the timed splash transition.
void main() {
  runApp(const SquareNumberBootstrap());
}

/// Displays the splash screen before replacing it with the stateful main app.
class SquareNumberBootstrap extends StatefulWidget {
  const SquareNumberBootstrap({super.key});

  @override
  State<SquareNumberBootstrap> createState() => _SquareNumberBootstrapState();
}

class _SquareNumberBootstrapState extends State<SquareNumberBootstrap> {
  static const _splashDuration = Duration(seconds: 3);

  Timer? _splashTimer;
  bool _showSplash = true;

  /// Reads the published privacy policy while the splash is on screen so the
  /// Privacy tab already has the site's text and layout when it first opens.
  final PrivacyPolicyLoader _privacyPolicyLoader = PrivacyPolicyLoader();

  @override
  void initState() {
    super.initState();
    // Keep splash timing outside SplashScreen so that screen remains purely
    // presentational and cannot accidentally construct the main app twice.
    _splashTimer = Timer(_splashDuration, () {
      if (mounted) {
        setState(() => _showSplash = false);
      }
    });
    // Bounded by the loader's own timeout, so it cannot outlast the splash.
    unawaited(_privacyPolicyLoader.load());
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    _privacyPolicyLoader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: SplashScreen(),
      );
    }

    return MainApp(privacyPolicyLoader: _privacyPolicyLoader);
  }
}
