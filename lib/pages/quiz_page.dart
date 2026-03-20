import 'package:flutter/material.dart';
import 'package:mechat/pages/quiz_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mechat/colors/colors.dart';
import 'package:confetti/confetti.dart';
import 'dart:async'; // <--- important


class QuizPage extends StatefulWidget {
  const QuizPage({super.key});
  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> with SingleTickerProviderStateMixin {
  final List<Map<String, String>> _rdcQuiz = [
    {"question": "Kwetu on dit foufou ou ugali ?", "answer": "Foufou"},
    {"question": "Primus ou Simba ?", "answer": "Primus"},
    {"question": "TP Mazembe ou Vita Club ?", "answer": "TP Mazembe"},
    {"question": "Pondu + riz ou saka saka + fufu ?", "answer": "Pondu + riz"},
    {"question": "Fally ou Ferre ?", "answer": "Fally"},
    {"question": "Taxi jaune ou Wewa ?", "answer": "Taxi jaune"},
  ];

  String? _randomQuestion;
  String _userAnswer = "";
  bool _quizFinished = false;

  int _secondsLeft = 6; // compte à rebours avant fermeture
  Timer? _timer;

  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
    _scaleAnimation =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
    _controller.forward();

    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));

    _showQuizIfFirstTime();
  }

  Future<bool> _hasSeenQuiz() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('hasSeenWelcomeQuiz') ?? false;
  }

  Future<void> _setSeenQuiz() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenWelcomeQuiz', true);
  }

  Future<void> _showQuizIfFirstTime() async {
    // ⚠️ Mode test : toujours afficher une question
    setState(() {
      _randomQuestion = (_rdcQuiz..shuffle()).first['question'];
    });
  }


  @override
  void dispose() {
    _controller.dispose();
    _confettiController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _onValidate() {
    _setSeenQuiz();
    _confettiController.play();
    print("Réponse de l'utilisateur : $_userAnswer");

    setState(() {
      _quizFinished = true;
      _secondsLeft = 6; // durée du compte à rebours
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft > 1) {
        setState(() => _secondsLeft--);
      } else {
        timer.cancel();
        Navigator.pop(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_randomQuestion == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.PrimApp,
      body: Stack(
        alignment: Alignment.center,
        children: [
          Center(
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Card(
                color: AppColors.thirdApp,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                elevation: 8,
                margin: const EdgeInsets.all(20),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "🎉 Bienvenue au Mini Quiz RDC ! 🇨🇩",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: AppColors.PrimApp),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _randomQuestion!,
                        style: TextStyle(
                            fontStyle: FontStyle.italic,
                            fontSize: 16,
                            color: AppColors.PrimApp),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      if (!_quizFinished)
                        TextField(
                          onChanged: (val) => _userAnswer = val,
                          decoration: InputDecoration(
                            hintText: "Ta réponse (optionnel)...",
                            filled: true,
                            fillColor: AppColors.thirdApp,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      const SizedBox(height: 16),
                      if (!_quizFinished)
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.SecApp,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 30, vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            elevation: 4,
                          ),
                          onPressed: _onValidate,
                          child: const Text(
                            "Valider ✅",
                            style: TextStyle(
                                fontSize: 16, color: AppColors.thirdApp),
                          ),
                        ),
                      if (_quizFinished) ...[
                        Text(
                          "✅ Merci pour ta réponse !",
                          style: TextStyle(
                              color: AppColors.PrimApp,
                              fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Cette fenêtre se fermera automatiquement dans $_secondsLeft s ⏳",
                          style: TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: Colors.black87),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.PrimApp,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 25, vertical: 12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Continuer 🚀",
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],
                      const SizedBox(height: 8),
                      if (!_quizFinished)
                        Text(
                          "Réponds juste pour le fun 😎",
                          style: TextStyle(
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                              color: AppColors.PrimApp),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            colors: const [
              AppColors.SecApp,
              AppColors.PrimApp,
              Colors.yellow,
              Colors.green
            ],
            shouldLoop: false,
            numberOfParticles: 30,
            maxBlastForce: 20,
            minBlastForce: 5,
            emissionFrequency: 0.05,
          ),
        ],
      ),
    );
  }
}

