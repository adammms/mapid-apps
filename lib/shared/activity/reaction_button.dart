import 'package:flutter/material.dart';

import 'package:mapid_apps/core/theme/theme.dart';
import 'package:mapid_apps/core/widgets/widgets.dart';
import 'package:mapid_apps/data/dummy_data.dart';

/// Ikon "beri reaksi". Saat ditekan muncul [ReactionBar]; emoji yang sudah
/// dipilih ([selected]) ditampilkan menggantikan ikon.
class ReactionButton extends StatelessWidget {
  const ReactionButton({
    super.key,
    required this.selected,
    required this.onPick,
  });

  final String? selected;

  /// Dipanggil dengan emoji yang dipilih (memilih emoji yang sama
  /// berarti membatalkan — logika itu diurus pemanggil).
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return AnchoredPopup(
      targetAnchor: Alignment.topLeft,
      followerAnchor: Alignment.bottomLeft,
      offset: const Offset(-10, -12),
      builder: (_, toggle) => Semantics(
        button: true,
        label: 'Beri reaksi',
        child: Pressable(
          onTap: toggle,
          child: SizedBox(
            width: 24,
            height: 24,
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, anim) => ScaleTransition(
                  scale:
                      CurvedAnimation(parent: anim, curve: Curves.elasticOut),
                  child: child,
                ),
                child: selected != null
                    ? Text(selected!,
                        key: ValueKey(selected),
                        style: const TextStyle(fontSize: 20, height: 1))
                    : const AppIcon(AppIcons.mood,
                        key: ValueKey('none'), color: AppColors.grey7a),
              ),
            ),
          ),
        ),
      ),
      popupBuilder: (_, hide) => ReactionBar(
        emojis: DummyData.emojis,
        selected: selected,
        onPick: (emoji) {
          hide();
          onPick(emoji);
        },
      ),
    );
  }
}
