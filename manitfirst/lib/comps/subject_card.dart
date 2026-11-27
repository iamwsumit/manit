import 'package:flutter/material.dart';
import 'package:manitfirst/subject.dart';
import 'package:manitfirst/utils/data.dart';
import 'package:manitfirst/utils/theme.dart';

class SubjectCard extends StatefulWidget {
  final SubjectItem subject;

  const SubjectCard({
    super.key,
    required this.subject,
  });

  @override
  State<SubjectCard> createState() => _SubjectCardState();
}

class _SubjectCardState extends State<SubjectCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subject = widget.subject;
    final cardColor = isDark ? MyTheme.darkCard : MyTheme.lightCard;
    final defaultBorder = isDark ? MyTheme.darkBorder : MyTheme.lightBorder;
    final stats = _buildStatPills(subject, isDark);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Material(
        color: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: _isHovered ? MyTheme.primary : defaultBorder,
            width: _isHovered ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => Subject(data: subject.toLegacyMap()),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (subject.code.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? MyTheme.primary.withValues(alpha: 0.16)
                                  : MyTheme.halkaPrimary.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              subject.code,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                                color: isDark
                                    ? Colors.orange.shade300
                                    : Colors.deepOrange.shade800,
                              ),
                            ),
                          ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: defaultBorder),
                          ),
                          child: Text(
                            subject.yearLabel,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 44,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          subject.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.only(top: 10),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: defaultBorder)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: stats,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: subject.hasContent
                            ? MyTheme.primary
                            : Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildStatPills(SubjectItem subject, bool isDark) {
    final specs = <(String, int)>[
      ('Notes', subject.notesCount),
      ('PYPs', subject.pypsCount),
      ('Assign', subject.assignmentsCount),
      ('Books', subject.booksCount),
      ('Lab', subject.labCount),
    ].where((entry) => entry.$2 > 0).toList();

    if (specs.isEmpty) {
      return [
        _StatChip(
          label: 'Content coming soon',
          isDark: isDark,
          muted: true,
        ),
      ];
    }

    return [
      for (var i = 0; i < specs.length; i++) ...[
        if (i > 0) const SizedBox(width: 6),
        _StatChip(
          label: '${specs[i].$2} ${specs[i].$1}',
          isDark: isDark,
          muted: false,
        ),
      ],
    ];
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final bool isDark;
  final bool muted;

  const _StatChip({
    required this.label,
    required this.isDark,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    final bg = muted
        ? (isDark ? Colors.white10 : const Color(0xFFF1F5F9))
        : (isDark
            ? Colors.orange.withValues(alpha: 0.12)
            : const Color(0xFFFFF7ED));
    final fg = muted
        ? (isDark ? Colors.white54 : const Color(0xFF64748B))
        : (isDark ? Colors.orange.shade200 : Colors.orange.shade900);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
