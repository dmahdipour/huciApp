import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/membership_type.dart';
import '../../../../core/widgets/glass_icon_button.dart';
import '../../../../core/utils/tap_sound.dart';

class MembershipPage extends StatelessWidget {
  final MembershipType membershipType;

  const MembershipPage({super.key, required this.membershipType});

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);
    final isProducer = membershipType == MembershipType.producer;

    final title =
        isProducer
            ? localizations.becomeProducer
            : localizations.becomeDeveloper;

    final description =
        isProducer
            ? localizations.producerDescription
            : localizations.developerDescription;

    final asText =
        isProducer ? localizations.asAProducer : localizations.asADeveloper;

    final buttonText = localizations.request;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: GlassIconButton(
          icon: Icons.arrow_back_ios,
          onTap: TapSound.withRequiredSound(
            () => Navigator.of(context).maybePop(),
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF07101E), Color(0xFF0A1628), Color(0xFF0F1D32)],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),

                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: (isProducer
                                  ? const Color.fromARGB(255, 45, 36, 11)
                                  : const Color(0xFF3B82F6))
                              .withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                    child: Image.asset(
                      isProducer
                          ? 'assets/img/producer.png'
                          : 'assets/img/developer.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors:
                                  isProducer
                                      ? [
                                        const Color(0xFFFFCA28),
                                        const Color(0xFFFF7043),
                                      ]
                                      : [
                                        const Color(0xFF3B82F6),
                                        const Color(0xFF8B5CF6),
                                      ],
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              isProducer ? Icons.movie_creation : Icons.code,
                              size: 80,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Title
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 12),

                // Description
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 16,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 32),

                // Benefits Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1e293b).withOpacity(0.6),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: (isProducer
                              ? const Color.fromARGB(255, 135, 2, 196)
                              : const Color(0xFF3B82F6))
                          .withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.star,
                            color:
                                isProducer
                                    ? const Color.fromARGB(255, 135, 2, 196)
                                    : const Color(0xFF3B82F6),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              asText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                height: 1.4,
                              ),
                              softWrap: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildBenefitItem(
                        localizations.bonusPointsBenefit,
                        Icons.trending_up,
                        isProducer
                            ? const Color(0xFFFFCA28)
                            : const Color(0xFF3B82F6),
                      ),
                      const SizedBox(height: 12),
                      _buildBenefitItem(
                        localizations.extraChancesBenefit,
                        Icons.celebration,
                        isProducer
                            ? const Color(0xFFFF7043)
                            : const Color(0xFF8B5CF6),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Request Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: TapSound.withSound(
                      () => _showRequestDialog(context, localizations),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isProducer
                              ? const Color.fromARGB(255, 135, 2, 196)
                              : const Color(0xFF3B82F6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 8,
                      shadowColor: (isProducer
                              ? const Color.fromARGB(255, 135, 2, 196)
                              : const Color(0xFF3B82F6))
                          .withOpacity(0.4),
                    ),
                    child: Text(
                      buttonText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBenefitItem(String text, IconData icon, Color iconColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor, size: 16),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 12,
              height: 1.4,
            ),
            softWrap: true,
          ),
        ),
      ],
    );
  }

  void _showRequestDialog(
    BuildContext context,
    AppLocalizations localizations,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: const Color(0xFF0f172a),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color:
                      membershipType == MembershipType.producer
                          ? const Color.fromARGB(255, 135, 2, 196)
                          : const Color(0xFF3B82F6),
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    localizations.requestSubmitted,
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ),
              ],
            ),
            // ✅ Fully localized content, no hardcoded English text
            content: Text(
              localizations.requestSubmittedMessage,
              style: TextStyle(color: Colors.white.withOpacity(0.8)),
            ),
            actions: [
              ElevatedButton(
                onPressed: TapSound.withSound(() => Navigator.pop(context)),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      membershipType == MembershipType.producer
                          ? const Color.fromARGB(255, 135, 2, 196)
                          : const Color(0xFF3B82F6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  localizations.gotIt,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );
  }
}
