// ignore: deprecated_member_use -- Flutter 3.50 deprecates the umbrella import during staged Material UI migration.
import 'package:flutter/material.dart';

import 'design_tokens.dart';
import 'orbit_navigation.dart';

abstract final class SbColors {
  static const paper = Color(0xFFF6F8FC);
  static const ink = Color(0xFF172A4D);
  static const muted = Color(0xFF65758F);
  static const teal = Color(0xFF2D5DD7);
  static const indigo = Color(0xFF214BA8);
  static const mint = Color(0xFFDDE9FF);
  static const paleMint = Color(0xFFEEF4FF);
  static const paleBlue = Color(0xFFEDF3FF);
  static const cloud = Color(0xFFFFFFFF);
  static const line = Color(0xFFE1E8F2);
  static const amber = Color(0xFF946019);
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
    body: Column(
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
            padding: SbSpacing.pagePadding(
              context,
              top: 14,
              bottom: SbSpacing.xxxxl,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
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
  );
}

class WorkflowBottomAction extends StatelessWidget {
  const WorkflowBottomAction({
    super.key,
    required this.label,
    required this.onPressed,
  });
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => Padding(
    padding: SbSpacing.pagePadding(
      context,
      top: SbSpacing.sm,
      bottom: SbSpacing.sm,
    ),
    child: WorkflowPrimaryButton(label: label, onPressed: onPressed),
  );
}

class WorkflowPrimaryButton extends StatelessWidget {
  const WorkflowPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.background = SbColors.teal,
  });
  final String label;
  final VoidCallback? onPressed;
  final Color background;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 54),
        backgroundColor: background,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        elevation: 1,
        shadowColor: background.withValues(alpha: .18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'SourceSans3',
          fontSize: 16,
          fontWeight: FontWeight.w600,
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

class WorkflowBody extends StatelessWidget {
  const WorkflowBody(
    this.text, {
    super.key,
    this.size = 14,
    this.color = SbColors.muted,
  });
  final String text;
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Text(
    text,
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
      border: Border.all(color: borderColor.withValues(alpha: .72)),
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [
        BoxShadow(
          color: Color(0x09172A4D),
          blurRadius: 22,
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

/// Calm, non-blocking loading state used across data-driven screens.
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
    final skeleton = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 13,
          width: 124,
          decoration: BoxDecoration(
            color: const Color(0xFFE8EEF8),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 18,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFE8EEF8),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 8),
        FractionallySizedBox(
          widthFactor: .68,
          alignment: Alignment.centerLeft,
          child: Container(
            height: 12,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F3F9),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );

    return Semantics(
      liveRegion: true,
      label: message,
      child: compact
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: SbColors.teal,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: WorkflowBody(message, size: 14)),
                ],
              ),
            )
          : WorkflowCard(
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: SbColors.teal,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: WorkflowBody(
                          message,
                          color: SbColors.ink,
                          size: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  skeleton,
                  const SizedBox(height: 14),
                  skeleton,
                ],
              ),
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
    color: const Color(0xFFF1F5FB),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: SbColors.teal, size: 24),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'SourceSans3',
            fontSize: 17,
            color: SbColors.ink,
          ),
        ),
        const SizedBox(height: 5),
        WorkflowBody(description, size: 15),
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
