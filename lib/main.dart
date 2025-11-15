import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const BMIApp());

class BMIApp extends StatelessWidget {
  const BMIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "BMI Calculator",
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const BMICalculator(),
    );
  }
}

class BMICalculator extends StatefulWidget {
  const BMICalculator({super.key});

  @override
  State<BMICalculator> createState() => _BMICalculatorState();
}

class _BMICalculatorState extends State<BMICalculator> {
  // input controllers
  final weightController = TextEditingController();
  final heightMController = TextEditingController();
  final heightCmController = TextEditingController();
  final feetController = TextEditingController();
  final inchController = TextEditingController();

  int weightUnit = 0; // 0 = kg, 1 = lb
  int heightUnit = 0; // 0 = m, 1 = cm, 2 = ft+in

  double? bmi;
  String category = "";
  Color categoryColor = Colors.grey;

  // ---------- Conversions ----------
  double poundsToKg(double lb) => lb * 0.45359237;
  double cmToMeters(double cm) => cm / 100;
  double feetInchToMeters(int ft, double inch) =>
      ((ft * 12) + inch) * 0.0254;

  // ---------- BMI ----------
  double calculateBMI(double weightKg, double heightM) {
    return weightKg / (heightM * heightM);
  }

  // ---------- Category ----------
  void determineCategory(double bmiValue) {
    if (bmiValue < 18.5) {
      category = "Underweight";
      categoryColor = Colors.blue;
    } else if (bmiValue < 25) {
      category = "Normal";
      categoryColor = Colors.green;
    } else if (bmiValue < 30) {
      category = "Overweight";
      categoryColor = Colors.orange;
    } else {
      category = "Obese";
      categoryColor = Colors.red;
    }
  }

  // ---------- Calculate ----------
  void handleCalculate() {
    try {
      if (weightController.text.isEmpty) {
        showMessage("Enter weight");
        return;
      }

      double weight = double.parse(weightController.text);
      if (weightUnit == 1) weight = poundsToKg(weight);

      double heightM;

      switch (heightUnit) {
        case 0: // meters
          if (heightMController.text.isEmpty) {
            showMessage("Enter height in meters");
            return;
          }
          heightM = double.parse(heightMController.text);
          break;

        case 1: // cm
          if (heightCmController.text.isEmpty) {
            showMessage("Enter height in cm");
            return;
          }
          heightM = cmToMeters(double.parse(heightCmController.text));
          break;

        default: // ft + in
          if (feetController.text.isEmpty) {
            showMessage("Enter feet");
            return;
          }
          if (inchController.text.isEmpty) {
            showMessage("Enter inches");
            return;
          }

          int ft = int.parse(feetController.text);
          double inch = double.parse(inchController.text);

          // nice UX: carry inches into feet
          if (inch >= 12) {
            ft += (inch ~/ 12);
            inch = inch % 12;
            feetController.text = ft.toString();
            inchController.text = inch.toStringAsFixed(1);
          }

          heightM = feetInchToMeters(ft, inch);
      }

      double bmiValue = calculateBMI(weight, heightM);
      bmi = double.parse(bmiValue.toStringAsFixed(1));

      determineCategory(bmi!);

      setState(() {});
    } catch (_) {
      showMessage("Invalid input");
    }
  }

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("BMI Calculator")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Weight Section
            const Text("Weight", style: TextStyle(fontSize: 18)),
            const SizedBox(height: 8),

            ToggleButtons(
              isSelected: [weightUnit == 0, weightUnit == 1],
              onPressed: (i) => setState(() => weightUnit = i),
              children: const [
                Padding(
                    padding: EdgeInsets.all(10), child: Text("kg")),
                Padding(
                    padding: EdgeInsets.all(10), child: Text("lb")),
              ],
            ),
            const SizedBox(height: 8),

            TextField(
              controller: weightController,
              decoration:
              const InputDecoration(labelText: "Enter weight"),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
              ],
            ),

            const SizedBox(height: 25),

            // Height Section
            const Text("Height", style: TextStyle(fontSize: 18)),
            const SizedBox(height: 8),

            ToggleButtons(
              isSelected: [
                heightUnit == 0,
                heightUnit == 1,
                heightUnit == 2
              ],
              onPressed: (i) => setState(() => heightUnit = i),
              children: const [
                Padding(
                    padding: EdgeInsets.all(10), child: Text("m")),
                Padding(
                    padding: EdgeInsets.all(10), child: Text("cm")),
                Padding(
                    padding: EdgeInsets.all(10), child: Text("ft + in")),
              ],
            ),

            const SizedBox(height: 8),

            if (heightUnit == 0)
              TextField(
                controller: heightMController,
                decoration:
                const InputDecoration(labelText: "Meters (e.g. 1.72)"),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                ],
              ),

            if (heightUnit == 1)
              TextField(
                controller: heightCmController,
                decoration:
                const InputDecoration(labelText: "Centimeters (e.g. 170)"),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                ],
              ),

            if (heightUnit == 2)
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: feetController,
                      decoration: const InputDecoration(labelText: "Feet"),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: TextField(
                      controller: inchController,
                      decoration:
                      const InputDecoration(labelText: "Inches"),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                      ],
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 25),

            Center(
              child: ElevatedButton(
                onPressed: handleCalculate,
                child: const Text("Calculate BMI"),
              ),
            ),

            const SizedBox(height: 30),

            if (bmi != null)
              Card(
                color: categoryColor.withOpacity(0.2),
                child: ListTile(
                  title: Text(
                    "BMI: $bmi",
                    style: const TextStyle(fontSize: 22),
                  ),
                  subtitle: Text(
                    category,
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: categoryColor),
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }
}
