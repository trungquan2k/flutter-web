import 'package:flutter/material.dart';

enum AppTextVariant {
  display,
  headline,
  title,
  body,
  bodySmall,
  label,
  caption,
}

/// Theme-aware text with stable variants for reuse & widget tests.
class AppText extends StatelessWidget {
  const AppText(
    this.data, {
    super.key,
    this.variant = AppTextVariant.body,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.fontWeight,
    this.selectable = false,
  });

  const AppText.display(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.fontWeight,
    this.selectable = false,
  }) : variant = AppTextVariant.display;

  const AppText.headline(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.fontWeight,
    this.selectable = false,
  }) : variant = AppTextVariant.headline;

  const AppText.title(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.fontWeight,
    this.selectable = false,
  }) : variant = AppTextVariant.title;

  const AppText.body(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.fontWeight,
    this.selectable = false,
  }) : variant = AppTextVariant.body;

  const AppText.bodySmall(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.fontWeight,
    this.selectable = false,
  }) : variant = AppTextVariant.bodySmall;

  const AppText.label(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.fontWeight,
    this.selectable = false,
  }) : variant = AppTextVariant.label;

  const AppText.caption(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.fontWeight,
    this.selectable = false,
  }) : variant = AppTextVariant.caption;

  final String data;
  final AppTextVariant variant;
  final Color? color;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final FontWeight? fontWeight;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final style = _resolveStyle(Theme.of(context).textTheme)?.copyWith(
      color: color,
      fontWeight: fontWeight,
    );

    if (selectable) {
      return SelectableText(
        data,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
      );
    }

    return Text(
      data,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }

  TextStyle? _resolveStyle(TextTheme theme) {
    return switch (variant) {
      AppTextVariant.display => theme.displaySmall,
      AppTextVariant.headline => theme.headlineMedium,
      AppTextVariant.title => theme.titleLarge,
      AppTextVariant.body => theme.bodyMedium,
      AppTextVariant.bodySmall => theme.bodySmall,
      AppTextVariant.label => theme.labelLarge,
      AppTextVariant.caption => theme.labelSmall,
    };
  }
}
