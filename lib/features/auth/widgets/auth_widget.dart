import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
// Sesuaikan path import GradientButton di bawah ini (atau tekan Ctrl + . di VS Code)
import 'package:onenightfit_mobile/widgets/gradient_button.dart';

class OnfGradientText extends StatelessWidget {
  const OnfGradientText(
    this.text, {
    super.key,
    required this.style,
  });

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => AppColors.buttonGradient.createShader(
        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
      ),
      child: Text(text, style: style),
    );
  }
}

class OnfGradientButton extends StatelessWidget {
  const OnfGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.secondary400,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: GradientButton(
        label: label,
        onPressed: onPressed,
      ),
    );
  }
}

class OnfPanel extends StatelessWidget {
  const OnfPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.primary900,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary300.withValues(alpha: 0.35),
        ),
      ),
      child: child,
    );
  }
}

class OnfTaglineHeader extends StatelessWidget {
  const OnfTaglineHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary800, AppColors.primary900],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primary300.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OnfGradientText(
            'OneNightFit',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0.5,
                ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Last-minute dress code? Need formal attire for a presentation? '
            'Tired of the clothes in your closet?\n'
            'Whatever your fashion dilemma, OneNightFit has the solution!',
            style: TextStyle(
              color: AppColors.secondary100,
              fontSize: 13,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}