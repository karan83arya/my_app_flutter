import 'package:flutter/material.dart';

import 'package:my_app/src/core/api/api_service.dart';

import 'package:my_app/src/widgets/modern_input.dart';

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
  State<LocationSelector> createState() =>
      _LocationSelectorState();
}

class _LocationSelectorState
    extends State<LocationSelector> {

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

    countries =
        await ApiService.getCountries();

    selectedCountry =
        widget.initialCountry ?? 105;

    await loadStates(selectedCountry!);

    setState(() {});
  }

  Future<void> loadStates(
    int countryId,
  ) async {

    states =
        await ApiService.getStates(
      countryId,
    );

    selectedState =
        widget.initialState;

    if (selectedState != null) {

      await loadCities(
        selectedState!,
      );
    }

    setState(() {});
  }

  Future<void> loadCities(
    int stateId,
  ) async {

    cities =
        await ApiService.getCities(
      stateId,
    );

    selectedCity =
        widget.initialCity;

    setState(() {});
  }

  void notifyParent() {

    widget.onChanged(

      selectedCountry,

      selectedState,

      selectedCity,
    );
  }

  @override
  Widget build(BuildContext context) {

    return Column(

      children: [

        /// COUNTRY
        ModernInput(

          label: "Country",

          isDropdown: true,

          value: selectedCountry,

          items:
              countries.map((country) {

            return DropdownMenuItem(

              value: country['id'],

              child: Text(
                country['name'],
              ),
            );

          }).toList(),

          onChanged:
              widget.enabled

                  ? (val) async {

                      selectedCountry =
                          val;

                      selectedState =
                          null;

                      selectedCity =
                          null;

                      await loadStates(
                        val,
                      );

                      notifyParent();
                    }

                  : null,
        ),

        const SizedBox(height: 8),

        /// STATE
        ModernInput(

          label: "State",

          isDropdown: true,

          value: selectedState,

          items:
              states.map((state) {

            return DropdownMenuItem(

              value: state['id'],

              child: Text(
                state['name'],
              ),
            );

          }).toList(),

          onChanged:
              widget.enabled

                  ? (val) async {

                      selectedState =
                          val;

                      selectedCity =
                          null;

                      await loadCities(
                        val,
                      );

                      notifyParent();
                    }

                  : null,
        ),

        const SizedBox(height: 8),

        /// CITY
        ModernInput(

          label: "City",

          isDropdown: true,

          value: selectedCity,

          items:
              cities.map((city) {

            return DropdownMenuItem(

              value: city['id'],

              child: Text(
                city['name'],
              ),
            );

          }).toList(),

          onChanged:
              widget.enabled

                  ? (val) {

                      selectedCity =
                          val;

                      notifyParent();

                      setState(() {});
                    }

                  : null,
        ),
      ],
    );
  }
}
