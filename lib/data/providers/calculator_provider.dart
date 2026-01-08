import 'package:order_cost_calculator/core/imports.dart';
import 'package:order_cost_calculator/data/services/currency_service.dart';
import 'package:order_cost_calculator/data/services/geocoding_service.dart';
import 'package:order_cost_calculator/data/services/ors_service.dart';

class CalculatorProvider extends ChangeNotifier {
  final OrsService _orsService = OrsService();
  final GeocodingService _geocodingService = GeocodingService();
  final CurrencyService _currencyService = CurrencyService();

  Driver? selectedDriver;
  Truck? selectedTruck;
  Place? startPlace;
  Place? endPlace;

  int paymentTypeIndex = 0;
  String selectedCurrency = 'USD';
  double enteredAmount = 0.0;
  double cargoWeight = 20.0;

  double fuelPrice = 52.0;
  double amortizationPerKm = 7.0;
  double otherCosts = 0.0;
  double roadTollsSum = 0.0;

  RouteData? routeData;
  bool isLoading = false;
  String? errorMessage;

  bool isCalculationSuccess = false;

  FinancialResult result = FinancialResult();

  void setDriver(Driver? driver) {
    selectedDriver = driver;
    notifyListeners();
  }

  void setTruck(Truck? truck) {
    selectedTruck = truck;
    notifyListeners();
  }

  void setCurrency(String? val) {
    if (val != null) {
      selectedCurrency = val;
      notifyListeners();
    }
  }

  void setPaymentType(int index) {
    paymentTypeIndex = index;
    notifyListeners();
  }

  void updateNumericField({
    double? amount,
    double? weight,
    double? fuel,
    double? amort,
    double? other,
    double? roadTolls,
  }) {
    if (amount != null) enteredAmount = amount;
    if (weight != null) cargoWeight = weight;
    if (fuel != null) fuelPrice = fuel;
    if (amort != null) amortizationPerKm = amort;
    if (other != null) otherCosts = other;
    if (roadTolls != null) roadTollsSum = roadTolls;

    notifyListeners();
  }

  void setStartPlace(Place place) {
    startPlace = place;
    notifyListeners();
  }

  void setEndPlace(Place place) {
    endPlace = place;
    notifyListeners();
  }

  Future<List<Place>> searchPlaces(String query) async {
    return await _geocodingService.searchPlaces(query);
  }

  Future<void> calculateTrip() async {
    if (startPlace == null || endPlace == null) {
      errorMessage = 'Выберите точки старта и финиша';
      notifyListeners();
      return;
    }
    if (selectedDriver == null || selectedTruck == null) {
      errorMessage = 'Выберите водителя и транспорт';
      notifyListeners();
      return;
    }

    isLoading = true;
    errorMessage = null;
    isCalculationSuccess = false;
    notifyListeners();

    try {
      final data = await _orsService.getRoute(
        startPlace!.location,
        endPlace!.location,
      );

      routeData = data;

      await _calculateFinancials();

      isCalculationSuccess = true;
    } catch (e) {
      errorMessage = 'Ошибка расчета: $e';
      routeData = null;
      isCalculationSuccess = false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void returnToEditMode() {
    isCalculationSuccess = false;
    notifyListeners();
  }

  Future<void> _calculateFinancials() async {
    double dist = routeData?.distanceKm ?? 0.0;
    double exchangeRate = await _getExchangeRate(selectedCurrency);

    double revenueOriginalCurrency = 0.0;
    if (paymentTypeIndex == 0) {
      revenueOriginalCurrency = enteredAmount;
    } else {
      revenueOriginalCurrency = enteredAmount * cargoWeight;
    }

    double revenueUah = revenueOriginalCurrency * exchangeRate;

    double driverSalaryUah = 0.0;
    if (selectedDriver != null) {
      driverSalaryUah = dist * selectedDriver!.ratePerKm;
    }

    double fuelCostUah = 0.0;
    if (selectedTruck != null) {
      double litersNeeded =
          (dist / 100.0) * selectedTruck!.consumption;
      fuelCostUah = litersNeeded * fuelPrice;
    }

    double roadsCostUah = roadTollsSum;
    double amortCostUah = dist * amortizationPerKm;
    double otherCostsUah = otherCosts;

    double totalExpUah =
        driverSalaryUah +
        fuelCostUah +
        roadsCostUah +
        amortCostUah +
        otherCostsUah;

    double profitUah = revenueUah - totalExpUah;

    result = FinancialResult(
      totalDistance: dist,
      revenue: revenueUah,
      driverSalary: driverSalaryUah,
      fuelCost: fuelCostUah,
      roadTollCost: roadsCostUah,
      amortizationCost: amortCostUah,
      otherExpenses: otherCostsUah,
      totalExpenses: totalExpUah,
      netProfit: profitUah,
    );
  }

  Future<double> _getExchangeRate(String currencyCode) async {
    if (currencyCode == 'UAH') return 1.0;

    final rates = await _currencyService.getRates();

    return rates[currencyCode] ?? 1.0;
  }
}
