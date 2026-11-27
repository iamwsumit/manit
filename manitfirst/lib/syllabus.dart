import 'package:flutter/material.dart';
import 'package:manitfirst/utils/theme.dart';
import 'package:manitfirst/utils/utility.dart';

class SyllabusLink {
  final String label;
  final String url;
  final bool isScheme;

  const SyllabusLink({
    required this.label,
    required this.url,
    this.isScheme = true,
  });
}

class SyllabusEntry {
  final String batchTag;
  final String scope;
  final String title;
  final String subtitle;
  final List<SyllabusLink> links;

  const SyllabusEntry({
    required this.batchTag,
    required this.scope,
    required this.title,
    required this.subtitle,
    required this.links,
  });
}

class SyllabusSectionData {
  final String id;
  final String filterLabel;
  final String title;
  final List<SyllabusEntry> entries;

  const SyllabusSectionData({
    required this.id,
    required this.filterLabel,
    required this.title,
    required this.entries,
  });
}

class SyllabusScreen extends StatefulWidget {
  final String initialFilter;

  const SyllabusScreen({
    super.key,
    this.initialFilter = 'all',
  });

  static const List<SyllabusSectionData> sections = [
    SyllabusSectionData(
      id: 'first_year',
      filterLabel: 'First Year',
      title: 'First Year Scheme & Syllabus (2025–26 Onwards)',
      entries: [
        SyllabusEntry(
          batchTag: '2025–26 Onwards',
          scope: 'Sem 1 & 2 • All Sections',
          title: 'B.Tech. / Dual Degree First Year Scheme & Syllabus',
          subtitle:
              'Complete official scheme and syllabus covering all first-year branches.',
          links: [
            SyllabusLink(
              label: 'Scheme & Syllabus',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/BTech_Syllabus_2026_all_Updated.pdf',
            ),
          ],
        ),
      ],
    ),
    SyllabusSectionData(
      id: '2025',
      filterLabel: '2025–26 Batch',
      title: 'Students Admitted 2025–26 Onwards',
      entries: [
        SyllabusEntry(
          batchTag: '2025–26 Batch',
          scope: 'Sem 1–8',
          title: 'Computer Science & Engineering (CSE)',
          subtitle: 'UG scheme (2025–26) and CSE syllabus',
          links: [
            SyllabusLink(
              label: 'Scheme',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/CSE_UG_Scheme_2025-26.pdf',
            ),
            SyllabusLink(
              label: 'Syllabus',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/Syllabus%202021_Final.pdf',
              isScheme: false,
            ),
          ],
        ),
        SyllabusEntry(
          batchTag: '2025–26 Batch',
          scope: 'Sem 1–8',
          title: 'Electronics & Communication Eng. (ECE)',
          subtitle: 'UG scheme (V2) and ECE syllabus',
          links: [
            SyllabusLink(
              label: 'Scheme',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/ECE_UG_Scheme_2025-26V2.pdf',
            ),
            SyllabusLink(
              label: 'Syllabus',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/B%20Tech%20ECE%20Syllabus%202024%20Onwards%20Admission%20Batches.pdf',
              isScheme: false,
            ),
          ],
        ),
        SyllabusEntry(
          batchTag: '2025–26 Batch',
          scope: 'Sem 1–8',
          title: 'Electrical Engineering (EE)',
          subtitle: 'UG scheme (V2) and EE syllabus',
          links: [
            SyllabusLink(
              label: 'Scheme',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/EE_UG_Scheme_2025-26V2.pdf',
            ),
            SyllabusLink(
              label: 'Syllabus',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/B.Tech_.%20Electrical%20Syllabus%20%26amp%3B%20Scheme.pdf',
              isScheme: false,
            ),
          ],
        ),
        SyllabusEntry(
          batchTag: '2025–26 Batch',
          scope: 'Sem 1–8',
          title: 'Electrical Eng. with E-Mobility',
          subtitle: 'UG scheme (V2) for EE E-Mobility',
          links: [
            SyllabusLink(
              label: 'Scheme',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/EE%20E_Mobility_UG_Scheme_2025-26V2.pdf',
            ),
          ],
        ),
        SyllabusEntry(
          batchTag: '2025–26 Batch',
          scope: 'Sem 3–8 & Electives',
          title: 'Mechanical Engineering (ME)',
          subtitle: 'UG scheme and ME syllabus',
          links: [
            SyllabusLink(
              label: 'Scheme',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/ME%20_UG_Scheme_2025-26.pdf',
            ),
            SyllabusLink(
              label: 'Syllabus',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/BTech%20Mechanical%202024%20Syllabus.pdf',
              isScheme: false,
            ),
          ],
        ),
        SyllabusEntry(
          batchTag: 'July 2025 Onwards',
          scope: 'Dual Degree',
          title: 'Eng. & Computational Mechanics (ME)',
          subtitle: 'B.Tech & M.Tech Dual Degree curriculum',
          links: [
            SyllabusLink(
              label: 'Scheme & Syllabus',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/Dual%20Degree%20Program_Engineering%20and%20Computational%20Mecahnics_MANIT%20Bhopal.pdf',
            ),
          ],
        ),
        SyllabusEntry(
          batchTag: '2025–26 Batch',
          scope: 'Sem 3–8',
          title: 'Civil Engineering',
          subtitle: 'UG scheme and Civil syllabus',
          links: [
            SyllabusLink(
              label: 'Scheme',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/Civil_UG_Scheme_2025-26.pdf',
            ),
            SyllabusLink(
              label: 'Syllabus',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/Scheme%20and%20syllabus%20%20UG%20with%20revised%20codes.pdf',
              isScheme: false,
            ),
          ],
        ),
        SyllabusEntry(
          batchTag: '2025–26 Batch',
          scope: 'Sem 3–8',
          title: 'Chemical Engineering',
          subtitle: 'UG scheme (2025–26) and Chemical syllabus',
          links: [
            SyllabusLink(
              label: 'Scheme',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/Chemical_Engg_UG_Scheme_2025-26.pdf',
            ),
            SyllabusLink(
              label: 'Scheme (V2)',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/B.Tech_2025_Scheme_2025_Batch_Admitted_Onwards.pdf',
            ),
            SyllabusLink(
              label: 'Syllabus',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/B.Tech_2024_Scheme_2024_Batch_Admitted_Onwards.pdf',
              isScheme: false,
            ),
          ],
        ),
        SyllabusEntry(
          batchTag: '2025–26 Batch',
          scope: 'Sem 1–8',
          title: 'Materials & Metallurgical Eng. (MME)',
          subtitle: 'UG scheme and MME / MSME syllabus',
          links: [
            SyllabusLink(
              label: 'Scheme',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/MME_UG_Scheme_2025-26.pdf',
            ),
            SyllabusLink(
              label: 'Syllabus',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/New%20Scheme%20and%20Syllabus%20%20B%20Tech%20MSME.pdf',
              isScheme: false,
            ),
          ],
        ),
        SyllabusEntry(
          batchTag: '2025–26 Batch',
          scope: 'Sem 1–8',
          title: 'Energy & Electric Vehicles Eng. (EScE)',
          subtitle: 'UG scheme for EScE',
          links: [
            SyllabusLink(
              label: 'Scheme',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/EScE_UG_Scheme_2025-26.pdf',
            ),
          ],
        ),
      ],
    ),
    SyllabusSectionData(
      id: '2024',
      filterLabel: '2024 Batch',
      title: 'Students Admitted 2024 Onwards',
      entries: [
        SyllabusEntry(
          batchTag: '2024 Batch',
          scope: 'Sem 1–8 & Electives',
          title: 'Computer Science & Engineering (CSE)',
          subtitle: '2024 scheme (incl. First Year) and CSE syllabus',
          links: [
            SyllabusLink(
              label: 'Scheme',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/B.Tech%20CSE%20Scheme%202024%20%281%29.pdf',
            ),
            SyllabusLink(
              label: 'Syllabus',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/Syllabus%202021_Final.pdf',
              isScheme: false,
            ),
          ],
        ),
        SyllabusEntry(
          batchTag: '2024 Batch',
          scope: 'Sem 3–8 & Electives',
          title: 'Electronics & Communication Eng. (ECE)',
          subtitle: '2024 scheme and ECE syllabus',
          links: [
            SyllabusLink(
              label: 'Scheme',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/new%20scheme%20%282%29%20%281%29.pdf',
            ),
            SyllabusLink(
              label: 'Syllabus',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/B%20Tech%20ECE%20Syllabus%202024%20Onwards%20Admission%20Batches.pdf',
              isScheme: false,
            ),
          ],
        ),
        SyllabusEntry(
          batchTag: '2024 Batch',
          scope: 'Sem 3–8',
          title: 'Electrical Engineering (EE)',
          subtitle: '2024 scheme and EE syllabus',
          links: [
            SyllabusLink(
              label: 'Scheme',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/EE%20UG%20SCHEME%202024.pdf',
            ),
            SyllabusLink(
              label: 'Syllabus',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/B.Tech_.%20Electrical%20Syllabus%20%26amp%3B%20Scheme.pdf',
              isScheme: false,
            ),
          ],
        ),
        SyllabusEntry(
          batchTag: '2024 Batch',
          scope: 'Sem 3–8 & Electives',
          title: 'Mechanical Engineering (ME)',
          subtitle: '2024 scheme and complete ME syllabus',
          links: [
            SyllabusLink(
              label: 'Scheme',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/MECH%20BTech%20Scheme%202024.pdf',
            ),
            SyllabusLink(
              label: 'Syllabus',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/BTech%20Mechanical%202024%20Syllabus.pdf',
              isScheme: false,
            ),
          ],
        ),
        SyllabusEntry(
          batchTag: '2024 Batch',
          scope: 'Sem 3–8 & Electives',
          title: 'Civil Engineering',
          subtitle: '2024 scheme and complete Civil syllabus',
          links: [
            SyllabusLink(
              label: 'Scheme',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/UG%20Scheme%20Civil%202024.pdf',
            ),
            SyllabusLink(
              label: 'Syllabus',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/Scheme%20and%20syllabus%20%20UG%20with%20revised%20codes.pdf',
              isScheme: false,
            ),
          ],
        ),
        SyllabusEntry(
          batchTag: '2024 Batch',
          scope: 'Sem 3–8',
          title: 'Chemical Engineering',
          subtitle: 'Scheme & syllabus w.e.f. 2024–25',
          links: [
            SyllabusLink(
              label: 'Scheme',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/Chemical%20UG%20Scheme%202024%20Pdf.pdf',
            ),
            SyllabusLink(
              label: 'Syllabus',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/B.Tech_2024_Scheme_2024_Batch_Admitted_Onwards.pdf',
              isScheme: false,
            ),
          ],
        ),
        SyllabusEntry(
          batchTag: '2024 Batch',
          scope: 'Sem 3–8 & Electives',
          title: 'Materials & Metallurgical Eng. (MME)',
          subtitle: '2024 scheme and MME / MSME syllabus',
          links: [
            SyllabusLink(
              label: 'Scheme',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/B.Tech_Scheme_27.05.25%20%281%29.pdf',
            ),
            SyllabusLink(
              label: 'Syllabus',
              url:
                  'https://www.manit.ac.in/sites/default/files/documents/New%20Scheme%20and%20Syllabus%20%20B%20Tech%20MSME.pdf',
              isScheme: false,
            ),
          ],
        ),
      ],
    ),
  ];

  @override
  State<SyllabusScreen> createState() => _SyllabusScreenState();
}

class _SyllabusScreenState extends State<SyllabusScreen> {
  late String _selectedSection;
  String _query = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedSection = widget.initialFilter;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? MyTheme.darkBorder : MyTheme.lightBorder;
    final cardColor = isDark ? MyTheme.darkCard : MyTheme.lightCard;

    final visibleSections = SyllabusScreen.sections
        .where((s) => _selectedSection == 'all' || s.id == _selectedSection)
        .map((section) {
          if (_query.trim().isEmpty) return section;
          final q = _query.trim().toLowerCase();
          final filtered = section.entries.where((e) {
            return e.title.toLowerCase().contains(q) ||
                e.subtitle.toLowerCase().contains(q) ||
                e.batchTag.toLowerCase().contains(q);
          }).toList();
          return SyllabusSectionData(
            id: section.id,
            filterLabel: section.filterLabel,
            title: section.title,
            entries: filtered,
          );
        })
        .where((s) => s.entries.isNotEmpty)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Schemes & Syllabus'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Official MANIT Bhopal PDFs',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Direct official B.Tech schemes and syllabus links by admission batch.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 13.5,
                        ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: 'Filter department or batch (e.g. ME, CSE, 2024)...',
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
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChipButton(
                          label: 'All Batches',
                          selected: _selectedSection == 'all',
                          onTap: () => setState(() => _selectedSection = 'all'),
                        ),
                        for (final sec in SyllabusScreen.sections) ...[
                          const SizedBox(width: 8),
                          _FilterChipButton(
                            label: sec.filterLabel,
                            selected: _selectedSection == sec.id,
                            onTap: () => setState(() => _selectedSection = sec.id),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (visibleSections.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: border),
                      ),
                      child: const Center(
                        child: Text('No scheme or syllabus matched your filter.'),
                      ),
                    )
                  else
                    for (final section in visibleSections) ...[
                      Text(
                        section.title,
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : const Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 10),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final crossAxisCount = constraints.maxWidth >= 720 ? 2 : 1;
                          if (crossAxisCount == 1) {
                            return Column(
                              children: [
                                for (final entry in section.entries) ...[
                                  _SyllabusCard(entry: entry),
                                  const SizedBox(height: 10),
                                ],
                              ],
                            );
                          }
                          final cardWidth = (constraints.maxWidth - 12) / 2;
                          return Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              for (final entry in section.entries)
                                SizedBox(
                                  width: cardWidth,
                                  child: _SyllabusCard(entry: entry),
                                ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                    ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: MyTheme.primary,
      backgroundColor: isDark ? MyTheme.darkCard : MyTheme.lightCard,
      labelStyle: TextStyle(
        color: selected
            ? Colors.white
            : (isDark ? Colors.white70 : const Color(0xFF334155)),
        fontWeight: FontWeight.w600,
        fontSize: 12.5,
      ),
    );
  }
}

class _SyllabusCard extends StatelessWidget {
  final SyllabusEntry entry;

  const _SyllabusCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? MyTheme.darkBorder : MyTheme.lightBorder;
    final cardColor = isDark ? MyTheme.darkCard : MyTheme.lightCard;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white10 : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: border),
                ),
                child: Text(
                  entry.batchTag,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white70 : const Color(0xFF334155),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                entry.scope,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 11.5,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            entry.title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            entry.subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: border)),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final link in entry.links)
                  FilledButton.icon(
                    onPressed: () => Utils.openPdf(
                      context,
                      url: link.url,
                      title: '${entry.title} — ${link.label}',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: MyTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: Icon(
                      link.isScheme
                          ? Icons.picture_as_pdf_rounded
                          : Icons.description_rounded,
                      size: 16,
                    ),
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          link.label,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right_rounded, size: 15),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
