import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import '../models/soil_parameter.dart';
import '../models/soil_recommendation.dart';

const homeGreen = Color(0xFF1F7A4D);
const homeDeepGreen = Color(0xFF123E2A);
const homeSoftGreen = Color(0xFFE7F4ED);
const homeEarth = Color(0xFFF5EFE3);
const homeInk = Color(0xFF18251D);
const homeMuted = Color(0xFF66736C);
const homeLine = Color(0xFFE1E8E2);
const homeWarning = Color(0xFFE2A400);
const homeInfo = Color(0xFF2F80ED);

class HomePageScaffold extends StatelessWidget {
  const HomePageScaffold({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      children: children,
    );
  }
}

class HomeTopHeader extends StatelessWidget {
  const HomeTopHeader({
    required this.title,
    required this.subtitle,
    required this.actionIcon,
    this.onAction,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: homeGreen,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.eco_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Farm Thrive',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: homeDeepGreen,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: homeInk,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: homeMuted,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        HomeIconButton(icon: actionIcon, onTap: onAction),
      ],
    );
  }
}

class HomeIconButton extends StatelessWidget {
  const HomeIconButton({required this.icon, this.onTap, super.key});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 46,
      height: 46,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: homeLine),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F000000),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Icon(icon, color: homeDeepGreen, size: 22),
        ),
      ),
    );
  }
}

class HomeAppCard extends StatelessWidget {
  const HomeAppCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
    this.borderColor = homeLine,
    super.key,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class HomeRoundIcon extends StatelessWidget {
  const HomeRoundIcon({
    required this.icon,
    required this.color,
    required this.background,
    this.size = 44,
    this.iconSize = 22,
    super.key,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size / 3),
      ),
      child: Icon(icon, color: color, size: iconSize),
    );
  }
}

class HomeStatusPill extends StatelessWidget {
  const HomeStatusPill({
    required this.label,
    required this.color,
    this.icon,
    super.key,
  });

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({required this.title, this.action, super.key});

  final String title;
  final String? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: homeInk,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (action != null)
          Text(
            action!,
            style: const TextStyle(
              color: homeGreen,
              fontWeight: FontWeight.w800,
            ),
          ),
      ],
    );
  }
}

class HomePrimaryButton extends StatelessWidget {
  const HomePrimaryButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.loading = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton.icon(
        onPressed: loading ? null : onTap,
        icon: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : Icon(icon, size: 22),
        label: Text(loading ? 'Menyiapkan hasil...' : label),
        style: FilledButton.styleFrom(
          backgroundColor: homeGreen,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.w900),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

class HomeSecondaryButton extends StatelessWidget {
  const HomeSecondaryButton({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, maxLines: 1),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: homeGreen,
          side: const BorderSide(color: Color(0xFFD5EADB)),
          backgroundColor: Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.w900),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

class HomeDeviceStatusCard extends StatelessWidget {
  const HomeDeviceStatusCard({required this.controller, super.key});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final connection = controller.deviceConnection.value;
      final connected = connection == DeviceConnection.connected;
      final connecting = connection == DeviceConnection.connecting;
      final color = connected
          ? homeGreen
          : connecting
          ? homeInfo
          : homeWarning;
      final label = connected
          ? 'Perangkat Terhubung'
          : connecting
          ? 'Menghubungkan perangkat'
          : 'Perangkat belum terhubung';
      return HomeAppCard(
        color: connected ? homeSoftGreen : Colors.white,
        borderColor: connected ? const Color(0xFFD5EADB) : homeLine,
        child: InkWell(
          onTap: connecting ? null : controller.connectDevice,
          borderRadius: BorderRadius.circular(16),
          child: Row(
            children: [
              HomeRoundIcon(
                icon: Icons.sensors_rounded,
                color: color,
                background: Colors.white,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'SOIL-001',
                      style: TextStyle(
                        color: homeInk,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      connected
                          ? 'Siap melakukan pengukuran'
                          : connecting
                          ? 'Menunggu koneksi perangkat'
                          : 'Ketuk untuk menghubungkan',
                      style: TextStyle(color: homeMuted),
                    ),
                  ],
                ),
              ),
              if (connecting)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: homeInfo,
                  ),
                )
              else
                Icon(Icons.chevron_right_rounded, color: color),
            ],
          ),
        ),
      );
    });
  }
}

class HomeSoilScoreCard extends StatelessWidget {
  const HomeSoilScoreCard({
    required this.title,
    required this.score,
    required this.status,
    required this.description,
    this.confidence,
    super.key,
  });

  final String title;
  final int score;
  final String status;
  final String description;
  final String? confidence;

  @override
  Widget build(BuildContext context) {
    return HomeAppCard(
      color: homeDeepGreen,
      borderColor: homeDeepGreen,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFFBFE1CB),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              SizedBox(
                width: 116,
                height: 116,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 116,
                      height: 116,
                      child: CircularProgressIndicator(
                        value: score / 100,
                        strokeWidth: 11,
                        backgroundColor: Colors.white.withValues(alpha: .12),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF8DDD9C),
                        ),
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$score',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const Text(
                          '/ 100',
                          style: TextStyle(color: Color(0xFFBFE1CB)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HomeStatusPill(label: status, color: homeWarning),
                    const SizedBox(height: 12),
                    Text(
                      description,
                      style: const TextStyle(color: Colors.white, height: 1.38),
                    ),
                    if (confidence != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        confidence!,
                        style: const TextStyle(
                          color: Color(0xFFBFE1CB),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class HomeParameterGrid extends StatelessWidget {
  const HomeParameterGrid({required this.parameters, super.key});

  final List<SoilParameter> parameters;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      itemCount: parameters.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 164,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (_, index) =>
          HomeParameterCard(parameter: parameters[index]),
    );
  }
}

class HomeParameterCard extends StatelessWidget {
  const HomeParameterCard({required this.parameter, super.key});

  final SoilParameter parameter;

  @override
  Widget build(BuildContext context) {
    return HomeAppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              HomeRoundIcon(
                icon: parameter.icon,
                color: parameter.color,
                background: parameter.color.withValues(alpha: .12),
                size: 34,
                iconSize: 18,
              ),
              const Spacer(),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: parameter.color,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            parameter.name,
            style: const TextStyle(
              color: homeMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          RichText(
            text: TextSpan(
              text: parameter.value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: homeInk,
                fontWeight: FontWeight.w900,
              ),
              children: [
                if (parameter.unit.isNotEmpty)
                  TextSpan(
                    text: ' ${parameter.unit}',
                    style: const TextStyle(
                      color: homeMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 3),
          Text(
            parameter.status,
            style: TextStyle(
              color: parameter.color,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class HomeRecommendationCard extends StatelessWidget {
  const HomeRecommendationCard({
    required this.recommendation,
    this.label,
    this.onTap,
    super.key,
  });

  final SoilRecommendation recommendation;
  final String? label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return HomeAppCard(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (label != null) ...[
              Text(
                label!,
                style: const TextStyle(
                  color: homeGreen,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HomeRoundIcon(
                  icon: recommendation.icon,
                  color: recommendation.color,
                  background: recommendation.color.withValues(alpha: .12),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HomeStatusPill(
                        label: recommendation.priority,
                        color: recommendation.color,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        recommendation.title,
                        style: const TextStyle(
                          color: homeInk,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        recommendation.reason,
                        style: const TextStyle(color: homeMuted, height: 1.35),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        recommendation.action,
                        style: const TextStyle(
                          color: homeInk,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScoreBadge extends StatelessWidget {
  const HomeScoreBadge({required this.score, super.key});

  final int score;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 58,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: homeSoftGreen,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD5EADB)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$score',
            style: const TextStyle(
              color: homeGreen,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          const Text('/100', style: TextStyle(color: homeMuted, fontSize: 10)),
        ],
      ),
    );
  }
}

class HomeBottomNavigation extends StatelessWidget {
  const HomeBottomNavigation({
    required this.selectedIndex,
    required this.onTap,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onTap,
      height: 72,
      backgroundColor: Colors.white,
      indicatorColor: homeSoftGreen,
      surfaceTintColor: Colors.white,
      labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Beranda',
        ),
        NavigationDestination(
          icon: Icon(Icons.sensors_outlined),
          selectedIcon: Icon(Icons.sensors_rounded),
          label: 'Pengukuran',
        ),
        NavigationDestination(
          icon: Icon(Icons.insights_outlined),
          selectedIcon: Icon(Icons.insights_rounded),
          label: 'Analisis',
        ),
        NavigationDestination(
          icon: Icon(Icons.history_outlined),
          selectedIcon: Icon(Icons.history_rounded),
          label: 'Riwayat',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Profil',
        ),
      ],
    );
  }
}
