import 'package:flutter/material.dart';
import 'package:quesadillo/app_colors.dart';

class const AppTextField({
  super.key,
  required final String label,
  required final TextEditingController controller,
  final GlobalKey<FormFieldState<String>>? fieldKey,
  final bool obscureText = false,
  final TextInputType? keyboardType,
  final FormFieldValidator<String>? validator,
  final Iterable<String>? autofillHints,
}) extends StatelessWidget {
  OutlineInputBorder _border(Color color, double width) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          key: fieldKey,
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          validator: validator,
          autofillHints: autofillHints,
          style: const TextStyle(fontSize: 18, color: AppColors.text),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 18,
            ),
            border: _border(AppColors.outline, 1),
            enabledBorder: _border(AppColors.outline, 1),
            focusedBorder: _border(AppColors.turquoise, 2),
            errorBorder: _border(AppColors.error, 2),
            focusedErrorBorder: _border(AppColors.error, 2),
            errorMaxLines: 2,
            errorStyle: const TextStyle(fontSize: 16, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
