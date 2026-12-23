import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stride_domain/stride_domain.dart';

import '../../../app/spacing.dart';

typedef BodyDetails = ({Gender gender, int age, int heightCm, double weightKg});

/// Gender, age, height and weight. Used in onboarding and in Personal info.
///
/// Call [BodyDetailsFormState.submit] through a [GlobalKey] to read it.
class BodyDetailsForm extends StatefulWidget {
  const BodyDetailsForm({this.initial, super.key});

  final BodyDetails? initial;

  @override
  State<BodyDetailsForm> createState() => BodyDetailsFormState();
}

class BodyDetailsFormState extends State<BodyDetailsForm> {
  final _formKey = GlobalKey<FormState>();
  late Gender _gender = widget.initial?.gender ?? Gender.female;
  late final _age = TextEditingController(text: widget.initial?.age.toString());
  late final _height = TextEditingController(
    text: widget.initial?.heightCm.toString(),
  );
  late final _weight = TextEditingController(
    // 60.0 reads better as 60.
    text: widget.initial?.weightKg.toString().replaceFirst(RegExp(r'\.0$'), ''),
  );

  @override
  void dispose() {
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  /// The details, or null when something still needs fixing.
  BodyDetails? submit() {
    if (!_formKey.currentState!.validate()) return null;
    return (
      gender: _gender,
      age: int.parse(_age.text),
      heightCm: int.parse(_height.text),
      weightKg: double.parse(_weight.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.m,
        children: [
          Wrap(
            spacing: AppSpacing.s,
            children: [
              for (final gender in Gender.values)
                ChoiceChip(
                  label: Text(switch (gender) {
                    Gender.female => 'Female',
                    Gender.male => 'Male',
                    Gender.other => 'Other',
                  }),
                  selected: gender == _gender,
                  onSelected: (_) => setState(() => _gender = gender),
                ),
            ],
          ),
          _NumberField(
            controller: _age,
            label: 'Age',
            unit: 'years',
            min: 13,
            max: 100,
          ),
          _NumberField(
            controller: _height,
            label: 'Height',
            unit: 'cm',
            min: 100,
            max: 250,
          ),
          _NumberField(
            controller: _weight,
            label: 'Weight',
            unit: 'kg',
            min: 30,
            max: 300,
            decimal: true,
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    required this.unit,
    required this.min,
    required this.max,
    this.decimal = false,
    this.isLast = false,
  });

  final TextEditingController controller;
  final String label;
  final String unit;
  final int min;
  final int max;
  final bool decimal;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label, suffixText: unit),
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          decimal ? RegExp(r'^\d*\.?\d*') : RegExp(r'\d'),
        ),
      ],
      validator: (text) {
        final value = double.tryParse(text ?? '');
        final inRange = value != null && value >= min && value <= max;
        return inRange ? null : 'Enter a number from $min to $max';
      },
    );
  }
}
