import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/community_data.dart';
import 'package:mapid_apps/features/community/community_actions.dart';
import 'package:mapid_apps/features/community/community_provider.dart';
import 'package:mapid_apps/features/community/community_routes.dart';
import 'package:mapid_apps/features/community/widgets/community_avatar.dart';
import 'package:mapid_apps/features/community/widgets/member_tile.dart';

enum _DetailTab { members, other }

/// Detail community: info, daftar member singkat, pengaturan, dan tombol
/// keluar dari community.
class CommunityDetailPage extends StatefulWidget {
  const CommunityDetailPage({super.key, required this.id});
  final String id;

  @override
  State<CommunityDetailPage> createState() => _CommunityDetailPageState();
}

class _CommunityDetailPageState extends State<CommunityDetailPage> {
  /// Jumlah member yang tampil sebelum tombol "See all".
  static const _previewCount = 5;

  _DetailTab _tab = _DetailTab.members;
  bool _notificationsOn = true;

  Future<void> _leave(CommunityInfo c) async {
    if (c.createdByMe) {
      await showConfirmDialog(
        context,
        title: 'Kamu creator community ini',
        message:
            'Creator tidak bisa keluar sebelum memindahkan kepemilikan ke admin lain.',
        confirmLabel: 'Mengerti',
      );
      return;
    }
    final confirmed = await showConfirmDialog(
      context,
      title: 'Keluar dari ${c.name}?',
      message:
          'Kamu tidak akan menerima activity dan chat dari community ini lagi.',
      cancelLabel: 'Batal',
      confirmLabel: 'Keluar',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    context.read<CommunityProvider>().leave(c);
    Toast.show(context, 'Kamu keluar dari ${c.name}');
  }

  void _toggleNotifications(bool on) {
    setState(() => _notificationsOn = on);
    Toast.show(context,
        on ? 'Notifikasi community aktif' : 'Notifikasi community dimatikan');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CommunityProvider>().byId(widget.id);
    final top = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: Colors.white,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _CoverBar(community: c, top: top),
          Transform.translate(
            offset: const Offset(0, -38),
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(30, 58, 30, 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(c.name,
                            style:
                                AppText.figtree(24, weight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        Text(c.description,
                            style: AppText.figtree(14, height: 1.3)),
                        const SizedBox(height: 28),
                        SegmentedControl<_DetailTab>(
                          segments: const [
                            Segment(_DetailTab.members, 'Members'),
                            Segment(_DetailTab.other, 'Other'),
                          ],
                          selected: _tab,
                          onChanged: (t) => setState(() => _tab = t),
                        ),
                        const SizedBox(height: 10),
                        if (_tab == _DetailTab.members)
                          _MembersSection(
                              community: c, previewCount: _previewCount)
                        else
                          _OtherSection(
                            notificationsOn: _notificationsOn,
                            onNotificationsChanged: _toggleNotifications,
                            onActivities: () => Navigator.pop(context),
                            onMedia: () => openCommunityMedia(context, c),
                          ),
                        const SizedBox(height: 30),
                        _LeaveButton(onTap: () => _leave(c)),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 30,
                    top: -54,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                      ),
                      child: CommunityCircleAvatar(c, size: 92),
                    ),
                  ),
                  Positioned(
                    right: 27,
                    top: 20,
                    child: CircleIconButton(
                      icon: AppIcons.upload,
                      size: 35,
                      iconSize: 16,
                      borderColor: AppColors.border,
                      semanticLabel: 'Share community',
                      onTap: () => shareCommunity(context, c),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cover dengan tombol kembali, judul "Detail Community", dan tombol Edit.
class _CoverBar extends StatelessWidget {
  const _CoverBar({required this.community, required this.top});
  final CommunityInfo community;
  final double top;

  @override
  Widget build(BuildContext context) {
    final shadow = [
      Shadow(color: Colors.black.withValues(alpha: .4), blurRadius: 6),
    ];
    return SizedBox(
      height: 230 + top,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CommunityCover(community, height: 230 + top),
          Positioned(
            left: 25,
            right: 25,
            top: top + 12,
            child: Row(
              children: [
                CircleIconButton(
                  icon: AppIcons.back,
                  borderColor: Colors.transparent,
                  semanticLabel: 'Kembali',
                  onTap: () => Navigator.pop(context),
                ),
                Expanded(
                  child: Text('Detail Community',
                      textAlign: TextAlign.center,
                      style: AppText.figtree(16,
                              weight: FontWeight.w600, color: Colors.white)
                          .copyWith(shadows: shadow)),
                ),
                GestureDetector(
                  onTap: () => openEditCommunity(context, community),
                  child: Text('Edit',
                      style: AppText.figtree(14,
                              weight: FontWeight.w500, color: Colors.white)
                          .copyWith(shadows: shadow)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MembersSection extends StatelessWidget {
  const _MembersSection({required this.community, required this.previewCount});
  final CommunityInfo community;
  final int previewCount;

  @override
  Widget build(BuildContext context) {
    final members = community.members;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.borderSoft)),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => showComingSoon(context, 'Tambah member'),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                          color: AppColors.divider, shape: BoxShape.circle),
                      child:
                          const Center(child: AppIcon(AppIcons.plus, size: 14)),
                    ),
                    const SizedBox(width: 10),
                    Text('Add Member',
                        style: AppText.figtree(14, color: AppColors.muted)),
                  ],
                ),
              ),
              const Spacer(),
              _InviteButton(onTap: () => shareCommunity(context, community)),
            ],
          ),
        ),
        if (members.length < 2)
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F6F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
                'Baru kamu di community ini. Undang teman untuk bergabung!',
                style: AppText.figtree(13, color: AppColors.grey7a)),
          ),
        for (final m in members.take(previewCount))
          MemberTile(community: community, member: m, compact: true),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => openMemberList(context, community),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Row(
              children: [
                Expanded(
                  child: Text('See all',
                      style: AppText.figtree(15, weight: FontWeight.w500)),
                ),
                const AppIcon(AppIcons.chevronRight, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InviteButton extends StatelessWidget {
  const _InviteButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          children: [
            const AppIcon(AppIcons.link, size: 14),
            const SizedBox(width: 6),
            Text('Invite', style: AppText.figtree(12)),
          ],
        ),
      ),
    );
  }
}

class _OtherSection extends StatelessWidget {
  const _OtherSection({
    required this.notificationsOn,
    required this.onNotificationsChanged,
    required this.onActivities,
    required this.onMedia,
  });

  final bool notificationsOn;
  final ValueChanged<bool> onNotificationsChanged;
  final VoidCallback onActivities;
  final VoidCallback onMedia;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SettingRow(label: 'Community Activities', onTap: onActivities),
        _SettingRow(
          label: 'Notification',
          trailing: AppSwitch(
            value: notificationsOn,
            onChanged: onNotificationsChanged,
            semanticLabel: 'Notifikasi',
          ),
        ),
        _SettingRow(label: 'Media, Links or File', onTap: onMedia),
      ],
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.label, this.onTap, this.trailing});
  final String label;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 68,
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.borderSoft)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: AppText.figtree(15, weight: FontWeight.w500)),
            ),
            trailing ?? const AppIcon(AppIcons.chevronRight, size: 18),
          ],
        ),
      ),
    );
  }
}

class _LeaveButton extends StatelessWidget {
  const _LeaveButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.red,
          side: const BorderSide(color: AppColors.red),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: Text('Leave Community',
            style: AppText.figtree(14,
                weight: FontWeight.w600, color: AppColors.red)),
      ),
    );
  }
}
