import 'package:country_flags/country_flags.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:order_cost_calculator/core/imports.dart';
import 'package:order_cost_calculator/data/mocks.dart';
import 'package:toggle_switch/toggle_switch.dart';

class InputFormPanel extends StatelessWidget {
  const InputFormPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CalculatorProvider>();
    final theme = Theme.of(context);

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
                'Параметри рейсу',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<Driver>(
                      initialValue: provider.selectedDriver,
                      decoration: const InputDecoration(
                        labelText: 'Водій',
                      ),
                      borderRadius: BorderRadius.circular(12),
                      items: Mocks.drivers.map((d) {
                        return DropdownMenuItem(
                          value: d,
                          child: Text(
                            d.name,
                            style: TextStyle(
                              fontWeight: FontWeight.normal,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: provider.setDriver,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<Truck>(
                      initialValue: provider.selectedTruck,
                      decoration: const InputDecoration(
                        labelText: 'Тягач',
                      ),
                      borderRadius: BorderRadius.circular(12),
                      items: Mocks.trucks.map((t) {
                        return DropdownMenuItem(
                          value: t,
                          child: Text(
                            t.name,
                            style: TextStyle(
                              fontWeight: FontWeight.normal,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: provider.setTruck,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              _AddressSearchField(
                label: 'Звідки (Завантаження)',
                icon: Icons.my_location,
                initialValue: provider.startPlace,
                onSelected: provider.setStartPlace,
              ),
              const SizedBox(height: 12),
              _AddressSearchField(
                label: 'Куди (Вивантаження)',
                icon: Icons.flag,
                initialValue: provider.endPlace,
                onSelected: provider.setEndPlace,
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),

              Center(
                child: ToggleSwitch(
                  minWidth: double.infinity,
                  minHeight: 50,
                  initialLabelIndex: provider.paymentTypeIndex,
                  cornerRadius: 12.0,
                  activeFgColor: Colors.white,
                  inactiveBgColor: Colors.grey[200],
                  inactiveFgColor: Colors.grey[900],
                  totalSwitches: 2,
                  labels: const [
                    'Фіксована (Фрахт)',
                    'Ставка (т/км)',
                  ],
                  icons: const [Icons.attach_money, Icons.scale],
                  activeBgColors: [
                    [theme.colorScheme.primary],
                    [theme.colorScheme.primary],
                  ],
                  onToggle: (index) =>
                      provider.setPaymentType(index!),
                ),
              ),
              const SizedBox(height: 16),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      initialValue: (provider.enteredAmount > 0
                          ? provider.enteredAmount.toString()
                          : ''),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: provider.paymentTypeIndex == 0
                            ? 'Сума фрахту'
                            : 'Ставка',
                        suffixText: provider.paymentTypeIndex == 1
                            ? '/т'
                            : '',
                      ),
                      onChanged: (v) => provider.updateNumericField(
                        amount: double.tryParse(v),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (provider.paymentTypeIndex == 1) ...[
                    Expanded(
                      flex: 1,
                      child: TextFormField(
                        initialValue: provider.cargoWeight.toString(),
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Вага (т)',
                        ),
                        onChanged: (v) => provider.updateNumericField(
                          weight: double.tryParse(v),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 1,
                    child: DropdownButtonFormField<String>(
                      initialValue: provider.selectedCurrency,
                      items: ['USD', 'EUR', 'UAH']
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c),
                            ),
                          )
                          .toList(),
                      onChanged: provider.setCurrency,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Text(
                'Витрати (грн)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: provider.fuelPrice.toString(),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Ціна ДТ',
                        prefixText: '⛽ ',
                      ),
                      onChanged: (v) => provider.updateNumericField(
                        fuel: double.tryParse(v),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      initialValue: provider.amortizationPerKm
                          .toString(),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Аморт/км',
                        prefixText: '🛠️ ',
                      ),
                      onChanged: (v) => provider.updateNumericField(
                        amort: double.tryParse(v),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: provider.otherCosts.toString(),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Мийка/Стоянка',
                        prefixText: '🚿 ',
                      ),
                      onChanged: (v) => provider.updateNumericField(
                        other: double.tryParse(v),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      initialValue: provider.roadTollsSum.toString(),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Оплата доріг',
                        prefixText: '🛣️ ',
                      ),
                      onChanged: (v) => provider.updateNumericField(
                        roadTolls: double.tryParse(v),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              if (provider.errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(8),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    provider.errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),

              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: provider.isLoading
                      ? null
                      : () => provider.calculateTrip(),
                  child: provider.isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text("РОЗРАХУВАТИ МАРШРУТ"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddressSearchField extends StatefulWidget {
  final String label;
  final IconData icon;
  final Function(Place) onSelected;
  final Place? initialValue;

  const _AddressSearchField({
    required this.label,
    required this.icon,
    required this.onSelected,
    this.initialValue,
  });

  @override
  State<_AddressSearchField> createState() =>
      _AddressSearchFieldState();
}

class _AddressSearchFieldState extends State<_AddressSearchField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialValue?.name ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant _AddressSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue) {
      if (widget.initialValue != null &&
          _controller.text != widget.initialValue!.name) {
        _controller.text = widget.initialValue!.name;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TypeAheadField<Place>(
      controller: _controller,
      debounceDuration: const Duration(milliseconds: 1000),
      builder: (context, controller, focusNode) {
        return TextField(
          controller: controller,
          focusNode: focusNode,
          decoration: InputDecoration(
            labelText: widget.label,
            prefixIcon: Icon(
              widget.icon,
              color: Colors.grey,
              size: 16,
            ),
            suffixIcon: _controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(
                      Icons.clear,
                      size: 16,
                      color: Colors.grey,
                    ),
                    onPressed: () {
                      _controller.clear();
                    },
                  )
                : null,
          ),
        );
      },
      suggestionsCallback: (pattern) async {
        return await context.read<CalculatorProvider>().searchPlaces(
          pattern,
        );
      },
      itemBuilder: (context, Place suggestion) {
        return ListTile(
          leading: SizedBox(
            width: 24,
            height: 16,
            child: suggestion.countryCode != null
                ? ClipRRect(
                    borderRadius: BorderRadius.all(
                      Radius.circular(3),
                    ),
                    child: CountryFlag.fromCountryCode(
                      suggestion.countryCode!,
                    ),
                  )
                : const Icon(Icons.location_city, color: Colors.grey),
          ),
          title: Text(
            suggestion.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            suggestion.fullAddress,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
      onSelected: (Place suggestion) {
        _controller.text = suggestion.name;
        widget.onSelected(suggestion);
      },
      loadingBuilder: (context) => const Padding(
        padding: EdgeInsets.all(8.0),
        child: LinearProgressIndicator(),
      ),
      emptyBuilder: (context) => const Padding(
        padding: EdgeInsets.all(8.0),
        child: Text(
          'Адреса не знайдена',
          style: TextStyle(color: Colors.grey),
        ),
      ),
    );
  }
}
