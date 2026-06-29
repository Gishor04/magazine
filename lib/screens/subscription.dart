import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({Key? key}) : super(key: key);

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  int _selected = 0; // 0 = Free, 1 = Pro

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWide = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      appBar: AppBar(title: const Text('Subscription')),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isWide ? 600 : double.infinity),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Current plan banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 52, height: 52,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.workspace_premium_rounded,
                              color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Current Plan: FREE',
                                style: GoogleFonts.poppins(
                                  fontSize: 16, fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'Upgrade to unlock premium features',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.white.withOpacity(0.75),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Choose Your Plan',
                      style: GoogleFonts.poppins(
                        fontSize: 18, fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Free plan
                  _PlanCard(
                    isDark: isDark,
                    title: 'Free',
                    price: '\$0',
                    period: '/month',
                    badge: 'Current',
                    badgeColor: AppColors.success,
                    selected: _selected == 0,
                    features: const [
                      '3 articles per category',
                      'Basic access to all categories',
                      'Bookmark up to 5 articles',
                    ],
                    unavailable: const [
                      'Unlimited articles',
                      'Offline reading',
                      'Ad-free experience',
                    ],
                    onTap: () => setState(() => _selected = 0),
                    buttonLabel: _selected == 0 ? 'Current Plan' : 'Downgrade',
                    buttonActive: _selected != 0,
                    color: AppColors.success,
                  ),
                  const SizedBox(height: 16),

                  // Pro plan
                  _PlanCard(
                    isDark: isDark,
                    title: 'Pro',
                    price: '\$9.99',
                    period: '/month',
                    badge: '⭐ Popular',
                    badgeColor: AppColors.warning,
                    selected: _selected == 1,
                    features: const [
                      'Unlimited articles',
                      'Offline reading',
                      'Ad-free experience',
                      'Priority customer support',
                      'Early access to new features',
                    ],
                    unavailable: const [],
                    onTap: () => setState(() => _selected = 1),
                    buttonLabel: _selected == 1 ? 'Current Plan' : 'Upgrade to Pro',
                    buttonActive: _selected != 1,
                    color: AppColors.primary,
                    highlight: true,
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Cancel anytime • Secure payment • 14-day money back',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.45),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final bool isDark, selected, highlight, buttonActive;
  final String title, price, period, badge, buttonLabel;
  final Color badgeColor, color;
  final List<String> features, unavailable;
  final VoidCallback onTap;

  const _PlanCard({
    required this.isDark,
    required this.title,
    required this.price,
    required this.period,
    required this.badge,
    required this.badgeColor,
    required this.selected,
    required this.features,
    required this.unavailable,
    required this.onTap,
    required this.buttonLabel,
    required this.buttonActive,
    required this.color,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : (isDark ? AppColors.borderDark : AppColors.borderLight),
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 18, fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: badgeColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      badge,
                      style: GoogleFonts.poppins(
                        fontSize: 11, fontWeight: FontWeight.w600,
                        color: badgeColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    price,
                    style: GoogleFonts.poppins(
                      fontSize: 32, fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      period,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...features.map((f) => _FeatureRow(text: f, available: true)),
              ...unavailable.map((f) => _FeatureRow(text: f, available: false)),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: buttonActive
                      ? () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Redirecting to payment...',
                                style: GoogleFonts.poppins(fontSize: 13),
                              ),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    minimumSize: const Size(double.infinity, 46),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(buttonLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final String text;
  final bool available;
  const _FeatureRow({required this.text, required this.available});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            available ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 18,
            color: available ? AppColors.success : Colors.grey.withOpacity(0.4),
          ),
          const SizedBox(width: 10),
          Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: available
                  ? Theme.of(context).colorScheme.onSurface.withOpacity(0.8)
                  : Colors.grey.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }
}
