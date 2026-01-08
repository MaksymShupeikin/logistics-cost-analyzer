import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:order_cost_calculator/core/imports.dart';
import 'package:order_cost_calculator/presentation/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); 
  
  await dotenv.load(fileName: ".env");
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CalculatorProvider()),
      ],
      child: MaterialApp(
        title: 'Order Cost Calculator',
        debugShowCheckedModeBanner: false,
        theme: AppStyle.themeData,
        home: const HomePage(),
      ),
    );
  }
}
