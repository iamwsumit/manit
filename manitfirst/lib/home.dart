import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:manitfirst/announcement.dart';
import 'package:manitfirst/branch.dart';
import 'package:manitfirst/comps/subject_card.dart';
import 'package:manitfirst/syllabus.dart';
import 'package:manitfirst/utils/data.dart';
import 'package:manitfirst/utils/storage.dart';
import 'package:manitfirst/utils/theme.dart';
import 'package:manitfirst/utils/utility.dart';
import 'package:provider/provider.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final TextEditingController _searchController = TextEditingController();
  late Utils utils;
  String _query = '';
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    Data.setData(LocalStorage.getString('data'));
    utils = Utils(context: context);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshCatalog() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    try {
      final response = await http
          .get(
            Uri.parse(
              'https://raw.githubusercontent.com/iamwsumit/manit/refs/heads/main/data.json',
            ),
          )
          .timeout(const Duration(seconds: 6));
      if (response.statusCode == 200 && response.body.isNotEmpty) {
        LocalStorage.writeString('data', response.body);
        Data.setData(response.body);
        Utils.showToast(msg: 'Study catalog updated');
      }
    } catch (_) {
      Utils.showToast(msg: 'Using cached offline catalog');
    } finally {
      if (mounted) {
        setState(() => _refreshing = false);
      }
    }
  }

  void _openDepartment(DepartmentMeta dep) {
    if (!dep.available) {
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('${dep.title} — Coming Soon'),
          content: const Text(
            'Notes and PYPs for this department are not uploaded yet. Have study material you want to share with juniors & batchmates?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(dialogContext);
                Utils.launch(Utils.uploadContentFormUrl);
              },
              style: FilledButton.styleFrom(
                backgroundColor: MyTheme.primary,
              ),
              icon: const Icon(Icons.upload_file_rounded, size: 18),
              label: const Text('Upload Material'),
            ),
          ],
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BranchScreen(department: dep)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? MyTheme.darkBorder : MyTheme.lightBorder;
    final cardColor = isDark ? MyTheme.darkCard : MyTheme.lightCard;
    final firstYearStats = Data.getDepartmentStats(Data.firstYearMeta.key);
    final searchResults =
        _query.trim().isEmpty ? <SubjectItem>[] : Data.getSubjects(query: _query);

    return Scaffold(
      appBar: AppBar(
        title: const Text('MANIT Study Portal'),
        actions: [
          IconButton(
            tooltip: 'Schemes & Syllabus',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SyllabusScreen()),
              );
            },
            icon: const Icon(Icons.menu_book_rounded),
          ),
          IconButton(
            tooltip: 'Announcements',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const Announcement()),
              );
            },
            icon: const Icon(Icons.notifications_rounded),
          ),
          IconButton(
            tooltip: 'Toggle Theme',
            onPressed: () => context.read<MyTheme>().setTheme(),
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
        ],
      ),
      drawer: _AppDrawer(
        onOpenFirstYear: () => _openDepartment(Data.firstYearMeta),
        onOpenMe: () => _openDepartment(Data.btechDepartments.first),
        onShare: Utils.shareApp,
      ),
      body: RefreshIndicator(
        color: MyTheme.primary,
        onRefresh: _refreshCatalog,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1050),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HeroBanner(
                      searchController: _searchController,
                      query: _query,
                      onQueryChanged: (val) => setState(() => _query = val),
                      onClear: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
                    const SizedBox(height: 18),
                    if (_query.trim().isNotEmpty) ...[
                      Row(
                        children: [
                          Text(
                            'Search Results (${searchResults.length})',
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              color:
                                  isDark ? Colors.white : const Color(0xFF0F172A),
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            child: const Text('Clear'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (searchResults.isEmpty)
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
                              const SizedBox(height: 8),
                              Text(
                                'No subjects found for "$_query".',
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      else
                        _SubjectResponsiveGrid(subjects: searchResults),
                    ] else ...[
                      Row(
                        children: [
                          Expanded(
                            child: _QuickActionTile(
                              icon: Icons.account_balance_rounded,
                              title: 'Official Schemes',
                              subtitle: 'All Branch PDFs',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const SyllabusScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _QuickActionTile(
                              icon: Icons.upload_file_rounded,
                              title: 'Upload Content',
                              subtitle: 'Share Notes & PYPs',
                              onTap: () =>
                                  Utils.launch(Utils.uploadContentFormUrl),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _FirstYearHeroCard(
                        stats: firstYearStats,
                        onTap: () => _openDepartment(Data.firstYearMeta),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Text(
                            'Explore by Department',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color:
                                  isDark ? Colors.white : const Color(0xFF0F172A),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'B.Tech',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 900
                              ? 3
                              : constraints.maxWidth >= 580
                                  ? 2
                                  : 1;
                          if (cols == 1) {
                            return Column(
                              children: [
                                for (final dep in Data.btechDepartments) ...[
                                  _DepartmentCard(
                                    department: dep,
                                    stats: dep.available
                                        ? Data.getDepartmentStats(dep.key)
                                        : null,
                                    onTap: () => _openDepartment(dep),
                                  ),
                                  const SizedBox(height: 10),
                                ],
                              ],
                            );
                          }
                          const spacing = 12.0;
                          final cardWidth =
                              (constraints.maxWidth - spacing * (cols - 1)) /
                                  cols;
                          return Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: [
                              for (final dep in Data.btechDepartments)
                                SizedBox(
                                  width: cardWidth,
                                  child: _DepartmentCard(
                                    department: dep,
                                    stats: dep.available
                                        ? Data.getDepartmentStats(dep.key)
                                        : null,
                                    onTap: () => _openDepartment(dep),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      _CommunityFooterCard(),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final TextEditingController searchController;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClear;

  const _HeroBanner({
    required this.searchController,
    required this.query,
    required this.onQueryChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark
        ? MyTheme.primary.withValues(alpha: 0.14)
        : MyTheme.halkaPrimary.withValues(alpha: 0.55);
    final borderColor = isDark
        ? MyTheme.primary.withValues(alpha: 0.35)
        : MyTheme.primary.withValues(alpha: 0.35);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/manit.png',
                  width: 34,
                  height: 34,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notes, PYPs & Official Schemes',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      'NIT Bhopal • First Year & Mechanical Engineering',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12.5,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: searchController,
            onChanged: onQueryChanged,
            decoration: InputDecoration(
              hintText: 'Search subject or code (e.g. ME2101, Maths)...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      onPressed: onClear,
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
              filled: true,
              fillColor: isDark ? MyTheme.darkCard : Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? MyTheme.darkBorder : MyTheme.lightBorder;
    final cardColor = isDark ? MyTheme.darkCard : MyTheme.lightCard;

    return Material(
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: isDark
                      ? MyTheme.primary.withValues(alpha: 0.16)
                      : MyTheme.halkaPrimary.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: MyTheme.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 11.5,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FirstYearHeroCard extends StatelessWidget {
  final DepartmentStats stats;
  final VoidCallback onTap;

  const _FirstYearHeroCard({
    required this.stats,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? MyTheme.darkCard : Colors.white;

    return Material(
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: MyTheme.primary.withValues(alpha: 0.65),
          width: 1.5,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: MyTheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.school_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? MyTheme.primary.withValues(alpha: 0.18)
                                : MyTheme.halkaPrimary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'COMMON CURRICULUM',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? Colors.orange.shade200
                                  : Colors.deepOrange.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'First Year (All Branches)',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${stats.subjectCount} Subjects • ${stats.materialCount} Resources',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 13,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: MyTheme.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: MyTheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DepartmentCard extends StatelessWidget {
  final DepartmentMeta department;
  final DepartmentStats? stats;
  final VoidCallback onTap;

  const _DepartmentCard({
    required this.department,
    required this.stats,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? MyTheme.darkBorder : MyTheme.lightBorder;
    final cardColor = isDark ? MyTheme.darkCard : MyTheme.lightCard;
    final available = department.available;

    return Material(
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: available ? MyTheme.primary.withValues(alpha: 0.45) : border,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Opacity(
          opacity: available ? 1.0 : 0.72,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: available
                        ? (isDark
                            ? MyTheme.primary.withValues(alpha: 0.16)
                            : MyTheme.halkaPrimary.withValues(alpha: 0.7))
                        : (isDark ? Colors.white10 : const Color(0xFFF1F5F9)),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    department.icon,
                    color: available
                        ? MyTheme.primary
                        : (isDark ? Colors.white54 : const Color(0xFF64748B)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        department.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color:
                              isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        available && stats != null
                            ? '${stats!.subjectCount} Subjects • ${stats!.materialCount} Resources'
                            : department.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 12.5,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (available)
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: MyTheme.primary,
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white10 : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Coming Soon',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color:
                            isDark ? Colors.white60 : const Color(0xFF64748B),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SubjectResponsiveGrid extends StatelessWidget {
  final List<SubjectItem> subjects;

  const _SubjectResponsiveGrid({required this.subjects});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 920
            ? 3
            : constraints.maxWidth >= 600
                ? 2
                : 1;
        if (cols == 1) {
          return Column(
            children: [
              for (final subject in subjects) ...[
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
            for (final subject in subjects)
              SizedBox(
                width: cardWidth,
                child: SubjectCard(subject: subject),
              ),
          ],
        );
      },
    );
  }
}

class _CommunityFooterCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark
        ? MyTheme.primary.withValues(alpha: 0.10)
        : const Color(0xFFFFFBF5);
    final borderColor = MyTheme.primary.withValues(alpha: isDark ? 0.35 : 0.40);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: MyTheme.primary.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [MyTheme.primary, Colors.deepOrange],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.volunteer_activism_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Share Study Material',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Help fellow MANIT students learn faster',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12.5,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Have notes, PYPs, or syllabus PDFs for 1st, 2nd, or 3rd year? Submit them in under a minute.',
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: isDark ? Colors.white70 : const Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: FilledButton.icon(
                  onPressed: () => Utils.launch(Utils.uploadContentFormUrl),
                  style: FilledButton.styleFrom(
                    backgroundColor: MyTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.upload_file_rounded, size: 18),
                  label: const Text(
                    'Upload PDF',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  onPressed: () => Utils.launch(Utils.contactEmailUrl),
                  style: OutlinedButton.styleFrom(
                    foregroundColor:
                        isDark ? Colors.orange.shade200 : Colors.deepOrange,
                    side: BorderSide(color: borderColor),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.mail_outline_rounded, size: 17),
                  label: const Text(
                    'Contact',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  final VoidCallback onOpenFirstYear;
  final VoidCallback onOpenMe;
  final VoidCallback onShare;

  const _AppDrawer({
    required this.onOpenFirstYear,
    required this.onOpenMe,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: MyTheme.primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Image.asset('assets/manit.png', height: 42, width: 42),
                ),
                const SizedBox(height: 10),
                const Text(
                  'MANIT Study Portal',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Text(
                  'Notes • PYPs • Schemes & Syllabus',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_rounded),
            title: const Text('Home'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.school_rounded),
            title: const Text('First Year Subjects'),
            onTap: () {
              Navigator.pop(context);
              onOpenFirstYear();
            },
          ),
          ListTile(
            leading: const Icon(Icons.precision_manufacturing_rounded),
            title: const Text('Mechanical Engineering'),
            onTap: () {
              Navigator.pop(context);
              onOpenMe();
            },
          ),
          ListTile(
            leading: const Icon(Icons.menu_book_rounded),
            title: const Text('Schemes & Syllabus'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SyllabusScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.upload_file_rounded),
            title: const Text('Upload Content'),
            onTap: () {
              Navigator.pop(context);
              Utils.launch(Utils.uploadContentFormUrl);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.mail_outline_rounded),
            title: const Text('Contact (me@sumitkmr.com)'),
            onTap: () {
              Navigator.pop(context);
              Utils.launch(Utils.contactEmailUrl);
            },
          ),
          ListTile(
            leading: const Icon(Icons.public_rounded),
            title: const Text('Visit Website'),
            onTap: () {
              Navigator.pop(context);
              Utils.launch(Utils.websiteUrl);
            },
          ),
          ListTile(
            leading: const Icon(Icons.share_rounded),
            title: const Text('Share App'),
            onTap: () {
              Navigator.pop(context);
              onShare();
            },
          ),
        ],
      ),
    );
  }
}
