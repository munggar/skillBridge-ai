// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';

import 'design_tokens.dart';
import 'orbit_navigation.dart';

abstract final class SbColors {
  static const paper = Color(0xFFF4F7FB);
  static const ink = Color(0xFF1D2A42);
  static const muted = Color(0xFF68768C);
  static const teal = Color(0xFF4168C8);
  static const indigo = Color(0xFF354F9F);
  static const mint = Color(0xFFDDECE8);
  static const paleMint = Color(0xFFEDF5F1);
  static const paleBlue = Color(0xFFECF1FA);
  static const cloud = Color(0xFFFFFFFF);
  static const line = Color(0xFFE2E8F0);
  static const amber = Color(0xFF936A35);
  static const red = Color(0xFFB33C4B);
}

class WorkflowScaffold extends StatelessWidget {
  const WorkflowScaffold({
    super.key,
    required this.title,
    required this.child,
    this.onBack,
    this.footer,
    this.selectedTab,
  });

  final String title;
  final Widget child;
  final VoidCallback? onBack;
  final Widget? footer;
  final int? selectedTab;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: SbColors.paper,
    resizeToAvoidBottomInset: true,
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF8FAFD), Color(0xFFF0F4F9)],
        ),
      ),
      child: Column(
        children: [
          OrbitHeader(
            title,
            back:
                onBack ??
                (Navigator.canPop(context)
                    ? () => Navigator.maybePop(context)
                    : null),
            rank: selectedTab != null,
            brand: selectedTab == null,
          ),
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: SbSpacing.pagePadding(
                context,
                top: 12,
                bottom: SbSpacing.xxxxl,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: child,
                ),
              ),
            ),
          ),
          ?footer,
          if (MediaQuery.viewInsetsOf(context).bottom == 0 && selectedTab != null)
            OrbitNav(selected: selectedTab!),
        ],
      ),
    ),
  );
}

class WorkflowBottomAction extends StatelessWidget {
  const WorkflowBottomAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  @override
  Widget build(BuildContext context) => Padding(
    padding: SbSpacing.pagePadding(
      context,
      top: SbSpacing.sm,
      bottom: SbSpacing.sm,
    ),
    child: WorkflowPrimaryButton(
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
    ),
  );
}

class WorkflowPrimaryButton extends StatelessWidget {
  const WorkflowPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.background = SbColors.teal,
    this.isLoading = false,
    this.icon,
  });
  final String label;
  final VoidCallback? onPressed;
  final Color background;
  final bool isLoading;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 54),
        backgroundColor: background,
        disabledBackgroundColor: background.withValues(alpha: .65),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        elevation: 0,
        shadowColor: background.withValues(alpha: .12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        child: isLoading
            ? Row(
                key: const ValueKey('loading'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(label, textAlign: TextAlign.center),
                ],
              )
            : Row(
                key: const ValueKey('ready'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'SourceSans3',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
      ),
    ),
  );
}

class WorkflowEyebrow extends StatelessWidget {
  const WorkflowEyebrow(this.text, {super.key, this.color = SbColors.teal});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: TextStyle(
      fontFamily: 'SourceSans3',
      fontSize: 12,
      fontWeight: FontWeight.w600,
      height: 16 / 12,
      letterSpacing: 0,
      color: color,
    ),
  );
}

class WorkflowHero extends StatelessWidget {
  const WorkflowHero(this.text, {super.key, this.size = 28});
  final String text;
  final double size;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontSize: size,
      height: 1.2,
      fontWeight: FontWeight.w700,
      color: SbColors.ink,
    ),
  );
}

/// A short, one-shot scramble reveal for a hero heading.
class WorkflowScrambleText extends StatefulWidget {
  const WorkflowScrambleText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.textAlign,
    this.duration = const Duration(milliseconds: 720),
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextAlign? textAlign;
  final Duration duration;

  @override
  State<WorkflowScrambleText> createState() => _WorkflowScrambleTextState();
}

class _WorkflowScrambleTextState extends State<WorkflowScrambleText>
    with SingleTickerProviderStateMixin {
  static const _glyphs = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..forward();

  @override
  void didUpdateWidget(covariant WorkflowScrambleText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _controller.duration = widget.duration;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _frame(double progress) {
    final visible = (progress * widget.text.length).floor();
    final phase = (progress * 41).floor();
    final output = StringBuffer();
    for (var i = 0; i < widget.text.length; i++) {
      final char = widget.text[i];
      final code = char.codeUnitAt(0);
      final isAlphaNumeric =
          (code >= 48 && code <= 57) ||
          (code >= 65 && code <= 90) ||
          (code >= 97 && code <= 122);
      if (i < visible || !isAlphaNumeric) {
        output.write(char);
      } else {
        output.write(_glyphs[(i * 11 + phase * 7) % _glyphs.length]);
      }
    }
    return output.toString();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Semantics(
      label: widget.text,
      child: ExcludeSemantics(
        child: reduceMotion
            ? Text(
                widget.text,
                maxLines: widget.maxLines,
                textAlign: widget.textAlign,
                style: widget.style,
              )
            : AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => Text(
                  _frame(_controller.value),
                  maxLines: widget.maxLines,
                  textAlign: widget.textAlign,
                  style: widget.style,
                ),
              ),
      ),
    );
  }
}

/// Counts up when a dashboard value changes, without jumping on rebuilds.
class WorkflowNumberTicker extends StatefulWidget {
  const WorkflowNumberTicker({
    super.key,
    required this.value,
    this.prefix = '',
    this.suffix = '',
    this.style,
    this.duration = const Duration(milliseconds: 680),
  });

  final int value;
  final String prefix;
  final String suffix;
  final TextStyle? style;
  final Duration duration;

  @override
  State<WorkflowNumberTicker> createState() => _WorkflowNumberTickerState();
}

class _WorkflowNumberTickerState extends State<WorkflowNumberTicker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late Animation<double> _count;
  double _from = 0;

  @override
  void initState() {
    super.initState();
    _count = Tween<double>(
      begin: 0,
      end: widget.value.toDouble(),
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant WorkflowNumberTicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _from = _count.value;
      _controller.duration = widget.duration;
      _count = Tween<double>(
        begin: _from,
        end: widget.value.toDouble(),
      ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = widget.style ??
        const TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 23,
          fontWeight: FontWeight.w800,
          color: SbColors.ink,
        );
    if (MediaQuery.of(context).disableAnimations) {
      return Text(
        '${widget.prefix}${widget.value}${widget.suffix}',
        style: textStyle,
        maxLines: 1,
        overflow: TextOverflow.clip,
      );
    }
    return AnimatedBuilder(
      animation: _count,
      builder: (context, child) => Text(
        '${widget.prefix}${_count.value.round()}${widget.suffix}',
        style: textStyle,
        maxLines: 1,
        overflow: TextOverflow.clip,
      ),
    );
  }
}

/// Three layered cards with restrained motion and swipe-to-cycle interaction.
class WorkflowStackingCards extends StatefulWidget {
  const WorkflowStackingCards({
    super.key,
    required this.cards,
    this.height = 150,
    this.hint = 'Geser kartu untuk melihat ringkasan lainnya',
  });

  final List<Widget> cards;
  final double height;
  final String hint;

  @override
  State<WorkflowStackingCards> createState() => _WorkflowStackingCardsState();
}

class _WorkflowStackingCardsState extends State<WorkflowStackingCards> {
  int _active = 0;

  void _advance(int direction) {
    if (widget.cards.length < 2) return;
    setState(() {
      _active = (_active + direction + widget.cards.length) % widget.cards.length;
    });
  }

  @override
  void didUpdateWidget(covariant WorkflowStackingCards oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.cards.length != oldWidget.cards.length) {
      _active = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cards.isEmpty) return const SizedBox.shrink();
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final layers = widget.cards.length < 3 ? widget.cards.length : 3;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: widget.cards.length > 1,
          label: 'Kartu ${_active + 1} dari ${widget.cards.length}. ${widget.hint}',
          child: GestureDetector(
            onTap: () => _advance(1),
            onHorizontalDragEnd: (details) {
              final velocity = details.primaryVelocity ?? 0;
              if (velocity.abs() < 100) return;
              _advance(velocity < 0 ? 1 : -1);
            },
            child: SizedBox(
              height: widget.height,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (var layer = layers - 1; layer >= 0; layer--)
                    AnimatedPositioned(
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 420),
                      curve: Curves.easeOutCubic,
                      top: layer == 0 ? 14 : (layer == 1 ? 7 : 0),
                      left: layer * 8,
                      right: layer * 8,
                      bottom: 0,
                      child: AnimatedScale(
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 420),
                        curve: Curves.easeOutCubic,
                        scale: layer == 0 ? 1 : 1 - layer * .025,
                        alignment: Alignment.topCenter,
                        child: IgnorePointer(
                          ignoring: layer != 0,
                          child: widget.cards[(_active + layer) % widget.cards.length],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (widget.cards.length > 1) ...[
          const SizedBox(height: 7),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < widget.cards.length; i++)
                AnimatedContainer(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  width: i == _active ? 17 : 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: i == _active ? SbColors.teal : const Color(0xFFD5DDE8),
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class WorkflowBody extends StatelessWidget {
  const WorkflowBody(
    this.text, {
    super.key,
    this.size = 14,
    this.color = SbColors.muted,
    this.maxLines,
    this.overflow = TextOverflow.ellipsis,
  });
  final String text;
  final double size;
  final Color color;
  final int? maxLines;
  final TextOverflow overflow;
  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: maxLines,
    overflow: maxLines == null ? null : overflow,
    style: TextStyle(
      fontFamily: 'SourceSans3',
      fontSize: size,
      height: 1.46,
      color: color,
    ),
  );
}

class WorkflowCard extends StatelessWidget {
  const WorkflowCard({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.padding = const EdgeInsets.all(SbSpacing.cardInset),
    this.borderColor = SbColors.line,
  });
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final Color borderColor;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      border: Border.all(color: borderColor.withValues(alpha: .78)),
      borderRadius: BorderRadius.circular(22),
      boxShadow: const [
        BoxShadow(
          color: Color(0x071D2A42),
          blurRadius: 24,
          spreadRadius: 0,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: Material(
      type: MaterialType.transparency,
      child: child,
    ),
  );
}

class WorkflowStatus extends StatelessWidget {
  const WorkflowStatus(
    this.label, {
    super.key,
    this.color = SbColors.paleBlue,
    this.foreground = SbColors.indigo,
  });
  final String label;
  final Color color;
  final Color foreground;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: SbSpacing.statusHorizontalInset,
      vertical: SbSpacing.statusVerticalInset,
    ),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(9),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontFamily: 'SourceSans3',
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: foreground,
      ),
    ),
  );
}

class WorkflowTextField extends StatelessWidget {
  const WorkflowTextField({
    super.key,
    required this.label,
    required this.controller,
    this.maxLines = 1,
    this.keyboardType,
    this.errorText,
    this.hintText,
  });
  final String label;
  final TextEditingController controller;
  final int maxLines;
  final TextInputType? keyboardType;
  final String? errorText;
  final String? hintText;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontFamily: 'SourceSans3',
          fontSize: 16,
          color: SbColors.ink,
        ),
      ),
      const SizedBox(height: SbSpacing.fieldLabelGap),
      TextField(
        controller: controller,
        maxLines: maxLines,
        minLines: maxLines > 1 ? 3 : 1,
        keyboardType: keyboardType,
        textInputAction: maxLines == 1
            ? TextInputAction.next
            : TextInputAction.newline,
        style: const TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 16,
          color: SbColors.ink,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          errorText: errorText,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: SbColors.line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: SbColors.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: SbColors.teal, width: 1.6),
          ),
        ),
      ),
    ],
  );
}

/// Subtle animated skeleton for content-first loading.
class _ShimmerBlock extends StatefulWidget {
  const _ShimmerBlock({
    this.height = 12,
    this.width,
    this.radius = 8,
  });
  final double height;
  final double? width;
  final double radius;

  @override
  State<_ShimmerBlock> createState() => _ShimmerBlockState();
}

class _ShimmerBlockState extends State<_ShimmerBlock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1250),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) => Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Color.lerp(
          const Color(0xFFE7ECF3),
          const Color(0xFFF4F7FA),
          _controller.value,
        ),
        borderRadius: BorderRadius.circular(widget.radius),
      ),
    ),
  );
}

class WorkflowLoadingState extends StatelessWidget {
  const WorkflowLoadingState({
    super.key,
    this.message = 'Menyiapkan tampilan…',
    this.compact = false,
  });

  final String message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Semantics(
        liveRegion: true,
        label: message,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              const SizedBox(
                width: 19,
                height: 19,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: SbColors.teal,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: WorkflowBody(message, size: 13, color: SbColors.ink),
              ),
              const SizedBox(width: 12),
              const SizedBox(width: 52, child: _ShimmerBlock(height: 7, radius: 9)),
            ],
          ),
        ),
      );
    }

    return Semantics(
      liveRegion: true,
      label: message,
      child: WorkflowCard(
        color: const Color(0xFFFCFDFE),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: SbColors.paleBlue,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: SbColors.indigo,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WorkflowBody(
                        message,
                        color: SbColors.ink,
                        size: 13,
                      ),
                      const SizedBox(height: 7),
                      const FractionallySizedBox(
                        widthFactor: .46,
                        child: _ShimmerBlock(height: 7, radius: 8),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const _ShimmerBlock(height: 15, width: 116),
            const SizedBox(height: 10),
            const _ShimmerBlock(height: 42, radius: 14),
            const SizedBox(height: 10),
            Row(
              children: const [
                Expanded(child: _ShimmerBlock(height: 60, radius: 15)),
                SizedBox(width: 9),
                Expanded(child: _ShimmerBlock(height: 60, radius: 15)),
                SizedBox(width: 9),
                Expanded(child: _ShimmerBlock(height: 60, radius: 15)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A compact visual summary of a multi-step journey.
class WorkflowJourneyProgress extends StatelessWidget {
  const WorkflowJourneyProgress({
    super.key,
    required this.title,
    required this.completed,
    required this.steps,
    this.subtitle,
    this.accent = SbColors.teal,
  });

  final String title;
  final int completed;
  final List<String> steps;
  final String? subtitle;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final total = steps.length;
    final done = completed.clamp(0, total).toInt();
    return WorkflowCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: SbColors.ink,
                  ),
                ),
              ),
              Text(
                '$done/$total',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 3),
            WorkflowBody(subtitle!, size: 12),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < total; i++) ...[
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    height: 7,
                    decoration: BoxDecoration(
                      color: i < done ? accent : const Color(0xFFE5EAF1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                if (i < total - 1) const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 7,
            children: [
              for (var i = 0; i < total; i++)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      i < done ? Icons.check_circle_rounded : Icons.circle_outlined,
                      size: 13,
                      color: i < done ? accent : SbColors.muted.withValues(alpha: .5),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      steps[i],
                      style: TextStyle(
                        fontFamily: 'SourceSans3',
                        fontSize: 11,
                        fontWeight: i < done ? FontWeight.w700 : FontWeight.w500,
                        color: i < done ? SbColors.ink : SbColors.muted,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Circular progress indicator for small dashboard metrics.
class WorkflowProgressRing extends StatelessWidget {
  const WorkflowProgressRing({
    super.key,
    required this.value,
    required this.label,
    this.size = 68,
    this.color = SbColors.teal,
  });

  final double value;
  final String label;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0).toDouble();
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: clamped),
              duration: MediaQuery.of(context).disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 760),
              curve: Curves.easeOutCubic,
              builder: (context, animatedValue, child) =>
                  CircularProgressIndicator(
                    value: animatedValue,
                    strokeWidth: 6,
                    strokeCap: StrokeCap.round,
                    backgroundColor: const Color(0xFFE4EAF1),
                    color: color,
                  ),
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: SbColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class WorkflowEmptyState extends StatelessWidget {
  const WorkflowEmptyState({
    super.key,
    required this.title,
    required this.description,
    this.icon = Icons.inbox_outlined,
  });
  final String title;
  final String description;
  final IconData icon;
  @override
  Widget build(BuildContext context) => WorkflowCard(
    color: const Color(0xFFFAFBFD),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: SbColors.paleBlue,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(icon, color: SbColors.indigo, size: 23),
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: SbColors.ink,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'SourceSans3',
            fontSize: 13,
            height: 1.42,
            color: SbColors.muted,
          ),
        ),
      ],
    ),
  );
}

class WorkflowErrorState extends StatelessWidget {
  const WorkflowErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => WorkflowCard(
    color: const Color(0xFFF8E6E0),
    borderColor: const Color(0xFFE4B7A9),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const WorkflowEyebrow('Gagal memuat data', color: SbColors.red),
        const SizedBox(height: 6),
        WorkflowBody(message),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba lagi'),
          ),
        ),
      ],
    ),
  );
}

Future<String?> showRejectionReasonDialog(BuildContext context) =>
    showDialog<String>(
      context: context,
      builder: (_) => const _RejectionReasonDialog(),
    );

class _RejectionReasonDialog extends StatefulWidget {
  const _RejectionReasonDialog();

  @override
  State<_RejectionReasonDialog> createState() => _RejectionReasonDialogState();
}

class _RejectionReasonDialogState extends State<_RejectionReasonDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Tolak usulan ini?'),
    content: TextField(
      controller: _controller,
      maxLines: 3,
      decoration: const InputDecoration(
        labelText: 'Alasan (opsional)',
        border: OutlineInputBorder(),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Batal'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _controller.text),
        child: const Text('Simpan penolakan'),
      ),
    ],
  );
}
