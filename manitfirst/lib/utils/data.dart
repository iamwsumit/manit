import 'dart:convert';
import 'package:flutter/material.dart';

class SubjectItem {
  final String id;
  final String name;
  final String code;
  final int year;
  final String dep;
  final Map<String, List<dynamic>> categories;

  const SubjectItem({
    required this.id,
    required this.name,
    required this.code,
    required this.year,
    required this.dep,
    required this.categories,
  });

  factory SubjectItem.fromEntry(String id, Map<String, dynamic> raw) {
    final rawCategories = raw['data'];
    final parsedCategories = <String, List<dynamic>>{};
    if (rawCategories is Map) {
      for (final entry in rawCategories.entries) {
        final value = entry.value;
        parsedCategories[entry.key.toString()] =
            value is List ? List<dynamic>.from(value) : <dynamic>[];
      }
    }

    final rawYear = raw['year'];
    final year = rawYear is int
        ? rawYear
        : int.tryParse(rawYear?.toString() ?? '') ?? 1;

    return SubjectItem(
      id: id,
      name: (raw['name'] ?? id).toString(),
      code: (raw['code'] ?? '').toString(),
      year: year,
      dep: (raw['dep'] ?? 'first_year').toString(),
      categories: parsedCategories,
    );
  }

  Map<String, dynamic> toLegacyMap() => {
        'id': id,
        'name': name,
        'code': code,
        'year': year,
        'dep': dep,
        'data': categories,
      };

  int countFor(String key) => categories[key]?.length ?? 0;

  int get notesCount =>
      countFor('Notes') + countFor('Notes-2024') + countFor('Short-Notes');

  int get pypsCount => countFor('PYPs');

  int get assignmentsCount => countFor('Assignments');

  int get booksCount => countFor('Books');

  int get labCount => countFor('Lab');

  int get totalCount {
    var total = 0;
    for (final items in categories.values) {
      total += items.length;
    }
    return total;
  }

  bool get hasContent => totalCount > 0;

  String get yearLabel => 'Year $year';

  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        code.toLowerCase().contains(q) ||
        id.toLowerCase().contains(q);
  }
}

class DepartmentMeta {
  final String key;
  final String title;
  final String shortLabel;
  final String subtitle;
  final IconData icon;
  final bool available;

  const DepartmentMeta({
    required this.key,
    required this.title,
    required this.shortLabel,
    required this.subtitle,
    required this.icon,
    required this.available,
  });
}

class DepartmentStats {
  final int subjectCount;
  final int materialCount;

  const DepartmentStats({
    required this.subjectCount,
    required this.materialCount,
  });
}

class Data {
  static String data = '{}';

  static const DepartmentMeta firstYearMeta = DepartmentMeta(
    key: 'first_year',
    title: 'First Year (All Branches)',
    shortLabel: '1st Year',
    subtitle: 'Common Engineering Curriculum • Sem 1 & 2 (2025–26)',
    icon: Icons.school_rounded,
    available: true,
  );

  static const List<DepartmentMeta> btechDepartments = [
    DepartmentMeta(
      key: 'me',
      title: 'Mechanical Engineering',
      shortLabel: 'ME',
      subtitle: 'Year 2 & Year 3 • PYPs, Notes & Schemes',
      icon: Icons.precision_manufacturing_rounded,
      available: true,
    ),
    DepartmentMeta(
      key: 'cse',
      title: 'Computer Science & Eng.',
      shortLabel: 'CSE',
      subtitle: 'Notes & PYPs',
      icon: Icons.computer_rounded,
      available: false,
    ),
    DepartmentMeta(
      key: 'ece',
      title: 'Electronics & Comm. Eng.',
      shortLabel: 'ECE',
      subtitle: 'Notes & PYPs',
      icon: Icons.memory_rounded,
      available: false,
    ),
    DepartmentMeta(
      key: 'ee',
      title: 'Electrical Engineering',
      shortLabel: 'EE',
      subtitle: 'Notes & PYPs',
      icon: Icons.bolt_rounded,
      available: false,
    ),
    DepartmentMeta(
      key: 'civil',
      title: 'Civil Engineering',
      shortLabel: 'Civil',
      subtitle: 'Notes & PYPs',
      icon: Icons.domain_rounded,
      available: false,
    ),
    DepartmentMeta(
      key: 'chemical',
      title: 'Chemical Engineering',
      shortLabel: 'Chem',
      subtitle: 'Notes & PYPs',
      icon: Icons.science_rounded,
      available: false,
    ),
    DepartmentMeta(
      key: 'mme',
      title: 'Materials & Metallurgical',
      shortLabel: 'MME',
      subtitle: 'Notes & PYPs',
      icon: Icons.layers_rounded,
      available: false,
    ),
    DepartmentMeta(
      key: 'esce',
      title: 'Energy & Electric Vehicles',
      shortLabel: 'EScE',
      subtitle: 'Notes & PYPs',
      icon: Icons.electric_car_rounded,
      available: false,
    ),
  ];

  static DepartmentMeta? findDepartment(String key) {
    if (key == firstYearMeta.key) return firstYearMeta;
    for (final dep in btechDepartments) {
      if (dep.key == key) return dep;
    }
    return null;
  }

  static void setData(String? d) {
    if (d == null || d.trim().isEmpty) {
      data = '{}';
      return;
    }
    data = d;
  }

  static Map<String, dynamic> getData() {
    try {
      final decoded = jsonDecode(data);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {}
    return <String, dynamic>{};
  }

  static List<SubjectItem> getSubjects({String? dep, String? query}) {
    final raw = getData();
    final items = <SubjectItem>[];
    for (final entry in raw.entries) {
      if (entry.value is! Map) continue;
      final item = SubjectItem.fromEntry(
        entry.key,
        Map<String, dynamic>.from(entry.value as Map),
      );
      if (!item.hasContent) continue;
      if (dep != null && item.dep != dep) continue;
      if (query != null && query.trim().isNotEmpty && !item.matchesQuery(query)) {
        continue;
      }
      items.add(item);
    }
    return items;
  }

  static DepartmentStats getDepartmentStats(String dep) {
    final subjects = getSubjects(dep: dep);
    var materialCount = 0;
    for (final subject in subjects) {
      materialCount += subject.totalCount;
    }
    return DepartmentStats(
      subjectCount: subjects.length,
      materialCount: materialCount,
    );
  }
}
