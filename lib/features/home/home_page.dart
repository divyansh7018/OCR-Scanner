import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../card_scanner/card_scanner_page.dart';
import '../passbook_scanner/passbook_scanner_page.dart';
import '../../shared/themes/app_theme.dart';
import '../../shared/themes/theme_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Provider.of<ThemeController>(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(LucideIcons.scan, size: 20, color: theme.colorScheme.surface),
            ),
            const SizedBox(width: 12),
            const Text('LensScan OCR'),
            const SizedBox(width: 8),
            Text(
              'v1.0.0',
              style: TextStyle(
                color: AppTheme.getTextDim(context),
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              themeController.isDarkMode ? LucideIcons.sun : LucideIcons.moon,
              size: 20,
            ),
            onPressed: () => themeController.toggleTheme(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeroSection(context),
              const SizedBox(height: 16),
              _buildBentoGrid(context),
              const SizedBox(height: 16),
              _buildHistorySection(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context) {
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
          Text(
            'Lens Extraction Engine',
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Intelligent OCR\nProcessing',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              height: 1.1,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Secure, on-device parsing for all your financial documents.',
            style: TextStyle(color: AppTheme.getTextDim(context), fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildBentoGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 0.85,
      children: [
        _buildBentoCard(
          context,
          title: 'CREDIT CARD',
          icon: LucideIcons.creditCard,
          color: AppTheme.accent,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CardScannerPage()),
          ),
        ),
        _buildBentoCard(
          context,
          title: 'PASSBOOK',
          icon: LucideIcons.landmark,
          color: Colors.indigoAccent,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PassbookScannerPage()),
          ),
        ),
      ],
    );
  }

  Widget _buildBentoCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.colorScheme.outline.withOpacity(0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'Ready to Scan',
                      style: TextStyle(fontSize: 11, color: AppTheme.getTextDim(context)),
                    ),
                    const SizedBox(width: 4),
                    Icon(LucideIcons.arrowRight, size: 10, color: AppTheme.getTextDim(context)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistorySection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Text(
            'RECENT ACTIVITY',
            style: TextStyle(
              color: AppTheme.getTextDim(context),
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildHistoryItem(context, 'Visa ending in 4921', '2 mins ago', Icons.credit_card),
              const SizedBox(width: 12),
              _buildHistoryItem(context, 'SBI Passbook', '1 hour ago', Icons.account_balance),
              const SizedBox(width: 12),
              _buildHistoryItem(context, 'Mastercard 9982', 'Yesterday', Icons.credit_card),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryItem(BuildContext context, String title, String time, IconData icon) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: theme.colorScheme.outline.withOpacity(0.1),
            child: Icon(icon, size: 16, color: AppTheme.getTextDim(context)),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              Text(
                time,
                style: TextStyle(fontSize: 10, color: AppTheme.getTextDim(context)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
