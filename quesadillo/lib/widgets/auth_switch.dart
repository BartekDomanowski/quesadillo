import 'package:flutter/material.dart';
import 'package:quesadillo/app_colors.dart';

class const AuthSwitch({
  super.key,
  required final String question,
  required final String action,
  required final VoidCallback? onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Wrap(
        alignment: WrapAlignment.center,
        children: [
          Text(
            '$question ',
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.onPrimaryMuted,
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Text(
              action,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
