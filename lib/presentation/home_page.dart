import 'package:order_cost_calculator/core/imports.dart';
import 'package:order_cost_calculator/presentation/widgets/input_form_panel.dart';
import 'package:order_cost_calculator/presentation/widgets/map_background.dart';
import 'package:order_cost_calculator/presentation/widgets/trip_report_panel.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    final isSuccess = context.select<CalculatorProvider, bool>(
      (p) => p.isCalculationSuccess,
    );

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          const Positioned.fill(child: MapBackground()),

          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 600,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withAlpha(220),
                      Colors.black.withAlpha(150),
                      Colors.black.withAlpha(0),
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: SafeArea(
              child: Center(
                child: isSuccess
                    ? const TripReportPanel()
                    : const InputFormPanel(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
