import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const GradeCalculatorApp());
}

class GradeCalculatorApp extends StatelessWidget {
  const GradeCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notes du Semestre',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00897B)),
        useMaterial3: true,
      ),
      home: const GradeCalculatorScreen(),
    );
  }
}

class Module {
  final String name;
  final double coef;
  final bool hasTD;
  final bool hasTP;
  
  TextEditingController examController = TextEditingController();
  TextEditingController tdController = TextEditingController();
  TextEditingController tpController = TextEditingController();

  Module(this.name, this.coef, this.hasTD, this.hasTP);
}

class GradeCalculatorScreen extends StatefulWidget {
  const GradeCalculatorScreen({super.key});

  @override
  State<GradeCalculatorScreen> createState() => _GradeCalculatorScreenState();
}

class _GradeCalculatorScreenState extends State<GradeCalculatorScreen> {
  late List<Module> modules;
  String resultText = "Moyenne Générale: --";

  @override
  void initState() {
    super.initState();
    _initializeModules();
    _loadGrades();
  }

  void _initializeModules() {
    modules = [
      Module("Anglais", 2.0, false, false),
      Module("Théorie de l'information et du codage", 2.0, true, false),
      Module("Compilation II", 3.0, true, true),
      Module("Algorithmique et complexité", 3.0, true, true),
      Module("Modélisation et simulation", 3.0, true, true),
      Module("Bases de données avancées II", 2.0, false, true),
      Module("Apprentissage automatique", 2.0, true, false),
      Module("Latex", 1.0, false, true),
    ];
  }

  Future<void> _loadGrades() async {
    final prefs = await SharedPreferences.getInstance();
    for (var module in modules) {
      module.examController.text = prefs.getString('${module.name}_exam') ?? '';
      if (module.hasTD) {
        module.tdController.text = prefs.getString('${module.name}_td') ?? '';
      }
      if (module.hasTP) {
        module.tpController.text = prefs.getString('${module.name}_tp') ?? '';
      }
    }
  }

  Future<void> _saveGrades() async {
    final prefs = await SharedPreferences.getInstance();
    for (var module in modules) {
      if (module.examController.text.isNotEmpty) {
        await prefs.setString('${module.name}_exam', module.examController.text);
      }
      if (module.hasTD && module.tdController.text.isNotEmpty) {
        await prefs.setString('${module.name}_td', module.tdController.text);
      }
      if (module.hasTP && module.tpController.text.isNotEmpty) {
        await prefs.setString('${module.name}_tp', module.tpController.text);
      }
    }
  }

  void _calculateAverage() {
    _saveGrades(); // Save before calculating mimicking Java behavior

    double totalSum = 0;
    double totalCoef = 0;

    for (var module in modules) {
      // Replace comma with dot to handle different regional decimal inputs
      String examText = module.examController.text.trim().replaceAll(',', '.');
      double exam = double.tryParse(examText) ?? 0.0;
      double moduleAvg = exam; // default
      
      if (module.hasTD && module.hasTP) {
        String tdText = module.tdController.text.trim().replaceAll(',', '.');
        String tpText = module.tpController.text.trim().replaceAll(',', '.');
        double td = double.tryParse(tdText) ?? 0.0;
        double tp = double.tryParse(tpText) ?? 0.0;
        moduleAvg = 0.6 * exam + 0.4 * ((td + tp) / 2.0);
      } else if (module.hasTD) {
        String tdText = module.tdController.text.trim().replaceAll(',', '.');
        double td = double.tryParse(tdText) ?? 0.0;
        moduleAvg = 0.6 * exam + 0.4 * td;
      } else if (module.hasTP) {
        String tpText = module.tpController.text.trim().replaceAll(',', '.');
        double tp = double.tryParse(tpText) ?? 0.0;
        moduleAvg = 0.6 * exam + 0.4 * tp;
      }

      totalSum += moduleAvg * module.coef;
      totalCoef += module.coef;
    }

    if (totalCoef > 0) {
      double finalAverage = totalSum / totalCoef;
      setState(() {
        resultText = "Moyenne Générale: ${finalAverage.toStringAsFixed(2)}";
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur dans le calcul des coefficients")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes du Semestre', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF333333),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: modules.length,
                itemBuilder: (context, index) {
                  final module = modules[index];
                  return Card(
                    elevation: 4,
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 24),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${module.name} (Coef: ${module.coef})",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildTextField("Examen", module.examController),
                              ),
                              if (module.hasTD) const SizedBox(width: 8),
                              if (module.hasTD)
                                Expanded(
                                  child: _buildTextField("TD", module.tdController),
                                ),
                              if (module.hasTP) const SizedBox(width: 8),
                              if (module.hasTP)
                                Expanded(
                                  child: _buildTextField("TP", module.tpController),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _calculateAverage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00897B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('CALCULER', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              resultText,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFFD32F2F),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String hint, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        hintText: hint,
        border: const UnderlineInputBorder(),
        contentPadding: const EdgeInsets.all(8),
        isDense: true,
      ),
      style: const TextStyle(fontSize: 14),
    );
  }
}
