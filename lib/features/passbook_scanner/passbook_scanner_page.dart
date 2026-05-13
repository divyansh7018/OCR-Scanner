import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../shared/models/scanner_state.dart';
import 'passbook_controller.dart';
import '../../shared/themes/app_theme.dart';

class PassbookScannerPage extends StatelessWidget {
  const PassbookScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PassbookController(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('PASSBOOK SCANNER'),
          actions: [
            Consumer<PassbookController>(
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
        body: Consumer<PassbookController>(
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
                        // Image Preview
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
    final controller = context.read<PassbookController>();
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
              child: const Icon(LucideIcons.landmark, size: 48, color: Colors.indigoAccent),
            ),
            const SizedBox(height: 24),
            const Text(
              'Scan Bank Document',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Supports passbooks and cheque leaves',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.getTextDim(context)),
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => controller.scanPassbook(ImageSource.camera),
                icon: const Icon(LucideIcons.camera),
                label: const Text('OPEN CAMERA'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigoAccent, foregroundColor: Colors.white),
              ),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () => controller.scanPassbook(ImageSource.gallery),
              icon: const Icon(LucideIcons.image),
              label: const Text('PICK FROM GALLERY'),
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
          const Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Text(
              'LENS SCANNING DOCUMENT',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.indigoAccent,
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

  Widget _buildResultCard(BuildContext context, PassbookController controller) {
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
                'ACCOUNT INFORMATION',
                style: TextStyle(
                  color: AppTheme.getTextDim(context),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const Icon(LucideIcons.checkCircle2, color: AppTheme.success, size: 16),
            ],
          ),
          const SizedBox(height: 24),
          _DataRow(label: 'HOLDER NAME', value: data.accountHolderName.toUpperCase()),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _DataRow(
                label: 'ACCOUNT NUMBER', 
                value: controller.isAccountNumberVisible ? data.accountNumber : data.maskedAccountNumber
              ),
              IconButton(
                icon: Icon(
                  controller.isAccountNumberVisible ? LucideIcons.eyeOff : LucideIcons.eye,
                  size: 20,
                  color: AppTheme.getTextDim(context),
                ),
                onPressed: () => controller.toggleAccountNumberVisibility(),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _DataRow(label: 'IFSC CODE', value: data.ifscCode),
        ],
      ),
    );
  }

  Widget _buildTerminalView(BuildContext context, PassbookController controller) {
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
            'BANK EXTRACTION ENGINE',
            style: TextStyle(color: AppTheme.getTextDim(context), fontSize: 10, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('[system] bank_engine_v1.0', style: TextStyle(color: Colors.indigoAccent, fontFamily: 'Courier', fontSize: 12)),
          const Text('[ocr] identifying ifsc pattern...', style: TextStyle(color: Colors.indigoAccent, fontFamily: 'Courier', fontSize: 12)),
          const Text('[result] bank_details_found', style: TextStyle(color: Colors.indigoAccent, fontFamily: 'Courier', fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, PassbookController controller) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.error.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          const Icon(LucideIcons.alertCircle, color: AppTheme.error),
          const SizedBox(height: 12),
          Text(
            controller.errorMessage ?? 'Analysis failed',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.error),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => controller.reset(),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error, foregroundColor: Colors.white),
            child: const Text('TRY AGAIN'),
          ),
        ],
      ),
    );
  }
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
            color: Colors.indigoAccent
          ),
          const SizedBox(height: 12),
          const Text('ANALYZING DOCUMENT...', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        ],
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  final String label;
  final String value;
  const _DataRow({required this.label, required this.value});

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
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Courier',
          ),
        ),
      ],
    );
  }
}
