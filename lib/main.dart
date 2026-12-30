import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:zsquadfitness/core/constants/gaps_styles.dart';
import 'package:zsquadfitness/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:zsquadfitness/core/services/auth_wrapper.dart';
import 'package:zsquadfitness/shared/ui/components/noise_overlay.dart';
import 'package:zsquadfitness/shared/ui/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      statusBarColor: Colors.transparent,
    ),
  );

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Local testing against the Firebase emulators:
  // flutter run --dart-define=USE_EMULATORS=true
  if (const bool.fromEnvironment('USE_EMULATORS')) {
    FirebaseFirestore.instance.useFirestoreEmulator('127.0.0.1', 8080);
    await FirebaseAuth.instance.useAuthEmulator('127.0.0.1', 9099);
    FirebaseFunctions.instanceFor(
      region: 'europe-west1',
    ).useFunctionsEmulator('127.0.0.1', 5001);
  }

  await initializeDateFormatting('sv_SE', null);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  /// Main file to set local timezone and overlay for background
  /// wrapped with AuthWrapper to navigate through pages
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      locale: const Locale('sv', 'SE'),
      supportedLocales: const [Locale('sv', 'SE'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        final windowWidth = MediaQuery.sizeOf(context).width;
        return StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            final signedOut =
                snapshot.connectionState != ConnectionState.waiting &&
                snapshot.data == null;
            // Signed-in pages get a desktop layout on wide screens; the
            // login and register forms stay in the phone column
            final appWidth = !signedOut && windowWidth >= wideBreakpoint
                ? maxWideAppWidth
                : maxAppWidth;
            return Stack(
              children: [
                const Positioned.fill(child: backgroundGradient1),
                Positioned.fill(child: backgroundGradient2),
                if (signedOut)
                  Positioned.fill(
                    child: _AuthBackground(wide: windowWidth > maxAppWidth),
                  ),
                // MediaQuery is narrowed too, since several widgets size
                // themselves from screenWidth
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: appWidth),
                    child: MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        size: Size(
                          min(windowWidth, appWidth),
                          MediaQuery.sizeOf(context).height,
                        ),
                      ),
                      child: child ?? const SizedBox.shrink(),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: NoiseOverlay(opacity: 0.5, density: 6500, seed: 42),
                ),
              ],
            );
          },
        );
      },
      home: const AuthWrapper(),
    );
  }
}

/// Login background drawn behind the whole window rather than inside the app
/// column, so the waves span the full width on desktop
class _AuthBackground extends StatelessWidget {
  final bool wide;

  const _AuthBackground({required this.wide});

  @override
  Widget build(BuildContext context) {
    if (!wide) return DecoratedBox(decoration: bgLoginRegister);
    // Full-width waves would sit behind the form, so keep them in the lower
    // half and fade them out upwards
    return Align(
      alignment: Alignment.bottomCenter,
      child: FractionallySizedBox(
        heightFactor: 0.55,
        widthFactor: 1,
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.white],
            stops: [0, 0.45],
          ).createShader(rect),
          child: DecoratedBox(decoration: bgLoginRegister),
        ),
      ),
    );
  }
}
