import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/community_data.dart';
import 'package:mapid_apps/features/community/community_provider.dart';
import 'package:mapid_apps/shared/sheets/profile_sheet.dart';
import 'package:mapid_apps/shared/widgets/avatar.dart';

/// Satu baris member: avatar, nama, username, label peran, dan menu ⋮.
///
/// [compact] dipakai di halaman Detail (avatar 40); versi biasa di
/// List Member (avatar 50). [query] menebalkan bagian nama yang dicari.
class MemberTile extends StatelessWidget {
  const MemberTile({
    super.key,
    required this.community,
    required this.member,
    this.compact = false,
    this.query = '',
  });

  final CommunityInfo community;
  final CommunityMember member;
  final bool compact;
  final String query;

  /// Creator dan diri sendiri tidak bisa diatur dari menu.
  bool get _canManage => !member.isCreator && !member.isMe;

  @override
  Widget build(BuildContext context) {
    final person = member.person;
    return Container(
      height: compact ? 80 : 75,
      decoration: compact
          ? const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.borderSoft)))
          : null,
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showProfileSheet(context, person),
              child: Row(
                children: [
                  Avatar(person, size: compact ? 40 : 50),
                  SizedBox(width: compact ? 14 : 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HighlightedText(
                          member.isMe && !compact
                              ? '${person.name} (Kamu)'
                              : person.name,
                          query: query,
                          maxLines: 1,
                          style: AppText.figtree(15,
                              weight:
                                  compact ? FontWeight.w600 : FontWeight.w500),
                          highlightStyle: const TextStyle(
                              fontWeight: FontWeight.w800,
                              decoration: TextDecoration.underline),
                        ),
                        SizedBox(height: compact ? 2 : 8),
                        Text('@${person.username}',
                            style: AppText.figtree(12, color: AppColors.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (member.role.isNotEmpty) RoleChip(role: member.role),
          SizedBox(
            width: 28,
            child: _canManage
                ? _MemberMenu(community: community, member: member)
                : null,
          ),
        ],
      ),
    );
  }
}

/// Label peran biru kecil (Creator / Admin / Bot).
class RoleChip extends StatelessWidget {
  const RoleChip({super.key, required this.role});
  final String role;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFDBEAFB),
        border: Border.all(color: const Color(0xFF9CC3EC)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(role,
          style: AppText.figtree(10,
              weight: FontWeight.w600, color: AppColors.link)),
    );
  }
}

class _MemberMenu extends StatelessWidget {
  const _MemberMenu({required this.community, required this.member});
  final CommunityInfo community;
  final CommunityMember member;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<CommunityProvider>();
    final firstName = member.person.firstName;

    Widget item(String label, Color color, VoidCallback action) => InkWell(
          onTap: action,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Text(label,
                style:
                    AppText.figtree(14, weight: FontWeight.w500, color: color)),
          ),
        );

    return AnchoredPopup(
      targetAnchor: Alignment.bottomRight,
      followerAnchor: Alignment.topRight,
      offset: const Offset(0, 4),
      builder: (_, toggle) => Semantics(
        button: true,
        label: 'Opsi member',
        child: GestureDetector(
          onTap: toggle,
          child: const Center(child: AppIcon(AppIcons.dotsVertical, size: 18)),
        ),
      ),
      popupBuilder: (_, hide) => PopupMenuCard(children: [
        if (member.isAdmin)
          item('Hapus sebagai Admin', AppColors.ink, () {
            hide();
            provider.setRole(member, MemberRole.member);
            Toast.show(context, '$firstName bukan admin lagi');
          })
        else
          item('Jadikan Admin', AppColors.ink, () {
            hide();
            provider.setRole(member, MemberRole.admin);
            Toast.show(context, '$firstName sekarang admin');
          }),
        item('Keluarkan', AppColors.red, () {
          hide();
          provider.removeMember(community, member);
          Toast.show(context, '$firstName dikeluarkan');
        }),
      ]),
    );
  }
}
