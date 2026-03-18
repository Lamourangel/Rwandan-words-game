import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'game.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RwandaWordsGameApp());
}

class RwandaWordsGameApp extends StatefulWidget {
  const RwandaWordsGameApp({super.key});

  @override
  State<RwandaWordsGameApp> createState() => _RwandaWordsGameAppState();
}

class _RwandaWordsGameAppState extends State<RwandaWordsGameApp>
    with TickerProviderStateMixin {
  static const int _maxLevel = 25;

  int currentLevel = 1;
  int coins = 0;
  int _streakDays = 0;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _profileGlowController;
  late Animation<double> _profileGlowAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _profileGlowController = AnimationController(
      duration: const Duration(milliseconds: 2400),
      vsync: this,
    )..repeat(reverse: true);
    _profileGlowAnimation = Tween<double>(begin: 0.20, end: 0.38).animate(
      CurvedAnimation(parent: _profileGlowController, curve: Curves.easeInOut),
    );

    // Load saved progress in background
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;

      final savedLevel = prefs.getInt('player_level') ?? 1;
      final savedCoins = prefs.getInt('player_coins') ?? 0;
      final savedStreak = prefs.getInt('player_streak') ?? 0;

      setState(() {
        currentLevel = savedLevel.clamp(1, _maxLevel);
        coins = savedCoins;
        _streakDays = savedStreak;
      });
    } catch (e) {
      debugPrint('Failed to load progress: $e');
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _profileGlowController.dispose();
    super.dispose();
  }

  void _advanceLevel() {
    setState(() {
      if (currentLevel < _maxLevel) {
        currentLevel++;
      }
    });
    _persistProgress();
  }

  void _awardCoins(int amount) {
    setState(() {
      coins += amount;
    });
    _persistProgress();
  }

  Future<void> _persistProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('player_level', currentLevel);
      await prefs.setInt('player_coins', coins);
      await prefs.setInt('player_streak', _streakDays);
    } catch (e) {
      debugPrint('Failed to save progress: $e');
    }
  }

  void _showInfoSnack(BuildContext ctx, String message) {
    if (!mounted) return;
    final scaffoldMessenger = ScaffoldMessenger.of(ctx);
    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFF1E293B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rwanda Words Game - Kinyarwanda',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
      ],
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFF0EA5E9),
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0EA5E9),
          brightness: Brightness.dark,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      home: Builder(
        builder: (builderContext) => Scaffold(
          extendBodyBehindAppBar: true,
          appBar: _buildAppBar(),
          body: _buildBody(builderContext),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0EA5E9), Color(0xFF10B981)],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.psychology, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 8),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFF0EA5E9), Color(0xFF34D399), Color(0xFF10B981)],
            ).createShader(bounds),
            child: Text(
              ' Rwanda Words',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      actions: [
        _buildCoinsBadge(),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildCoinsBadge() {
    return GestureDetector(
      onTap: () => _showInfoSnack(context, 'You have $coins coins.'),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFBBF24).withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.monetization_on, color: Colors.white, size: 18),
            const SizedBox(width: 6),
            Text(
              '$coins',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext ctx) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0C4A6E),
            Color(0xFF065F46),
            Color(0xFF022c22),
          ],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: Stack(
        children: [
          _buildBackgroundEffects(),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: MediaQuery.of(context).size.height * 0.6,
                      ),
                      child: PuzzleBoard(
                        level: currentLevel,
                        onAdvance: _advanceLevel,
                        onAwardCoins: _awardCoins,
                      ),
                    ),
                  ),
                ),
                _buildLevelProgress(),
                _buildFooter(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundEffects() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return CustomPaint(
          painter: BackgroundPainter(
            pulseValue: _pulseAnimation.value,
            glowValue: _profileGlowAnimation.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }

  Widget _buildLevelProgress() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.trending_up, color: Color(0xFF34D399), size: 20),
              const SizedBox(width: 8),
              Text(
                'Level $currentLevel',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Text(
            '${((currentLevel / _maxLevel) * 100).toInt()}%',
            style: GoogleFonts.poppins(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildFeatureChip(Icons.school, 'Learn'),
              const SizedBox(width: 12),
              _buildFeatureChip(Icons.stars, 'Play'),
              const SizedBox(width: 12),
              _buildFeatureChip(Icons.emoji_events, 'Win'),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Rwanda Words Game v1.0',
            style: GoogleFonts.poppins(
              color: Colors.white38,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF34D399)),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class BackgroundPainter extends CustomPainter {
  final double pulseValue;
  final double glowValue;

  BackgroundPainter({required this.pulseValue, required this.glowValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Color(0xFF10B981).withValues(alpha: glowValue * 0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 100);

    final center1 = Offset(size.width * 0.2, size.height * 0.3);
    canvas.drawCircle(center1, 150 * pulseValue, paint);

    final paint2 = Paint()
      ..color = Color(0xFF0EA5E9).withValues(alpha: glowValue * 0.12)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 80);

    final center2 = Offset(size.width * 0.8, size.height * 0.7);
    canvas.drawCircle(center2, 120 * pulseValue, paint2);
  }

  @override
  bool shouldRepaint(covariant BackgroundPainter oldDelegate) {
    return oldDelegate.pulseValue != pulseValue || oldDelegate.glowValue != glowValue;
  }
}
