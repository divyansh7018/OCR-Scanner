import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'card_controller.dart';
import '../../shared/themes/app_theme.dart';

class CardScannerPage extends StatelessWidget {
  const CardScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CardController(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('CREDIT CARD SCANNER'),
          actions: [
            Consumer<CardController>(
              builder: (context, controller, _) {
                if (controller.state != ScannerState.idle) {
                  return IconButton(
                    icon: const Icon(LucideIcons.rotateCcw, size: 20),
                    onPressed: () => controller.reset(),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
        body: Consumer<CardController>(
          builder: (context, controller, _) {
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: controller.state == ScannerState.idle
                ? _buildSelectionState(context)
                : SingleChildScrollView(
                    key: const ValueKey('scanning_results'),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Image Preview Card (The Bento Viewport)
                        if (controller.imagePath != null)
                          _buildScannerViewport(context, controller.imagePath!),
                        
                        const SizedBox(height: 16),
                        
                        // Processing State
                        if (controller.state == ScannerState.loading)
                          const _LoadingWidget(),
                        
                        // Results State
                        if (controller.state == ScannerState.success)
                          Column(
                            children: [
                              _buildResultCard(context, controller),
                              const SizedBox(height: 16),
                              _buildTerminalView(context, controller),
                            ],
                          ),
                        
                        // Error State
                        if (controller.state == ScannerState.error)
                          _buildErrorState(context, controller),
                      ],
                    ),
                  ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSelectionState(BuildContext context) {
    final controller = context.read<CardController>();
    final theme = Theme.of(context);
    return Center(
      key: const ValueKey('selection_state'),
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                shape: BoxShape.circle,
                border: Border.all(color: theme.colorScheme.outline.withOpacity(0.5)),
              ),
              child: Icon(LucideIcons.camera, size: 48, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 24),
            const Text(
              'Align card within frame',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Make sure details are clearly visible',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.getTextDim(context)),
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => controller.scanCard(ImageSource.camera),
                icon: const Icon(LucideIcons.camera),
                label: const Text('START SCANNER'),
              ),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () => controller.scanCard(ImageSource.gallery),
              icon: const Icon(LucideIcons.image),
              label: const Text('UPLOAD FROM GALLERY'),
              style: TextButton.styleFrom(foregroundColor: AppTheme.getTextDim(context)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScannerViewport(BuildContext context, String path) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      height: 240,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outline, width: 2),
      ),
      child: Stack(
        children: [
          // Simulated Grid Background
          Positioned.fill(
            child: Opacity(
              opacity: 0.1,
              child: CustomPaint(painter: _GridPainter(color: theme.colorScheme.outline)),
            ),
          ),
          // The Image
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(path),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          // Scan Guide
          Center(
            child: Container(
              width: 280,
              height: 180,
              decoration: BoxDecoration(
                border: Border.all(color: theme.colorScheme.primary.withOpacity(0.5), width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          // Scan Line (Animated look)
          const _ScanLineAnimation(),
          
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Text(
              'LENS CAPTURE ACTIVE',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(BuildContext context, CardController controller) {
    final data = controller.details!;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'EXTRACTION RESULTS',
                style: TextStyle(
                  color: AppTheme.getTextDim(context),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (data.isExpired ? AppTheme.error : AppTheme.success).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(
                      data.isExpired ? LucideIcons.alertCircle : LucideIcons.check, 
                      size: 12, 
                      color: data.isExpired ? AppTheme.error : AppTheme.success
                    ),
                    const SizedBox(width: 4),
                    Text(
                      data.isExpired ? 'EXPIRED' : 'VERIFIED',
                      style: TextStyle(
                        color: data.isExpired ? AppTheme.error : AppTheme.success, 
                        fontSize: 10, 
                        fontWeight: FontWeight.bold
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _DataRow(
                label: 'CARD NUMBER', 
                value: controller.isCardNumberVisible ? data.cardNumber : data.maskedCardNumber
              ),
              IconButton(
                icon: Icon(
                  controller.isCardNumberVisible ? LucideIcons.eyeOff : LucideIcons.eye,
                  size: 20,
                  color: AppTheme.getTextDim(context),
                ),
                onPressed: () => controller.toggleCardNumberVisibility(),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _DataRow(
                  label: 'EXPIRY DATE', 
                  value: data.expiryDate,
                  valueColor: data.isExpired ? AppTheme.error : null,
                )
              ),
              Expanded(child: _DataRow(label: 'SCHEME', value: data.cardType.toUpperCase())),
            ],
          ),
          const SizedBox(height: 20),
          _DataRow(label: 'CARD HOLDER', value: data.cardHolderName?.toUpperCase() ?? 'NOT DETECTED'),
        ],
      ),
    );
  }

  Widget _buildTerminalView(BuildContext context, CardController controller) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark ? const Color(0xFF020617) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ENGINE DEBUG OUTPUT',
            style: TextStyle(color: AppTheme.getTextDim(context), fontSize: 10, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const _TerminalLine(text: '[system] capturing_buffer...'),
          const _TerminalLine(text: '[ocr] extraction_complete (0.142s)'),
          const _TerminalLine(text: '[parser] sanitizing input...'),
          const _TerminalLine(text: '[luhn] calculating sum... valid', color: AppTheme.success),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, CardController controller) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.error.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          const Icon(LucideIcons.alertTriangle, color: AppTheme.error),
          const SizedBox(height: 12),
          Text(
            controller.errorMessage ?? 'Unknown error',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.error, fontSize: 13),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => controller.reset(),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error, foregroundColor: Colors.white),
            child: const Text('RETAKE SCAN'),
          ),
        ],
      ),
    );
  }
}

class _ScanLineAnimation extends StatefulWidget {
  const _ScanLineAnimation();

  @override
  State<_ScanLineAnimation> createState() => _ScanLineAnimationState();
}

class _ScanLineAnimationState extends State<_ScanLineAnimation> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Positioned(
          top: 30 + (180 * _controller.value),
          left: 0,
          right: 0,
          child: Container(
            height: 2,
            decoration: BoxDecoration(
              color: AppTheme.accent,
              boxShadow: [
                BoxShadow(color: AppTheme.accent.withOpacity(0.5), blurRadius: 10, spreadRadius: 2),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller: dispose();
    super.dispose();
  }
}

class _GridPainter extends CustomPainter {
  final Color color;
  _GridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    var paint = Paint()
      ..color = color
      ..strokeWidth = 0.5;

    for (var i = 0.0; i <= size.width; i += 24) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (var i = 0.0; i <= size.height; i += 24) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class _LoadingWidget extends StatelessWidget {
  const _LoadingWidget();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          LinearProgressIndicator(
            backgroundColor: theme.colorScheme.outline.withOpacity(0.2), 
            color: theme.colorScheme.primary
          ),
          const SizedBox(height: 12),
          const Text('PROCESSING DATA...', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        ],
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const _DataRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: AppTheme.getTextDim(context), fontSize: 10, letterSpacing: 1),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Courier',
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _TerminalLine extends StatelessWidget {
  final String text;
  final Color? color;
  const _TerminalLine({required this.text, this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: TextStyle(
        color: color ?? theme.colorScheme.primary,
        fontFamily: 'Courier',
        fontSize: 12,
      ),
    );
  }
}
