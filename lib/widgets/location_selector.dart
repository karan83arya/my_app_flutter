import 'package:flutter/material.dart';
import '../api_service.dart';
import 'form_widget.dart';

class LocationSelector extends StatefulWidget {
  final bool enabled;
  final Function(int?, int?, int?) onChanged;

  final int? initialCountry;
  final int? initialState;
  final int? initialCity;

  const LocationSelector({
    super.key,
    required this.onChanged,
    this.enabled = true,
    this.initialCountry,
    this.initialState,
    this.initialCity,
  });

  @override
  State<LocationSelector> createState() => _LocationSelectorState();
}

class _LocationSelectorState extends State<LocationSelector> {
  List countries = [];
  List states = [];
  List cities = [];

  int? selectedCountry;
  int? selectedState;
  int? selectedCity;

  @override
  void initState() {
    super.initState();
    loadCountries();
  }

  Future<void> loadCountries() async {
    countries = await ApiService.getCountries();

    selectedCountry = widget.initialCountry ?? 105;

    await loadStates(selectedCountry!);

    setState(() {});
  }

  Future<void> loadStates(int countryId) async {
    states = await ApiService.getStates(countryId);

    selectedState = widget.initialState;
    if (selectedState != null) {
      await loadCities(selectedState!);
    }

    setState(() {});
  }

  Future<void> loadCities(int stateId) async {
    cities = await ApiService.getCities(stateId);
    selectedCity = widget.initialCity;
    setState(() {});
  }

  void notifyParent() {
    widget.onChanged(selectedCountry, selectedState, selectedCity);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppDropdown(
          label: "Country",
          value: selectedCountry,
          items: countries,
          onChanged: widget.enabled
              ? (val) async {
                  selectedCountry = val;
                  selectedState = null;
                  selectedCity = null;

                  await loadStates(val!);
                  notifyParent();
                }
              : null,
        ),

        AppDropdown(
          label: "State",
          value: selectedState,
          items: states,
          onChanged: widget.enabled
              ? (val) async {
                  selectedState = val;
                  selectedCity = null;

                  await loadCities(val!);
                  notifyParent();
                }
              : null,
        ),

        AppDropdown(
          label: "City",
          value: selectedCity,
          items: cities,
          onChanged: widget.enabled
              ? (val) {
                  selectedCity = val;
                  notifyParent();
                  setState(() {});
                }
              : null,
        ),
      ],
    );
  }
}