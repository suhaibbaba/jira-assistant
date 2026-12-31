import 'package:flutter/material.dart';
import 'package:triage/theme/app_theme.dart';

InputDecoration appInputDecoration(
    {String? label, String? hint, String? errorText}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    errorText: errorText,
    errorStyle: TextStyle(fontSize: 12, color: AppColors.errorText),
    labelStyle: TextStyle(fontSize: 12, color: AppColors.text2),
    hintStyle: TextStyle(fontSize: 12, color: AppColors.text3),
    isDense: true,
    filled: true,
    fillColor: AppColors.fieldFill,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    enabledBorder: OutlineInputBorder(
      borderRadius: AppRadius.br8,
      borderSide: BorderSide(color: AppColors.fieldBorder, width: 1.5),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: AppRadius.br8,
      borderSide: BorderSide(color: AppColors.accent, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: AppRadius.br8,
      borderSide: BorderSide(color: AppColors.errorText, width: 1.5),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: AppRadius.br8,
      borderSide: BorderSide(color: AppColors.errorText, width: 2),
    ),
    border: const OutlineInputBorder(borderRadius: AppRadius.br8),
  );
}

class AppTextField extends StatelessWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hint;
  final String? errorText;
  final bool labelAbove;
  final bool obscure;
  final bool autofocus;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onSubmitted;

  const AppTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.errorText,
    this.labelAbove = false,
    this.obscure = false,
    this.autofocus = false,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscure,
      autofocus: autofocus,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      onSubmitted: onSubmitted,
      style: const TextStyle(fontSize: 13),
      decoration: appInputDecoration(
        label: labelAbove ? null : label,
        hint: hint,
        errorText: errorText,
      ),
    );

    if (!labelAbove || label == null) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label!,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textBody)),
        const SizedBox(height: 4),
        field,
      ],
    );
  }
}
