import 'package:order_cost_calculator/core/imports.dart';
import 'package:order_cost_calculator/core/utils.dart'; // Переконайтесь, що formatDuration тут

class TripReportPanel extends StatelessWidget {
  const TripReportPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CalculatorProvider>();
    final result = provider.result;
    final theme = Theme.of(context);
    const String reportCurrency = 'грн';

    double originalRevenue = provider.paymentTypeIndex == 0
        ? provider.enteredAmount
        : provider.enteredAmount * provider.cargoWeight;
    String originalCurrencyCode = provider.selectedCurrency;

    return Container(
      width: 450,
      margin: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(42),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Звіт по рейсу',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue[100]!),
                ),
                child: Column(
                  children: [
                    RouteRow(
                      icon: Icons.my_location,
                      label: 'Звідки',
                      title: provider.startPlace?.name ?? '-',
                      subtitle: provider.startPlace?.fullAddress,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 11),
                          Container(
                            height: 40,
                            width: 2,
                            color: Colors.blue[300],
                          ),
                          const SizedBox(width: 16),
                          Text(
                            '${result.totalDistance.toStringAsFixed(1)} км',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            '•',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            formatDuration(
                              provider.routeData?.durationMin ?? 0,
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                    RouteRow(
                      icon: Icons.flag,
                      label: 'Куди',
                      title: provider.endPlace?.name ?? '-',
                      subtitle: provider.endPlace?.fullAddress,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Text(
                'Фінанси',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              FinanceRow(
                label: 'Дохід (Фрахт)',
                amount: result.revenue,
                currency: reportCurrency,
                isPositive: true,
                isBold: true,
                secondaryText: originalCurrencyCode != 'UAH'
                    ? '(${originalRevenue.toStringAsFixed(0)} $originalCurrencyCode)'
                    : null,
              ),
              const Divider(height: 24),

              FinanceRow(
                label: 'Паливо',
                amount: -result.fuelCost,
                currency: reportCurrency,
              ),
              FinanceRow(
                label: 'ЗП Водія',
                amount: -result.driverSalary,
                currency: reportCurrency,
              ),
              FinanceRow(
                label: 'Платні дороги',
                amount: -result.roadTollCost,
                currency: reportCurrency,
              ),
              FinanceRow(
                label: 'Амортизація',
                amount: -result.amortizationCost,
                currency: reportCurrency,
              ),
              FinanceRow(
                label: 'Інші витрати',
                amount: -result.otherExpenses,
                currency: reportCurrency,
              ),

              const Divider(height: 24, thickness: 1),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Всього витрат',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  Text(
                    '${result.totalExpenses.toStringAsFixed(0)} $reportCurrency',
                    style: TextStyle(
                      color: Colors.grey[800],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: result.netProfit >= 0
                      ? Colors.green[50]
                      : Colors.red[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: result.netProfit >= 0
                        ? Colors.green[200]!
                        : Colors.red[200]!,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ЧИСТИЙ ПРИБУТОК',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: result.netProfit >= 0
                            ? Colors.green[800]
                            : Colors.red[800],
                      ),
                    ),
                    Text(
                      '${result.netProfit.toStringAsFixed(0)} $reportCurrency',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: result.netProfit >= 0
                            ? Colors.green[800]
                            : Colors.red[800],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Text(
                'Ресурси',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ResourceRow(
                icon: Icons.person,
                label: 'Водій',
                value: provider.selectedDriver?.name ?? '-',
                sub:
                    '${provider.selectedDriver?.ratePerKm} $reportCurrency/км',
              ),
              const SizedBox(height: 8),
              ResourceRow(
                icon: Icons.local_shipping,
                label: 'Тягач',
                value: provider.selectedTruck?.name ?? '-',
                sub: '${provider.selectedTruck?.consumption} л/100км',
              ),

              const SizedBox(height: 24),

              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () => provider.returnToEditMode(),
                  label: const Text('ПОВЕРНУТИСЬ ДО ПАРАМЕТРІВ'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RouteRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String title;
  final String? subtitle;

  const RouteRow({
    super.key,
    required this.icon,
    required this.label,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 24, color: Colors.blue[700]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class FinanceRow extends StatelessWidget {
  final String label;
  final double amount;
  final String currency;
  final bool isPositive;
  final bool isBold;
  final String? secondaryText;

  const FinanceRow({
    super.key,
    required this.label,
    required this.amount,
    required this.currency,
    this.isPositive = false,
    this.isBold = false,
    this.secondaryText,
  });

  @override
  Widget build(BuildContext context) {
    final Color valueColor = isPositive
        ? Colors.green[700]!
        : (amount == 0 ? Colors.grey : Colors.red[700]!);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isBold ? 16 : 14,
              fontWeight: isBold
                  ? FontWeight.bold
                  : FontWeight.normal,
              color: Colors.grey[800],
            ),
          ),

          RichText(
            textAlign: TextAlign.end,
            text: TextSpan(
              style: DefaultTextStyle.of(context).style,
              children: [
                TextSpan(
                  text:
                      '${amount > 0 && isPositive ? '+' : ''}${amount.toStringAsFixed(0)} ', // Пробіл після цифри
                  style: TextStyle(
                    fontSize: isBold ? 16 : 14,
                    fontWeight: isBold
                        ? FontWeight.bold
                        : FontWeight.w500,
                    color: valueColor,
                  ),
                ),

                TextSpan(
                  text: currency,
                  style: TextStyle(
                    fontSize: isBold ? 14 : 13,
                    fontWeight: FontWeight.normal,
                    color: valueColor,
                  ),
                ),

                if (secondaryText != null)
                  TextSpan(
                    text: ' $secondaryText',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.normal,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ResourceRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String sub;

  const ResourceRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[600], size: 20),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const Spacer(),
          Text(
            sub,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
