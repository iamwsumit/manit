import 'package:flutter/material.dart';
import 'package:manitfirst/comps/subject_card.dart';
import 'package:manitfirst/syllabus.dart';
import 'package:manitfirst/utils/data.dart';
import 'package:manitfirst/utils/theme.dart';
import 'package:manitfirst/utils/utility.dart';

class BranchScreen extends StatefulWidget {
  final DepartmentMeta department;

  const BranchScreen({
    super.key,
    required this.department,
  });

  @override
  State<BranchScreen> createState() => _BranchScreenState();
}

class _BranchScreenState extends State<BranchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_QuickSchemeDoc> _schemeDocsFor(String depKey) {
    if (depKey == 'first_year') {
      return const [
        _QuickSchemeDoc(
          title: '2025–26 First Year Scheme & Syllabus',
          subtitle: 'Updated combined scheme & syllabus',
          url:
              'https://www.manit.ac.in/sites/default/files/documents/BTech_Syllabus_2026_all_Updated.pdf',
        ),
        _QuickSchemeDoc(
          title: '2024 Batch First Year Scheme',
          subtitle: 'Pages 1–2 cover First Year',
          url:
              'https://www.manit.ac.in/sites/default/files/documents/B.Tech%20CSE%20Scheme%202024%20%281%29.pdf',
        ),
      ];
    }
    if (depKey == 'me') {
      return const [
        _QuickSchemeDoc(
          title: 'ME 2025–26 UG Scheme',
          subtitle: 'Year 2 & onwards updated codes',
          url:
              'https://www.manit.ac.in/sites/default/files/documents/ME%20_UG_Scheme_2025-26.pdf',
        ),
        _QuickSchemeDoc(
          title: 'ME 2024 B.Tech Scheme',
          subtitle: '2024 batch scheme PDF',
          url:
              'https://www.manit.ac.in/sites/default/files/documents/MECH%20BTech%20Scheme%202024.pdf',
        ),
        _QuickSchemeDoc(
          title: 'ME Complete Syllabus',
          subtitle: '2024 onwards syllabus PDF',
          url:
              'https://www.manit.ac.in/sites/default/files/documents/BTech%20Mechanical%202024%20Syllabus.pdf',
        ),
      ];
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? MyTheme.darkBorder : MyTheme.lightBorder;
    final cardColor = isDark ? MyTheme.darkCard : MyTheme.lightCard;
    final dep = widget.department;

    final allSubjects = Data.getSubjects(dep: dep.key);
    final filteredSubjects = _query.trim().isEmpty
        ? allSubjects
        : allSubjects.where((s) => s.matchesQuery(_query)).toList();
    final schemeDocs = _schemeDocsFor(dep.key);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dep.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17.5, fontWeight: FontWeight.w700),
            ),
            Text(
              '${allSubjects.length} subjects',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1050),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: 'Search ${dep.shortLabel} by subject or code...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                      filled: true,
                      fillColor: cardColor,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: border),
                      ),
                    ),
                  ),
                  if (schemeDocs.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Text(
                          'Official Schemes & Syllabus',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SyllabusScreen(),
                              ),
                            );
                          },
                          child: const Text('All Branches'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (var i = 0; i < schemeDocs.length; i++) ...[
                            if (i > 0) const SizedBox(width: 10),
                            _SchemeQuickCard(doc: schemeDocs[i]),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Text(
                        'Subjects (${filteredSubjects.length})',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                      const Spacer(),
                      if (_query.isNotEmpty)
                        TextButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          child: const Text('Reset filter'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (filteredSubjects.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: border),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 36,
                            color: MyTheme.primary,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _query.isEmpty
                                ? 'No subjects available yet for ${dep.title}.'
                                : 'No subjects matching "$_query".',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 920
                            ? 3
                            : constraints.maxWidth >= 600
                                ? 2
                                : 1;
                        if (cols == 1) {
                          return Column(
                            children: [
                              for (final subject in filteredSubjects) ...[
                                SubjectCard(subject: subject),
                                const SizedBox(height: 10),
                              ],
                            ],
                          );
                        }
                        const spacing = 12.0;
                        final cardWidth =
                            (constraints.maxWidth - spacing * (cols - 1)) / cols;
                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            for (final subject in filteredSubjects)
                              SizedBox(
                                width: cardWidth,
                                child: SubjectCard(subject: subject),
                              ),
                          ],
                        );
                      },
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

class _QuickSchemeDoc {
  final String title;
  final String subtitle;
  final String url;

  const _QuickSchemeDoc({
    required this.title,
    required this.subtitle,
    required this.url,
  });
}

class _SchemeQuickCard extends StatelessWidget {
  final _QuickSchemeDoc doc;

  const _SchemeQuickCard({required this.doc});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? MyTheme.darkBorder : MyTheme.lightBorder;
    final cardColor = isDark ? MyTheme.darkCard : MyTheme.lightCard;

    return Material(
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Utils.openPdf(
          context,
          url: doc.url,
          title: doc.title,
        ),
        child: Container(
          width: 245,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark
                      ? MyTheme.primary.withValues(alpha: 0.16)
                      : MyTheme.halkaPrimary.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.picture_as_pdf_rounded,
                  size: 20,
                  color: MyTheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doc.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      doc.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 11.5,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: MyTheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
