import 'package:flutter/material.dart';

/// Dark blue + gold palette. Later you can move these into your shared AppColors.
class _FinanceColors {
  static const header = Color(0xFF0A1A3F); // dark navy top bar
  static const background = Color(0xFFEEF1F7); // light page background
  static const gold = Color(0xFFE2B52B);
  static const cardStart = Color(0xFF14307A); // gradient: dark blue
  static const cardMid = Color(0xFF1B3A8F);
  static const cardEnd = Color(0xFF0A1A3F);
  static const textOnCard = Colors.white;
  static const textSoft = Color(0xFFD0D8F0);
  static const chipBg = Color(0xFFBFD6CC);
  static const chipText = Color(0xFF1F4D3A);
  static const tileBg = Colors.white;
  static const tileBorder = Color(0xFFD5DCEC);
}

class FinanceScreen extends StatelessWidget {
  const FinanceScreen({super.key});

  static const routePath = '/finance';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _FinanceColors.background,
      appBar: AppBar(
        backgroundColor: _FinanceColors.header,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('Finance'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.account_box_outlined),
            onPressed: () {},
          ),
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ModuleCard(
            icon: Icons.payments_outlined,
            title: 'Finance & Tuition Revenue',
            description:
                'Student charges, fees categories, and MTN MoMo / Orange Money reconciliation.',
            status: 'ACTIVE',
            onTap: () {
              // TODO: Navigate to the finance details page
            },
          ),
          const SizedBox(height: 24),
          const Text(
            'Fee Categories',
            style: TextStyle(
              color: _FinanceColors.header,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          _FeeCategoryTile(
            icon: Icons.how_to_reg_outlined,
            title: 'Registration Fee',
            onTap: () {},
          ),
          const SizedBox(height: 10),
          _FeeCategoryTile(
            icon: Icons.school_outlined,
            title: 'School Fee',
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.status,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final String status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _FinanceColors.cardStart,
                _FinanceColors.cardMid,
                _FinanceColors.cardEnd,
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 36, color: _FinanceColors.gold),
                  _StatusChip(label: status),
                ],
              ),
              const SizedBox(height: 28),
              Text(
                title,
                style: const TextStyle(
                  color: _FinanceColors.textOnCard,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: const TextStyle(
                  color: _FinanceColors.textSoft,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeeCategoryTile extends StatelessWidget {
  const _FeeCategoryTile({
    required this.icon,
    required this.title,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _FinanceColors.tileBg,
      borderRadius: BorderRadius.circular(14),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _FinanceColors.tileBorder),
          ),
          child: Row(
            children: [
              Icon(icon, color: _FinanceColors.gold, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: _FinanceColors.header,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: _FinanceColors.header),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _FinanceColors.chipBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: _FinanceColors.chipText,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}