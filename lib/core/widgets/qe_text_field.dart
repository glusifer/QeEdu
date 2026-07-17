import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/qe_tokens.dart';

class QeTextField extends StatelessWidget {
  final String label;
  final TextEditingController? controller;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputType? keyboardType;

  const QeTextField({
    super.key,
    required this.label,
    this.controller,
    this.inputFormatters,
    this.keyboardType,
  });

  factory QeTextField.numeric({
    Key? key,
    required String label,
    TextEditingController? controller,
  }) {
    return QeTextField(
      key: key,
      label: label,
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.deny(RegExp(r'[,\s-]')),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: Theme.of(context).textTheme.labelLarge,
        border: const OutlineInputBorder(
          borderRadius: QeBorderRadius.small,
        ),
      ),
    );
  }
}
