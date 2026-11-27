import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manitfirst/comps/subject_card.dart';
import 'package:manitfirst/utils/data.dart';

void main() {
  group('Data catalog parsing', () {
    setUp(() {
      Data.setData(jsonEncode({
        'maths1': {
          'name': 'Engineering Mathematics - I',
          'code': 'MC1101',
          'year': 1,
          'dep': 'first_year',
          'data': {
            'Assignments': [],
            'Notes': [
              {'title': 'Unit 1', 'desc': '', 'link': 'https://example.com/1.pdf'}
            ],
            'PYPs': [],
            'Books': [],
          },
        },
        'thermo': {
          'name': 'Engineering Thermodynamics',
          'code': 'ME2101',
          'year': 2,
          'dep': 'me',
          'data': {
            'Assignments': [],
            'Notes': [],
            'PYPs': [
              {'title': 'Mini 2025', 'desc': '', 'link': 'https://example.com/2.pdf'},
              {'title': 'End 2025', 'desc': '', 'link': 'https://example.com/3.pdf'},
            ],
            'Books': [],
          },
        },
        'empty-sub': {
          'name': 'Empty Subject',
          'code': 'ME2999',
          'year': 2,
          'dep': 'me',
          'data': {
            'Assignments': [],
            'Notes': [],
            'PYPs': [],
            'Books': [],
          },
        },
      }));
    });

    test('filters by department, query, and hides empty subjects', () {
      expect(Data.getSubjects().length, 2);
      expect(Data.getSubjects(dep: 'first_year').single.code, 'MC1101');
      expect(Data.getSubjects(dep: 'me').single.code, 'ME2101');
      expect(Data.getSubjects(query: 'me2101').single.name,
          'Engineering Thermodynamics');
      expect(Data.getSubjects(query: 'empty-sub'), isEmpty);

      final meStats = Data.getDepartmentStats('me');
      expect(meStats.subjectCount, 1);
      expect(meStats.materialCount, 2);
    });
  });

  testWidgets('SubjectCard shows code badge, year pill, and stats',
      (WidgetTester tester) async {
    const subject = SubjectItem(
      id: 'thermo',
      name: 'Engineering Thermodynamics',
      code: 'ME2101',
      year: 2,
      dep: 'me',
      categories: {
        'Notes': [],
        'PYPs': [
          {'title': 'End 2025', 'desc': '', 'link': 'https://example.com/a.pdf'}
        ],
      },
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SubjectCard(subject: subject),
        ),
      ),
    );

    expect(find.text('ME2101'), findsOneWidget);
    expect(find.text('Year 2'), findsOneWidget);
    expect(find.text('Engineering Thermodynamics'), findsOneWidget);
    expect(find.text('1 PYPs'), findsOneWidget);
  });
}
