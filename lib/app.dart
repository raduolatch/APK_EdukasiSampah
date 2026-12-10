import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'screens/chat_screen.dart';
import 'screens/how_to_play_screen.dart';
import 'screens/play_screen.dart';
import 'screens/result_screen.dart';
import 'screens/start_screen.dart';
import 'services/chat_service.dart';
import 'services/chat_history_storage.dart';
import 'services/gemini_chat_service.dart';
import 'services/game_controller.dart';
import 'services/score_storage.dart';

class PilahSampahApp extends StatelessWidget {
  const PilahSampahApp({super.key});

  static const forest = Color(0xFF123D2E);
  static const cream = Color(0xFFFAF7F0);

  @override
  Widget build(BuildContext context) {
    final textTheme = GoogleFonts.dmSansTextTheme();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => GameController(scoreStorage: ScoreStorage()),
        ),
        Provider(create: (_) => ChatHistoryStorage()),
        ProxyProvider<ChatHistoryStorage, ChatService>(
          update: (_, historyStorage, _) =>
              GeminiChatService(historyStorage: historyStorage),
          dispose: (_, service) {
            if (service is GeminiChatService) service.close();
          },
        ),
      ],
      child: MaterialApp(
        title: 'Pilah Sampah',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: cream,
          colorScheme: ColorScheme.fromSeed(
            seedColor: forest,
            primary: forest,
            surface: cream,
          ),
          textTheme: textTheme.copyWith(
            displaySmall: GoogleFonts.dmSerifDisplay(
              textStyle: textTheme.displaySmall,
              color: forest,
              fontWeight: FontWeight.w600,
            ),
            headlineMedium: GoogleFonts.dmSerifDisplay(
              textStyle: textTheme.headlineMedium,
              color: forest,
              fontWeight: FontWeight.w600,
            ),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: forest,
            foregroundColor: Colors.white,
            centerTitle: false,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: forest,
              foregroundColor: Colors.white,
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 2,
            shadowColor: forest.withValues(alpha: 0.10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (_) => const StartScreen(),
          '/how-to-play': (_) => const HowToPlayScreen(),
          '/play': (_) => const PlayScreen(),
          '/result': (_) => const ResultScreen(),
          '/chat': (_) => const ChatScreen(),
        },
      ),
    );
  }
}
