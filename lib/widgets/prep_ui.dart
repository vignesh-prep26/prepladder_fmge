import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Initials for a faculty name, e.g. "Dr. Mohammed Azam" -> "MA".
String facultyInitials(String faculty) {
  final cleaned = faculty.replaceAll(RegExp(r'^(Dr\.?|Prof\.?)\s+'), '');
  final parts =
      cleaned.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts.first[0] + parts.last[0]).toUpperCase();
}

/// Coloured circular avatar with the faculty member's initials.
class FacultyAvatar extends StatelessWidget {
  const FacultyAvatar({
    super.key,
    required this.faculty,
    required this.color,
    this.radius = 22,
  });

  final String faculty;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: color.withValues(alpha: 0.16),
      child: Text(
        facultyInitials(faculty),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: radius * 0.72,
        ),
      ),
    );
  }
}

/// "44 min" under an hour, otherwise "01 hr 08 min" (PrepLadder style).
String formatLectureDuration(int minutes) {
  if (minutes < 60) return '$minutes min';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return '${h.toString().padLeft(2, '0')} hr ${m.toString().padLeft(2, '0')} min';
}

/// Rounded top search bar used across the main tabs:
/// search icon + "Search for Videos, QBank & more" + info icon at right.
class PrepSearchBar extends StatelessWidget {
  const PrepSearchBar({
    super.key,
    this.onChanged,
    this.onInfoTap,
    this.hintText = 'Search for Videos, QBank & more',
    this.readOnly = false,
    this.onTap,
  });

  final ValueChanged<String>? onChanged;
  final VoidCallback? onInfoTap;
  final String hintText;
  final bool readOnly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextField(
      readOnly: readOnly,
      onTap: onTap,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          color: isDark ? AppColors.darkMuted : AppColors.lightMuted,
          fontSize: 14,
        ),
        prefixIcon: const Icon(Icons.search_rounded, size: 22),
        suffixIcon: onInfoTap == null
            ? null
            : IconButton(
                tooltip: 'About this library',
                onPressed: onInfoTap,
                icon: const Icon(Icons.info_outline_rounded, size: 21),
              ),
        filled: true,
        fillColor: isDark ? AppColors.darkSurface : AppColors.lightCard,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.primary, width: 1.4),
        ),
      ),
    );
  }
}

/// Pill filter chip in the PrepLadder subject-screen style:
/// the selected pill gets a dark outline, the rest stay plain.
class PrepFilterPill extends StatelessWidget {
  const PrepFilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? AppColors.darkText : AppColors.lightText;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: selected
              ? (isDark ? AppColors.darkSurface : Colors.white)
              : Colors.transparent,
          border: Border.all(
            color: selected
                ? fg
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: fg,
          ),
        ),
      ),
    );
  }
}

/// Small square icon tile with a label underneath (Home / Videos shortcuts).
class PrepShortcutTile extends StatelessWidget {
  const PrepShortcutTile({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: color, size: 23),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
