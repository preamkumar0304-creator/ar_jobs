import 'package:collection/collection.dart';

enum EducationType {
  sslc,
  hsc,
  diploma,
  iti,
  ugDegree,
  pgDegree,
  phd,
  other,
}

extension EducationTypeX on EducationType {
  String get label {
    switch (this) {
      case EducationType.sslc:
        return '10th / SSLC';
      case EducationType.hsc:
        return '12th / HSC';
      case EducationType.diploma:
        return 'Diploma';
      case EducationType.iti:
        return 'ITI';
      case EducationType.ugDegree:
        return 'UG Degree';
      case EducationType.pgDegree:
        return 'PG Degree';
      case EducationType.phd:
        return 'PhD';
      case EducationType.other:
        return 'Other';
    }
  }

  static EducationType fromLabel(String value) {
    return EducationType.values.firstWhere(
      (EducationType item) => item.label == value,
      orElse: () => EducationType.other,
    );
  }
}

enum EducationFieldInputType { text, numeric, dropdown, year }

class EducationFieldDefinition {
  const EducationFieldDefinition({
    required this.key,
    required this.label,
    required this.inputType,
    this.required = true,
    this.options = const <String>[],
    this.searchable = false,
  });

  final String key;
  final String label;
  final EducationFieldInputType inputType;
  final bool required;
  final List<String> options;
  final bool searchable;
}

class EducationProfileEntry {
  EducationProfileEntry({
    required this.id,
    required this.type,
    required this.fields,
    this.skills = const <String>[],
    this.preferredJobType = '',
  });

  final String id;
  final EducationType type;
  final Map<String, String> fields;
  final List<String> skills;
  final String preferredJobType;

  String get title {
    final String value = _firstNonEmpty(
          <String>['degreeType', 'stream', 'diplomaCourse', 'tradeName'],
        ) ??
        type.label;
    return '${type.label} - $value';
  }

  String get subtitle {
    final String institute = _firstNonEmpty(<String>[
          'schoolName',
          'collegeName',
          'instituteName',
          'universityName',
        ]) ??
        'Institute not specified';
    final String year = fields['passedOutYear'] ?? '';
    return year.isEmpty ? institute : '$institute - $year';
  }

  EducationProfileEntry copyWith({
    String? id,
    EducationType? type,
    Map<String, String>? fields,
    List<String>? skills,
    String? preferredJobType,
  }) {
    return EducationProfileEntry(
      id: id ?? this.id,
      type: type ?? this.type,
      fields: fields ?? this.fields,
      skills: skills ?? this.skills,
      preferredJobType: preferredJobType ?? this.preferredJobType,
    );
  }

  String? _firstNonEmpty(List<String> keys) {
    return keys
        .map((String key) => fields[key]?.trim() ?? '')
        .firstWhereOrNull((String value) => value.isNotEmpty);
  }
}

class EducationCatalog {
  static const List<String> streams = <String>[
    'Science',
    'Commerce',
    'Arts',
    'Other',
  ];

  static const List<String> ugDegreeTypes = <String>[
    'B.E',
    'B.Tech',
    'B.Sc',
    'B.Com',
    'BBA',
    'BA',
    'BCA',
    'Other',
  ];

  static const List<String> pgDegreeTypes = <String>[
    'M.E',
    'M.Tech',
    'MBA',
    'MCA',
    'M.Sc',
    'MA',
    'M.Com',
    'Other',
  ];

  static const List<String> diplomaCourses = <String>[
    'Diploma in Mechanical',
    'Diploma in ECE',
    'Diploma in CSE',
    'Diploma in Civil',
    'Diploma in Electrical',
    'Other',
  ];

  static const List<String> itiTrades = <String>[
    'Electrician',
    'Welder',
    'Fitter',
    'AC Technician',
    'Plumbing',
    'Motor Rewinding',
    'Other',
  ];

  static Map<EducationType, List<EducationFieldDefinition>> get fieldMap =>
      <EducationType, List<EducationFieldDefinition>>{
        EducationType.sslc: const <EducationFieldDefinition>[
          EducationFieldDefinition(
            key: 'schoolName',
            label: 'School Name',
            inputType: EducationFieldInputType.text,
          ),
          EducationFieldDefinition(
            key: 'board',
            label: 'Board',
            inputType: EducationFieldInputType.text,
          ),
          EducationFieldDefinition(
            key: 'score',
            label: 'Percentage / CGPA',
            inputType: EducationFieldInputType.numeric,
          ),
          EducationFieldDefinition(
            key: 'passedOutYear',
            label: 'Passed Out Year',
            inputType: EducationFieldInputType.year,
            searchable: true,
          ),
        ],
        EducationType.hsc: const <EducationFieldDefinition>[
          EducationFieldDefinition(
            key: 'schoolName',
            label: 'School Name',
            inputType: EducationFieldInputType.text,
          ),
          EducationFieldDefinition(
            key: 'stream',
            label: 'Stream',
            inputType: EducationFieldInputType.dropdown,
            options: streams,
            searchable: true,
          ),
          EducationFieldDefinition(
            key: 'board',
            label: 'Board',
            inputType: EducationFieldInputType.text,
          ),
          EducationFieldDefinition(
            key: 'score',
            label: 'Percentage / CGPA',
            inputType: EducationFieldInputType.numeric,
          ),
          EducationFieldDefinition(
            key: 'passedOutYear',
            label: 'Passed Out Year',
            inputType: EducationFieldInputType.year,
            searchable: true,
          ),
        ],
        EducationType.diploma: const <EducationFieldDefinition>[
          EducationFieldDefinition(
            key: 'collegeName',
            label: 'College Name',
            inputType: EducationFieldInputType.text,
          ),
          EducationFieldDefinition(
            key: 'diplomaCourse',
            label: 'Diploma Course',
            inputType: EducationFieldInputType.dropdown,
            options: diplomaCourses,
            searchable: true,
          ),
          EducationFieldDefinition(
            key: 'specialization',
            label: 'Specialization',
            inputType: EducationFieldInputType.text,
          ),
          EducationFieldDefinition(
            key: 'score',
            label: 'Percentage / CGPA',
            inputType: EducationFieldInputType.numeric,
          ),
          EducationFieldDefinition(
            key: 'passedOutYear',
            label: 'Passed Out Year',
            inputType: EducationFieldInputType.year,
            searchable: true,
          ),
        ],
        EducationType.iti: const <EducationFieldDefinition>[
          EducationFieldDefinition(
            key: 'instituteName',
            label: 'Institute Name',
            inputType: EducationFieldInputType.text,
          ),
          EducationFieldDefinition(
            key: 'tradeName',
            label: 'Trade Name',
            inputType: EducationFieldInputType.dropdown,
            options: itiTrades,
            searchable: true,
          ),
          EducationFieldDefinition(
            key: 'passedOutYear',
            label: 'Passed Out Year',
            inputType: EducationFieldInputType.year,
            searchable: true,
          ),
        ],
        EducationType.ugDegree: const <EducationFieldDefinition>[
          EducationFieldDefinition(
            key: 'degreeType',
            label: 'Degree Type',
            inputType: EducationFieldInputType.dropdown,
            options: ugDegreeTypes,
            searchable: true,
          ),
          EducationFieldDefinition(
            key: 'major',
            label: 'Major / Department',
            inputType: EducationFieldInputType.text,
          ),
          EducationFieldDefinition(
            key: 'collegeName',
            label: 'College Name',
            inputType: EducationFieldInputType.text,
          ),
          EducationFieldDefinition(
            key: 'universityName',
            label: 'University Name',
            inputType: EducationFieldInputType.text,
          ),
          EducationFieldDefinition(
            key: 'score',
            label: 'CGPA / Percentage',
            inputType: EducationFieldInputType.numeric,
          ),
          EducationFieldDefinition(
            key: 'passedOutYear',
            label: 'Passed Out Year',
            inputType: EducationFieldInputType.year,
            searchable: true,
          ),
        ],
        EducationType.pgDegree: const <EducationFieldDefinition>[
          EducationFieldDefinition(
            key: 'degreeType',
            label: 'Degree Type',
            inputType: EducationFieldInputType.dropdown,
            options: pgDegreeTypes,
            searchable: true,
          ),
          EducationFieldDefinition(
            key: 'major',
            label: 'Major / Specialization',
            inputType: EducationFieldInputType.text,
          ),
          EducationFieldDefinition(
            key: 'collegeName',
            label: 'College Name',
            inputType: EducationFieldInputType.text,
          ),
          EducationFieldDefinition(
            key: 'universityName',
            label: 'University Name',
            inputType: EducationFieldInputType.text,
          ),
          EducationFieldDefinition(
            key: 'score',
            label: 'CGPA / Percentage',
            inputType: EducationFieldInputType.numeric,
          ),
          EducationFieldDefinition(
            key: 'passedOutYear',
            label: 'Passed Out Year',
            inputType: EducationFieldInputType.year,
            searchable: true,
          ),
        ],
        EducationType.phd: const <EducationFieldDefinition>[
          EducationFieldDefinition(
            key: 'researchArea',
            label: 'Research Area',
            inputType: EducationFieldInputType.text,
          ),
          EducationFieldDefinition(
            key: 'universityName',
            label: 'University Name',
            inputType: EducationFieldInputType.text,
          ),
          EducationFieldDefinition(
            key: 'guideName',
            label: 'Guide Name',
            inputType: EducationFieldInputType.text,
          ),
          EducationFieldDefinition(
            key: 'passedOutYear',
            label: 'Passed Out Year',
            inputType: EducationFieldInputType.year,
            searchable: true,
          ),
        ],
        EducationType.other: const <EducationFieldDefinition>[
          EducationFieldDefinition(
            key: 'degreeType',
            label: 'Qualification Name',
            inputType: EducationFieldInputType.text,
          ),
          EducationFieldDefinition(
            key: 'major',
            label: 'Specialization / Focus',
            inputType: EducationFieldInputType.text,
          ),
          EducationFieldDefinition(
            key: 'collegeName',
            label: 'Institute Name',
            inputType: EducationFieldInputType.text,
          ),
          EducationFieldDefinition(
            key: 'score',
            label: 'CGPA / Percentage',
            inputType: EducationFieldInputType.numeric,
          ),
          EducationFieldDefinition(
            key: 'passedOutYear',
            label: 'Passed Out Year',
            inputType: EducationFieldInputType.year,
            searchable: true,
          ),
        ],
      };
}

class SkillCatalog {
  static const List<String> preferredJobTypesForSchool = <String>[
    'Full Time',
    'Part Time',
    'Daily Wages',
  ];

  static const Map<EducationType, List<String>> _baseSkillsByType =
      <EducationType, List<String>>{
        EducationType.sslc: <String>[
          'Communication',
          'Delivery',
          'Packing',
          'Helper',
          'Driving',
          'Data Entry',
          'Sales',
          'Cleaning',
          'Warehouse Work',
        ],
        EducationType.hsc: <String>[
          'Computer Basics',
          'Tally',
          'MS Office',
          'Customer Support',
          'Telecalling',
          'Sales Executive',
          'Receptionist',
          'Banking Support',
        ],
        EducationType.diploma: <String>[
          'AutoCAD',
          'CNC Machine',
          'SolidWorks',
          'Machine Maintenance',
          'Embedded Systems',
          'PCB Design',
          'IoT Basics',
          'Circuit Troubleshooting',
          'Flutter',
          'Java',
          'Python',
          'Web Development',
          'Firebase',
          'PLC',
          'SCADA',
          'Drafting',
        ],
        EducationType.iti: <String>[
          'Electrician',
          'Welder',
          'Fitter',
          'AC Technician',
          'Plumbing',
          'Motor Rewinding',
          'Preventive Maintenance',
          'Safety Standards',
        ],
        EducationType.ugDegree: <String>[
          'Flutter',
          'React',
          'Java',
          'Python',
          'AI/ML',
          'UI/UX',
          'Firebase',
          'SQL',
          'API Integration',
          'Cloud Computing',
          'Data Structures',
          'Problem Solving',
        ],
        EducationType.pgDegree: <String>[
          'System Design',
          'Architecture',
          'Data Engineering',
          'Advanced Analytics',
          'Leadership',
          'Stakeholder Management',
          'Product Strategy',
          'Research Methods',
        ],
        EducationType.phd: <String>[
          'Research Papers',
          'Teaching',
          'Data Analysis',
          'Publications',
          'Academic Experience',
          'Experimental Design',
        ],
        EducationType.other: <String>[
          'Communication',
          'Problem Solving',
          'Technical Documentation',
          'Team Collaboration',
        ],
      };

  static const Map<String, List<String>> _diplomaCourseSkills =
      <String, List<String>>{
        'mechanical': <String>[
          'AutoCAD',
          'CNC Machine',
          'SolidWorks',
          'Machine Maintenance',
          'GD&T',
          'Hydraulics',
        ],
        'ece': <String>[
          'Embedded Systems',
          'PCB Design',
          'IoT Basics',
          'Circuit Troubleshooting',
          'VLSI Basics',
          'Microcontrollers',
        ],
        'cse': <String>[
          'Flutter',
          'Java',
          'Python',
          'Web Development',
          'Firebase',
          'Database Design',
        ],
        'civil': <String>[
          'Site Supervision',
          'AutoCAD Civil',
          'Quantity Surveying',
          'Construction Planning',
        ],
        'electrical': <String>[
          'Power Systems',
          'Electrical Wiring',
          'PLC',
          'Panel Design',
        ],
      };

  static const Map<String, List<String>> _ugDegreeSkills =
      <String, List<String>>{
        'b.e': <String>[
          'Flutter',
          'React',
          'Java',
          'Python',
          'AI/ML',
          'Firebase',
          'SQL',
          'API Integration',
          'Cloud Computing',
          'DevOps',
        ],
        'b.tech': <String>[
          'Flutter',
          'React',
          'Java',
          'Python',
          'AI/ML',
          'UI/UX',
          'Firebase',
          'SQL',
          'API Integration',
          'Cloud Computing',
        ],
        'b.com': <String>[
          'GST',
          'Tally',
          'Accounting',
          'Excel',
          'Auditing',
          'Tax Filing',
          'Financial Reporting',
        ],
        'bba': <String>[
          'Marketing',
          'HR Management',
          'Sales',
          'Business Analytics',
          'Leadership',
          'Market Research',
        ],
        'b.sc': <String>[
          'Data Analysis',
          'Lab Technician',
          'Research',
          'Biotechnology',
          'Statistics',
          'Scientific Writing',
        ],
        'ba': <String>[
          'Content Writing',
          'Communication',
          'Client Handling',
          'Research',
        ],
        'bca': <String>[
          'Flutter',
          'Java',
          'Python',
          'Web Development',
          'SQL',
          'App Development',
        ],
      };

  static const Map<String, List<String>> _pgDegreeSkills =
      <String, List<String>>{
        'm.e': <String>[
          'Advanced Engineering Design',
          'Finite Element Analysis',
          'Simulation',
          'R&D',
        ],
        'm.tech': <String>[
          'System Design',
          'Cloud Architecture',
          'Data Engineering',
          'Machine Learning',
          'Cybersecurity',
        ],
        'mba': <String>[
          'Business Strategy',
          'HR Management',
          'Sales Leadership',
          'Business Analytics',
          'Financial Planning',
        ],
        'mca': <String>[
          'Full Stack Development',
          'Mobile App Development',
          'Cloud Computing',
          'DevOps',
          'Database Management',
        ],
        'm.sc': <String>[
          'Advanced Data Analysis',
          'Research Methods',
          'Lab Management',
          'Scientific Modeling',
        ],
        'ma': <String>[
          'Policy Research',
          'Academic Writing',
          'Content Strategy',
          'Teaching',
        ],
        'm.com': <String>[
          'Corporate Accounting',
          'Financial Analysis',
          'Taxation',
          'Auditing',
        ],
      };

  static List<String> skillsForEntries(List<EducationProfileEntry> entries) {
    final Set<String> values = <String>{};
    for (final EducationProfileEntry entry in entries) {
      values.addAll(_baseSkillsByType[entry.type] ?? <String>[]);
      if (entry.type == EducationType.diploma) {
        final String key = (entry.fields['diplomaCourse'] ?? '').toLowerCase();
        _diplomaCourseSkills.forEach((String token, List<String> skills) {
          if (key.contains(token)) {
            values.addAll(skills);
          }
        });
      }
      if (entry.type == EducationType.ugDegree) {
        final String key = (entry.fields['degreeType'] ?? '').toLowerCase();
        _ugDegreeSkills.forEach((String token, List<String> skills) {
          if (key.contains(token)) {
            values.addAll(skills);
          }
        });
      }
      if (entry.type == EducationType.pgDegree) {
        final String key = (entry.fields['degreeType'] ?? '').toLowerCase();
        _pgDegreeSkills.forEach((String token, List<String> skills) {
          if (key.contains(token)) {
            values.addAll(skills);
          }
        });
      }
      final String major = (entry.fields['major'] ?? '').toLowerCase();
      if (major.contains('ai') || major.contains('machine learning')) {
        values.addAll(<String>['Machine Learning', 'Deep Learning', 'MLOps']);
      }
      if (major.contains('data')) {
        values.addAll(<String>['Data Analysis', 'Power BI', 'SQL']);
      }
      if (major.contains('finance')) {
        values.addAll(<String>['Financial Modeling', 'Risk Analysis']);
      }
    }
    return values.toList()..sort();
  }

  static List<String> recommendedRoles({
    required List<EducationProfileEntry> entries,
    required List<String> selectedSkills,
  }) {
    final Set<String> roles = <String>{};
    final String skillBag = selectedSkills.join(' ').toLowerCase();
    final Set<EducationType> types = entries
        .map((EducationProfileEntry item) => item.type)
        .toSet();

    if (types.contains(EducationType.sslc)) {
      roles.addAll(<String>[
        'Delivery Associate',
        'Warehouse Helper',
        'Store Assistant',
      ]);
    }
    if (types.contains(EducationType.hsc)) {
      roles.addAll(<String>[
        'Customer Support Executive',
        'Telecaller',
        'Office Assistant',
      ]);
    }
    if (types.contains(EducationType.diploma)) {
      roles.addAll(<String>['Technician', 'Junior Engineer', 'CAD Designer']);
    }
    if (types.contains(EducationType.iti)) {
      roles.addAll(<String>[
        'Electrician',
        'Service Technician',
        'Maintenance Technician',
      ]);
    }
    if (types.contains(EducationType.ugDegree) ||
        types.contains(EducationType.pgDegree)) {
      roles.addAll(<String>[
        'Software Developer',
        'QA Engineer',
        'Business Analyst',
      ]);
    }
    if (types.contains(EducationType.phd)) {
      roles.addAll(<String>[
        'Research Scientist',
        'Assistant Professor',
        'Data Research Analyst',
      ]);
    }

    if (skillBag.contains('flutter') || skillBag.contains('firebase')) {
      roles.add('Flutter Developer');
    }
    if (skillBag.contains('react') || skillBag.contains('api')) {
      roles.add('Frontend Developer');
    }
    if (skillBag.contains('python') || skillBag.contains('data')) {
      roles.add('Data Analyst');
    }
    if (skillBag.contains('tally') || skillBag.contains('gst')) {
      roles.add('Accounts Executive');
    }
    if (skillBag.contains('marketing') || skillBag.contains('sales')) {
      roles.add('Sales Executive');
    }

    return roles.toList()..sort();
  }
}
