import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/gy_motion.dart';
import '../foundation/gy_radii.dart';
import '../foundation/gy_shape.dart';
import '../foundation/gy_theme.dart';

/// Shape of the [GyTextField] input box.
enum GyTextFieldShape { squircle, pill }

/// Labelled input with focus ring, prefix/suffix icons, helper text, error
/// state, optional pill search silhouette, and character counter.
class GyTextField extends StatefulWidget {
  const GyTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.prefix,
    this.suffix,
    this.shape = GyTextFieldShape.squircle,
    this.maxLength,
    this.showCounter = false,
    this.obscureText = false,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.width,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hint;
  final String? helper;
  final String? error;
  final Widget? prefix;
  final Widget? suffix;
  final GyTextFieldShape shape;
  final int? maxLength;
  final bool showCounter;
  final bool obscureText;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final double? width;
  final bool autofocus;

  @override
  State<GyTextField> createState() => _GyTextFieldState();
}

class _GyTextFieldState extends State<GyTextField> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _ownsController = false;
  bool _ownsFocus = false;

  bool get _hasError => widget.error != null && widget.error!.isNotEmpty;
  bool get _focused => _focusNode.hasFocus;

  @override
  void initState() {
    super.initState();
    _attachController();
    _attachFocus();
  }

  @override
  void didUpdateWidget(covariant GyTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (_ownsController) {
        _controller.dispose();
      } else {
        _controller.removeListener(_handleChange);
      }
      _attachController();
    }
    if (oldWidget.focusNode != widget.focusNode) {
      if (_ownsFocus) {
        _focusNode.dispose();
      } else {
        _focusNode.removeListener(_handleFocus);
      }
      _attachFocus();
    }
  }

  void _attachController() {
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_handleChange);
  }

  void _attachFocus() {
    _ownsFocus = widget.focusNode == null;
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_handleFocus);
  }

  void _handleChange() {
    if (mounted) setState(() {});
  }

  void _handleFocus() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_handleChange);
    _focusNode.removeListener(_handleFocus);
    if (_ownsController) _controller.dispose();
    if (_ownsFocus) _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    final colors = theme.colors;
    final type = theme.typography;
    final radius = widget.shape == GyTextFieldShape.pill ? 23.0 : GyRadii.textField;

    final Color labelColor;
    final Color borderColor;
    final List<BoxShadow>? ring;

    if (_hasError) {
      labelColor = colors.error;
      borderColor = colors.error;
      ring = [
        BoxShadow(color: colors.errorRing, spreadRadius: 3),
      ];
    } else if (_focused) {
      labelColor = colors.accentLight;
      borderColor = colors.accent;
      ring = [
        BoxShadow(color: colors.focusRing, spreadRadius: 3),
      ];
    } else {
      labelColor = colors.textSecondary;
      borderColor = colors.hairlineStrong;
      ring = null;
    }

    final helperText = _hasError
        ? widget.error
        : widget.showCounter && widget.maxLength != null
            ? '${_controller.text.characters.length} / ${widget.maxLength}'
            : widget.helper;

    final helperColor = _hasError ? colors.error : colors.textSecondary;

    Widget field = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: type.label.copyWith(color: labelColor),
          ),
          const SizedBox(height: 7),
        ],
        AnimatedContainer(
          duration: GyMotion.fast,
          curve: GyMotion.standard,
          height: 46,
          decoration: ShapeDecoration(
            color: colors.surface,
            shape: gySquircleBorder(
              radius: radius,
              side: BorderSide(color: borderColor),
            ),
            shadows: ring,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              if (widget.prefix != null) ...[
                IconTheme(
                  data: IconThemeData(
                    color: _focused && !_hasError
                        ? colors.accentLight
                        : colors.textSecondary,
                    size: 17,
                  ),
                  child: widget.prefix!,
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  enabled: widget.enabled,
                  obscureText: widget.obscureText,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  inputFormatters: [
                    if (widget.maxLength != null)
                      LengthLimitingTextInputFormatter(widget.maxLength),
                    ...?widget.inputFormatters,
                  ],
                  autofocus: widget.autofocus,
                  cursorColor: colors.accent,
                  cursorWidth: 1.5,
                  style: type.body.copyWith(
                    color: colors.text,
                    letterSpacing: widget.obscureText ? 3.2 : -0.07,
                  ),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: widget.hint,
                    hintStyle: type.body.copyWith(color: colors.textFaint),
                  ),
                ),
              ),
              if (widget.suffix != null) ...[
                const SizedBox(width: 10),
                IconTheme(
                  data: IconThemeData(
                    color: _hasError ? colors.error : colors.textSecondary,
                    size: 17,
                  ),
                  child: widget.suffix!,
                ),
              ],
            ],
          ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: 7),
          Text(
            helperText,
            style: type.helper.copyWith(color: helperColor),
          ),
        ],
      ],
    );

    if (widget.width != null) {
      field = SizedBox(width: widget.width, child: field);
    }

    return field;
  }
}
