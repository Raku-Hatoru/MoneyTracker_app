import 'package:flutter/material.dart';
import 'bauhaus_colors.dart';
import 'bauhaus_theme.dart';

enum BauhausButtonVariant { primary, secondary, tertiary, outline }

enum BauhausBadgeShape { square, circle, triangle, none }

class BauhausCard extends StatelessWidget {
  const BauhausCard({
    super.key,
    required this.child,
    this.backgroundColor,
    this.padding = const EdgeInsets.all(16),
    this.showShadow = true,
    this.borderWidth = BauhausTheme.borderThick,
    this.leftStripeColor,
  });

  final Widget child;
  final Color? backgroundColor;
  final EdgeInsetsGeometry padding;
  final bool showShadow;
  final double borderWidth;
  final Color? leftStripeColor;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? c.surfaceCard,
        border: Border.all(color: c.border, width: borderWidth),
        borderRadius: BorderRadius.zero,
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: c.shadow,
                  offset: BauhausTheme.shadowOffset,
                  blurRadius: 0,
                  spreadRadius: 0,
                ),
              ]
            : null,
      ),
      child: leftStripeColor != null
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 14,
                    decoration: BoxDecoration(
                      color: leftStripeColor,
                      border: Border(
                        right: BorderSide(color: c.border, width: borderWidth),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(padding: padding, child: child),
                  ),
                ],
              ),
            )
          : Padding(padding: padding, child: child),
    );
  }
}

class BauhausButton extends StatefulWidget {
  const BauhausButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = BauhausButtonVariant.primary,
    this.trailingIcon,
    this.leadingIcon,
    this.isLoading = false,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final BauhausButtonVariant variant;
  final IconData? trailingIcon;
  final IconData? leadingIcon;
  final bool isLoading;
  final bool expanded;

  @override
  State<BauhausButton> createState() => _BauhausButtonState();
}

class _BauhausButtonState extends State<BauhausButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final enabled = widget.onPressed != null && !widget.isLoading;

    final (bg, fg) = switch (widget.variant) {
      BauhausButtonVariant.primary => (c.primaryRed, c.onPrimaryRed),
      BauhausButtonVariant.secondary => (c.secondaryYellow, c.onSecondaryYellow),
      BauhausButtonVariant.tertiary => (c.tertiaryBlue, c.onTertiaryBlue),
      BauhausButtonVariant.outline => (c.surfaceCard, c.ink),
    };

    final offset = _pressed && enabled
        ? BauhausTheme.shadowOffsetPressed
        : BauhausTheme.shadowOffset;
    final translation = _pressed && enabled ? const Offset(2, 2) : Offset.zero;

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      onTap: enabled ? widget.onPressed : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: Matrix4.translationValues(translation.dx, translation.dy, 0),
        width: widget.expanded ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: enabled ? bg : bg.withValues(alpha: 0.65),
          border: Border.all(
            color: c.border,
            width: BauhausTheme.borderThick,
          ),
          borderRadius: BorderRadius.zero,
          boxShadow: [
            BoxShadow(
              color: c.shadow,
              offset: offset,
              blurRadius: 0,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: widget.trailingIcon != null
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.center,
          children: [
            if (widget.leadingIcon != null) ...[
              Icon(widget.leadingIcon, color: fg, size: 20),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                widget.label.toUpperCase(),
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: fg,
                    ),
              ),
            ),
            if (widget.isLoading) ...[
              const SizedBox(width: 12),
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(fg),
                ),
              ),
            ] else if (widget.trailingIcon != null) ...[
              const SizedBox(width: 12),
              Icon(widget.trailingIcon, color: fg, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}

class BauhausInput extends StatefulWidget {
  const BauhausInput({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.suffixWidget,
    this.onSubmitted,
    this.autofillHints,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final Widget? suffixWidget;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;

  @override
  State<BauhausInput> createState() => _BauhausInputState();
}

class _BauhausInputState extends State<BauhausInput> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (mounted) {
        setState(() => _focused = _focusNode.hasFocus);
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label.toUpperCase(),
          style: theme.textTheme.labelMedium?.copyWith(color: c.ink),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: _focused ? c.focusHighlight : c.surfaceCard,
            border: Border.all(
              color: c.border,
              width: _focused ? 3.0 : 2.0,
            ),
            borderRadius: BorderRadius.zero,
          ),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  focusNode: _focusNode,
                  controller: widget.controller,
                  obscureText: widget.obscureText,
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  validator: widget.validator,
                  onFieldSubmitted: widget.onSubmitted,
                  autofillHints: widget.autofillHints,
                  style: theme.textTheme.bodyMedium?.copyWith(color: c.ink),
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    hintStyle:
                        theme.textTheme.bodyMedium?.copyWith(color: c.inkMuted),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    errorStyle: theme.textTheme.bodySmall?.copyWith(
                      color: c.primaryRed,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (widget.suffixWidget != null) widget.suffixWidget!,
            ],
          ),
        ),
      ],
    );
  }
}

class BauhausBadge extends StatelessWidget {
  const BauhausBadge({
    super.key,
    required this.label,
    this.backgroundColor,
    this.foregroundColor,
    this.shape = BauhausBadgeShape.none,
    this.shapeColor,
  });

  final String label;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final BauhausBadgeShape shape;
  final Color? shapeColor;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final bg = backgroundColor ?? c.secondaryYellow;
    final fg = foregroundColor ?? c.onSecondaryYellow;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: c.border, width: 2),
        borderRadius: BorderRadius.zero,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (shape != BauhausBadgeShape.none) ...[
            BauhausPrimitiveIcon(
              shape: shape,
              color: shapeColor ?? c.primaryRed,
              borderColor: c.border,
              size: 10,
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}

class BauhausPrimitiveIcon extends StatelessWidget {
  const BauhausPrimitiveIcon({
    super.key,
    required this.shape,
    required this.color,
    required this.borderColor,
    this.size = 12,
  });

  final BauhausBadgeShape shape;
  final Color color;
  final Color borderColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return switch (shape) {
      BauhausBadgeShape.circle => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 1.5),
          ),
        ),
      BauhausBadgeShape.square => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: borderColor, width: 1.5),
          ),
        ),
      BauhausBadgeShape.triangle => CustomPaint(
          size: Size(size, size),
          painter: _TrianglePainter(fillColor: color, borderColor: borderColor),
        ),
      BauhausBadgeShape.none => const SizedBox.shrink(),
    };
  }
}

class _TrianglePainter extends CustomPainter {
  const _TrianglePainter({required this.fillColor, required this.borderColor});

  final Color fillColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, Paint()..color = fillColor);
    canvas.drawPath(
      path,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _TrianglePainter oldDelegate) =>
      oldDelegate.fillColor != fillColor ||
      oldDelegate.borderColor != borderColor;
}
