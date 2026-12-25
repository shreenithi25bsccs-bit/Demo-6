import 'package:material_ui/material_ui.dart';

import '../data/local_profiles.dart';
import '../theme.dart';

class ProfileMenuButton extends StatelessWidget {
  const ProfileMenuButton({super.key, this.expanded = false});

  final bool expanded;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<LocalProfile>(
      valueListenable: LocalProfiles.current,
      builder: (context, profile, child) {
        return PopupMenuButton<String>(
          tooltip: 'Switch local profile',
          onSelected: (selection) async {
            try {
              if (selection == _newProfileValue) {
                final name = await _askForProfileName(context);
                if (name != null) await LocalProfiles.create(name);
              } else {
                await LocalProfiles.activate(selection);
              }
            } catch (error) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Could not change profile: $error')),
              );
            }
          },
          itemBuilder: (context) => [
            ...LocalProfiles.profiles.map(
              (entry) => PopupMenuItem<String>(
                value: entry.id,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 15,
                      backgroundColor: _profileColor(entry),
                      child: Text(
                        _initial(entry.name),
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        entry.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (entry.id == profile.id)
                      const Icon(Icons.check_rounded, size: 18),
                  ],
                ),
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem<String>(
              value: _newProfileValue,
              child: Row(
                children: [
                  Icon(Icons.person_add_alt_1_rounded, size: 19),
                  SizedBox(width: 10),
                  Text('Add a profile'),
                ],
              ),
            ),
          ],
          child: Container(
            constraints: BoxConstraints(maxWidth: expanded ? 520 : 172),
            width: expanded ? double.infinity : null,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: expanded ? Colors.transparent : Colors.white,
              border: expanded ? null : Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: _profileColor(profile),
                  child: Text(
                    _initial(profile.name),
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                if (expanded)
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 14,
                        ),
                        children: [
                          const TextSpan(text: 'Artworks for '),
                          TextSpan(
                            text: profile.name,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                else
                  Flexible(
                    child: Text(
                      profile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (expanded)
                  const Text(
                    'Switch',
                    style: TextStyle(
                      color: AppColors.lilac,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                Icon(
                  expanded
                      ? Icons.switch_account_outlined
                      : Icons.expand_more_rounded,
                  color: AppColors.muted,
                  size: 18,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<String?> _askForProfileName(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add a local profile'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 32,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'e.g. Alex',
          ),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Create profile'),
          ),
        ],
      ),
    );
    controller.dispose();
    return name;
  }

  static const _newProfileValue = '__new_profile__';

  Color _profileColor(LocalProfile profile) {
    final colors = [
      AppColors.lavender,
      AppColors.peach,
      AppColors.mint,
      AppColors.yellow,
    ];
    return colors[profile.avatarColorIndex % colors.length];
  }

  String _initial(String name) {
    final trimmedName = name.trim();
    return trimmedName.isEmpty
        ? '?'
        : String.fromCharCode(trimmedName.runes.first).toUpperCase();
  }
}
