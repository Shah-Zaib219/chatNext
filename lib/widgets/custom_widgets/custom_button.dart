import 'package:flutter/material.dart';

/// Full-width button that shows a spinner while loading.
class CustomButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback onPressed;
  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white,
              ),
            )
          : Text(label),
    );
  }
}
