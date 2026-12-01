import 'package:flutter/material.dart';

import 'package:mapid_apps/core/constants/app_assets.dart';
import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/shared/widgets/avatar.dart';
import 'package:mapid_apps/data/dummy_data.dart';
import 'package:mapid_apps/data/models.dart';

/// Sheet profil singkat pengguna (cover, avatar, bio, kontak, WhatsApp).
Future<void> showProfileSheet(BuildContext context, Person person) {
  final isMe = person.name == 'You' || person.username == DummyData.me.username;
  final p = isMe ? DummyData.me : person;
  return showAppSheet(context, builder: (ctx) => _ProfileSheet(p, isMe: isMe));
}

class _ProfileSheet extends StatelessWidget {
  const _ProfileSheet(this.p, {required this.isMe});
  final Person p;
  final bool isMe;

  String get _phone {
    final n = p.name.length;
    final a = (n * 7919).toString().padRight(8, '3').substring(0, 2);
    final b = (n * 4211).toString();
    final c = (p.name.codeUnitAt(0) * 13).toString();
    return '(+62)-8$a-${b.substring(0, b.length.clamp(0, 4))}-${c.substring(0, c.length.clamp(0, 3))}';
  }

  String get _email =>
      '${p.name.toLowerCase().replaceAll(RegExp('[^a-z]'), '')}@gmail.com';

  String get _bio => p.isBot
      ? 'Bot informasi otomatis untuk member Connected Future.'
      : isMe
          ? 'PasteuRun · suka lari pagi dan mapping spot kuliner.'
          : 'Member aktif community di MAPID. Suka jalan-jalan dan berbagi activity di sekitar Bandung.';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        children: [
          SizedBox(
            height: 124 + 56,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Image.asset(AppAssets.image('pcover'),
                    height: 124, width: double.infinity, fit: BoxFit.cover),
                Positioned(
                  top: 124 - 52,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                        color: Colors.white, shape: BoxShape.circle),
                    child: Avatar(p, size: 100),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(p.name, style: AppText.figtree(24, weight: FontWeight.w700)),
              if (p.isBot) ...[
                const SizedBox(width: 8),
                const BotBadge(large: true),
              ],
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(30, 10, 30, 18),
            child: Text(_bio,
                textAlign: TextAlign.center,
                style: AppText.figtree(14, height: 1.4)),
          ),
          if (!p.isBot) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Row(
                children: [
                  Expanded(
                      child: _ContactCard(
                          icon: AppIcons.phone, label: 'Phone', value: _phone)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _ContactCard(
                          icon: AppIcons.mail, label: 'Email', value: _email)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: Material(
                  color: AppColors.whatsapp,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.pop(context);
                      Toast.show(context, 'Membuka WhatsApp ${p.firstName}…');
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const AppIcon(AppIcons.whatsapp,
                            color: Colors.white, size: 22),
                        const SizedBox(width: 8),
                        Text('WhatsApp',
                            style: AppText.figtree(16,
                                weight: FontWeight.w700, color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard(
      {required this.icon, required this.label, required this.value});
  final AppIcons icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderSoft),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
                color: AppColors.divider, shape: BoxShape.circle),
            child: Center(child: AppIcon(icon, size: 20)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: AppText.figtree(13, weight: FontWeight.w600)),
                Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.figtree(12, color: AppColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
