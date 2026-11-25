class TimetableTrack {
  final String id;
  final String level;
  final String name;
  final List<List<String>> days;

  const TimetableTrack({
    required this.id,
    required this.level,
    required this.name,
    required this.days,
  });
}

const List<String> kTimetableDayNames = [
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];

const List<String> kTimetableSessionTimes = [
  '08:30 - 10:30',
  '11:00 - 13:00',
  '14:00 - 16:30',
];

const Map<String, List<String>> kTimetableDepartments = {
  'School of Engineering and Technology': [
    '2.1',
    '2.2',
    '2.3',
    '2.4',
    '1.1',
    '1.2',
    '1.3',
    '1.4',
  ],
  'School of Business and Management': ['2.5', '2.6', '2.7', '2.8'],
  'Certification Programs': ['3.1', '3.2', '3.3', '3.4'],
};

const Map<String, String> kTimetableLecturersByTitle = {
  // ND Computer Engineering
  'Computer Architecture': 'Miss Rayan',
  'Maths & Algebra': 'Mr Fabrics',
  'Logic Systems Architecture': 'Mr Olouge',
  'Algorithms Core Concepts': 'Mr Fabrics',
  'Basic Telecoms Fundamentals': 'Mr Olouge',
  'Operating Systems Theory': 'Mr Fabrics',
  'Electrical Principles': 'Mr Steadfast',
  'Professional English Style': 'Miss Rolantine & Miss Rayan',
  'Civics & Moral Ethics': 'Miss Rolantine',
  'Lab: OS Deployment Linux': 'Mr Olouge',

  // Certification - Web and Mobile Development
  'Asynchronous JavaScript Engine': 'Mr Fabrics',
  'UI/UX Engineering Principles': 'Mr Fabrics & Miss Rayan',
  'REST API Development Models': 'Mr Steadfast',
  'App Store Compliance Frameworks': 'Mr Steadfast',
  'Cross-Platform Framework Rules': 'Mr Steadfast',
  'Git Repository Management': 'Mr Fabrics',
  'Database Normalization Tech': 'Mr Fabrics',
  'Cloud Deployment Paradigms': 'Mr Steadfast',
  'Mobile Performance Analytics': 'Mr Fabrics',
  'Data Structures & Algorithms': 'Dr. Paul F. Tiku',
  'Computer Architecture & Assembly': 'Dr. Marie Ngu',
  'Object-Oriented Programming (Java)': 'Engr. Divine Mbella',
  'Technical Communication & French': 'Mme. Clarisse Eyenga',
  'Advanced Calculus & Real Analysis': 'Prof. Fonkeng Joseph',
  'Database Management Systems (SQL)': 'Dr. Jean-Pierre Ndongo',
  'Data Structures Lab Session': 'Dr. Paul F. Tiku',
  'OOP Java Coding Lab': 'Engr. Divine Mbella',
  'Digital Logic Tutorial': 'Dr. Marie Ngu',
  'Calculus Problem Session': 'Prof. Fonkeng Joseph',
};

const Map<String, int> kTimetableCreditsByTitle = {
  // HND Software Engineering
  'Object-Oriented Programming (Java, C++, C#)': 6,
  'Web Application Development (Full Stack Architecture)': 6,
  'Database Management Systems (SQL, NoSQL, Administration)': 5,
  'Data Structures and Software Design Patterns': 4,
  'Software Engineering Project Management & Agile Methods': 4,
  'Operating Systems Administration (Linux/Windows Server)': 3,
  'Professional Internship & Applied Capstone Thesis': 2,

  // HND Web and Graphics Design
  'Vector & Layout UI Design (Adobe Illustrator, InDesign)': 6,
  'Digital Image Processing & Compositing (Adobe Photoshop)': 6,
  'Front-End Web Development (HTML5, CSS3, JavaScript Frameworks)': 5,
  'User Experience & User Interface (UI/UX) Prototyping': 5,
  'Video Production & Motion Graphics (After Effects, Premiere)': 4,
  'Content Management Systems (WordPress, E-commerce Platforms)': 4,

  // HND Digital Marketing and E-Commerce
  'Search Engine Optimization (SEO) & Content Strategy': 6,
  'Social Media Marketing & Brand Community Management': 5,
  'E-Commerce Platform Deployment & Operations Management': 6,
  'Digital Advertising & Pay-Per-Click (PPC) Management': 5,
  'Web Analytics & Digital Consumer Behavior Tracking': 4,
  'Business Law, GDPR Compliance, and Cyber Law': 4,

  // HND Network and Maintenance
  'Routing and Switching Infrastructure (Cisco CCNA Framework)': 6,
  'Computer Hardware Troubleshooting, Diagnostics & Maintenance': 6,
  'Network Operating Systems (Linux, Active Directory Administration)': 5,
  'Network Security Architecture, Firewalls & Cryptography': 5,
  'Wireless Networks and Advanced Telecommunications': 4,
  'IT Infrastructure Management & Helpdesk Operations': 4,

  // HND Accounting
  'Advanced Financial Accounting & Reporting Standards': 6,
  'Cost Accounting & Enterprise Management Analytics': 6,
  'Corporate Taxation, Fiscal Law & Regional Compliance': 5,
  'Computerized Accounting Packages (Sage SA, QuickBooks)': 5,
  'Corporate Finance, Valuation & Capital Budgeting': 4,
  'Auditing Standards & Internal Control Procedures': 4,

  // HND Management
  'Strategic Management & Corporate Policy Planning': 6,
  'Operations, Logistics & Supply Chain Management': 5,
  'Project Management Tools, Planning & Evaluation': 6,
  'Business Law, Corporate Governance & Labor Code': 5,
  'Financial Management & Corporate Budgetary Control': 4,
  'Organizational Behavior & Corporate Communications': 4,

  // HND Marketing
  'Strategic Marketing, Brand Management & Market Launch': 6,
  'Sales Force Management, Negotiation & Distribution Channels': 6,
  'Consumer Psychology & Market Research Methodologies': 5,
  'International Marketing, Export Logistics & Trade Realities': 5,
  'Advertising, Public Relations & Corporate Communication': 4,
  'Customer Relationship Management (CRM) Systems & Data': 4,

  // HND Human Resource Management
  'Strategic Talent Acquisition, Recruitment & Staffing': 6,
  'Compensation, Benefits & Payroll Administration Systems': 6,
  'Labor Law, Industrial Relations & Collective Bargaining': 5,
  'Performance Management Systems & Employee Development': 5,
  'HR Information Systems (HRIS) & Administrative Automation': 4,
  'Occupational Health, Safety & Workplace Well-being': 4,
};

List<String> timetableCourseTitles(
  TimetableTrack track, {
  bool includePracticals = true,
}) {
  final titles = <String>[];
  for (final day in track.days) {
    for (var slot = 0; slot < day.length; slot++) {
      if (!includePracticals && slot == 2) continue;
      final title = day[slot];
      if (!titles.contains(title)) titles.add(title);
    }
  }
  return titles;
}

String timetableCourseCode(String title, int number) {
  final letters = title.replaceAll(RegExp(r'[^A-Za-z]'), '').toUpperCase();
  final prefix = letters.length >= 3
      ? letters.substring(0, 3)
      : letters.padRight(3, 'X');
  return '$prefix$number';
}

Map<String, String> timetableCourseCodes(
  TimetableTrack track, {
  int firstCodeNumber = 201,
}) {
  final titles = timetableCourseTitles(track);
  return {
    for (var i = 0; i < titles.length; i++)
      titles[i]: timetableCourseCode(titles[i], firstCodeNumber + i),
  };
}

const List<TimetableTrack> kTimetableTracks = [
  TimetableTrack(
    id: '1.1',
    level: 'ND',
    name: 'Computer Engineering',
    days: [
      ['Computer Architecture', 'Maths & Algebra', 'Lab: Hardware Disassembly'],
      [
        'Basic Telecoms Fundamentals',
        'Algorithms Core Concepts',
        'Lab: LAN Routing Setup',
      ],
      [
        'Logic Systems Architecture',
        'Technical French Syntax',
        'Lab: OS Deployment Linux',
      ],
      [
        'Electrical Principles',
        'Professional English Style',
        'Lab: Algorithmic Practice',
      ],
      [
        'Operating Systems Theory',
        'Civics & Moral Ethics',
        'Practical: System Diagnostics',
      ],
    ],
  ),
  TimetableTrack(
    id: '1.2',
    level: 'ND',
    name: 'Graphic Design and Printing',
    days: [
      [
        'Visual Design Principles',
        'Business Law & Copyright',
        'Studio: Photoshop Layouts',
      ],
      [
        'Color Theory Principles',
        'Corporate Branding Ideas',
        'Studio: Illustrator Vectoring',
      ],
      [
        'History of Printing Tech',
        'Technical French Syntax',
        'Studio: InDesign Formats',
      ],
      [
        'Typography & Font Rules',
        'Professional English Style',
        'Studio: Pre-Press CMYK Setup',
      ],
      [
        'Vector Illustration Logic',
        'Entrepreneurship Skills',
        'Studio: Portfolio Assembly',
      ],
    ],
  ),
  TimetableTrack(
    id: '1.3',
    level: 'ND',
    name: 'Office Automation Secretary',
    days: [
      [
        'Secretarial Procedures',
        'Bilingual Text Formatting',
        'Lab: Advanced MS Word',
      ],
      [
        'Business Communication',
        'Basic Accounting Principles',
        'Lab: High-Speed Typing Drill',
      ],
      [
        'Record Systems Frameworks',
        'Technical French Syntax',
        'Lab: Excel Spreadsheet Rules',
      ],
      [
        'Public Relations Logic',
        'Professional English Style',
        'Lab: Access Databases',
      ],
      [
        'Office Environment Admin',
        'Civics & Moral Ethics',
        'Lab: Document Archiving Sync',
      ],
    ],
  ),
  TimetableTrack(
    id: '1.4',
    level: 'ND',
    name: 'Computerized Accounting',
    days: [
      [
        'Financial Account Framework',
        'Mathematics for Finance',
        'Lab: Sage 50 Entry System',
      ],
      [
        'Cost Accounting Concepts',
        'Applied Economic Models',
        'Lab: QuickBooks Modules',
      ],
      [
        'OHADA Accounting Codes',
        'Technical French Syntax',
        'Lab: Corporate Payroll Excel',
      ],
      [
        'Corporate Fiscal Policies',
        'Professional English Style',
        'Lab: Tax Return Generation',
      ],
      [
        'Commercial Law Rules',
        'Entrepreneurship Core',
        'Practical: Mock Financial Audit',
      ],
    ],
  ),
  TimetableTrack(
    id: '2.1',
    level: 'HND',
    name: 'Software Engineering',
    days: [
      [
        'Object-Oriented Programming (Java, C++, C#)',
        'Web Application Development (Full Stack Architecture)',
      ],
      [
        'Database Management Systems (SQL, NoSQL, Administration)',
        'Data Structures and Software Design Patterns',
      ],
      ['Software Engineering Project Management & Agile Methods'],
      ['Operating Systems Administration (Linux/Windows Server)'],
      ['Professional Internship & Applied Capstone Thesis'],
    ],
  ),
  TimetableTrack(
    id: '2.2',
    level: 'HND',
    name: 'Web and Graphics Design',
    days: [
      [
        'Vector & Layout UI Design (Adobe Illustrator, InDesign)',
        'Digital Image Processing & Compositing (Adobe Photoshop)',
      ],
      [
        'Front-End Web Development (HTML5, CSS3, JavaScript Frameworks)',
        'User Experience & User Interface (UI/UX) Prototyping',
      ],
      ['Video Production & Motion Graphics (After Effects, Premiere)'],
      ['Content Management Systems (WordPress, E-commerce Platforms)'],
      ['Professional Internship & Applied Capstone Thesis'],
    ],
  ),
  TimetableTrack(
    id: '2.3',
    level: 'HND',
    name: 'Digital Marketing and E-Commerce',
    days: [
      [
        'Search Engine Optimization (SEO) & Content Strategy',
        'Social Media Marketing & Brand Community Management',
      ],
      [
        'E-Commerce Platform Deployment & Operations Management',
        'Digital Advertising & Pay-Per-Click (PPC) Management',
      ],
      ['Web Analytics & Digital Consumer Behavior Tracking'],
      ['Business Law, GDPR Compliance, and Cyber Law'],
      ['Professional Internship & Applied Capstone Thesis'],
    ],
  ),
  TimetableTrack(
    id: '2.4',
    level: 'HND',
    name: 'Network and Maintenance',
    days: [
      [
        'Routing and Switching Infrastructure (Cisco CCNA Framework)',
        'Computer Hardware Troubleshooting, Diagnostics & Maintenance',
      ],
      [
        'Network Operating Systems (Linux, Active Directory Administration)',
        'Network Security Architecture, Firewalls & Cryptography',
      ],
      ['Wireless Networks and Advanced Telecommunications'],
      ['IT Infrastructure Management & Helpdesk Operations'],
      ['Professional Internship & Applied Capstone Thesis'],
    ],
  ),
  TimetableTrack(
    id: '2.5',
    level: 'HND',
    name: 'Accounting',
    days: [
      [
        'Advanced Financial Accounting & Reporting Standards',
        'Cost Accounting & Enterprise Management Analytics',
      ],
      [
        'Corporate Taxation, Fiscal Law & Regional Compliance',
        'Computerized Accounting Packages (Sage SA, QuickBooks)',
      ],
      ['Corporate Finance, Valuation & Capital Budgeting'],
      ['Auditing Standards & Internal Control Procedures'],
      ['Professional Internship & Applied Capstone Thesis'],
    ],
  ),
  TimetableTrack(
    id: '2.6',
    level: 'HND',
    name: 'Management',
    days: [
      [
        'Strategic Management & Corporate Policy Planning',
        'Operations, Logistics & Supply Chain Management',
      ],
      [
        'Project Management Tools, Planning & Evaluation',
        'Business Law, Corporate Governance & Labor Code',
      ],
      ['Financial Management & Corporate Budgetary Control'],
      ['Organizational Behavior & Corporate Communications'],
      ['Professional Internship & Applied Capstone Thesis'],
    ],
  ),
  TimetableTrack(
    id: '2.7',
    level: 'HND',
    name: 'Marketing',
    days: [
      [
        'Strategic Marketing, Brand Management & Market Launch',
        'Sales Force Management, Negotiation & Distribution Channels',
      ],
      [
        'Consumer Psychology & Market Research Methodologies',
        'International Marketing, Export Logistics & Trade Realities',
      ],
      ['Advertising, Public Relations & Corporate Communication'],
      ['Customer Relationship Management (CRM) Systems & Data'],
      ['Professional Internship & Applied Capstone Thesis'],
    ],
  ),
  TimetableTrack(
    id: '2.8',
    level: 'HND',
    name: 'Human Resource Management',
    days: [
      [
        'Strategic Talent Acquisition, Recruitment & Staffing',
        'Compensation, Benefits & Payroll Administration Systems',
      ],
      [
        'Labor Law, Industrial Relations & Collective Bargaining',
        'Performance Management Systems & Employee Development',
      ],
      ['HR Information Systems (HRIS) & Administrative Automation'],
      ['Occupational Health, Safety & Workplace Well-being'],
      ['Professional Internship & Applied Capstone Thesis'],
    ],
  ),
  TimetableTrack(
    id: '3.1',
    level: 'Certification',
    name: 'Data Science',
    days: [
      [
        'Python Foundations',
        'Cloud Data Pipeline Architecture',
        'Bootcamp: Jupyter / Pandas Engine',
      ],
      [
        'Core Mathematical Statistics',
        'Algorithmic Efficiency Analysis',
        'Bootcamp: Scikit-Learn Systems',
      ],
      [
        'Data Cleansing Methodologies',
        'Data Ethics Rules',
        'Bootcamp: Tableau Visual Matrix',
      ],
      [
        'Machine Learning Paradigms',
        'Global Industry Case Studies',
        'Bootcamp: AWS SageMaker Models',
      ],
      [
        'Neural Networks Principles',
        'Technical Mock Examinations',
        'Bootcamp: Live Sandbox Hackathon',
      ],
    ],
  ),
  TimetableTrack(
    id: '3.2',
    level: 'Certification',
    name: 'DevOps Engineering',
    days: [
      [
        'Linux System Administration',
        'Cloud Service Management (AWS)',
        'Bootcamp: Bash / Git Pipelines',
      ],
      [
        'CI/CD Pipeline Configurations',
        'Configuration Script Logic',
        'Bootcamp: Jenkins Automation',
      ],
      [
        'Containerization Architectural Logic',
        'Systems Automation Strategy',
        'Bootcamp: Docker Engine Builds',
      ],
      [
        'Infrastructure as Code Scripts',
        'Production Incident Assessment',
        'Bootcamp: Kubernetes Cluster CKA',
      ],
      [
        'Microservices Design Models',
        'Technical Mock Examinations',
        'Bootcamp: Terraform Deployment',
      ],
    ],
  ),
  TimetableTrack(
    id: '3.3',
    level: 'Certification',
    name: 'Web and Mobile Development',
    days: [
      [
        'Asynchronous JavaScript Engine',
        'UI/UX Engineering Principles',
        'Bootcamp: Advanced React Frontend',
      ],
      [
        'REST API Development Models',
        'App Store Compliance Frameworks',
        'Bootcamp: Node.js Express APIs',
      ],
      [
        'Cross-Platform Framework Rules',
        'Git Repository Management',
        'Bootcamp: Flutter Mobile Projects',
      ],
      [
        'Database Normalization Tech',
        'Cloud Deployment Paradigms',
        'Bootcamp: Database Cloud Integrations',
      ],
      [
        'Mobile Performance Analytics',
        'Technical Mock Examinations',
        'Bootcamp: App Store Live Deployment',
      ],
    ],
  ),
  TimetableTrack(
    id: '3.4',
    level: 'Certification',
    name: 'Cyber Security',
    days: [
      [
        'Network Threat Architectures',
        'Corporate Security Governance',
        'Bootcamp: Wireshark Network Sniffing',
      ],
      [
        'Cryptographic System Schemes',
        'Risk Mitigation Assessments',
        'Bootcamp: Metasploit Vulnerabilities',
      ],
      [
        'Identity Access Rules (IAM)',
        'Compliance Framework Controls',
        'Bootcamp: SIEM Log Implementations',
      ],
      [
        'Vulnerability Analysis Basics',
        'Ethical Hacking Methodologies',
        'Bootcamp: Defensive Firewalls',
      ],
      [
        'Incident Response Strategies',
        'Technical Mock Examinations',
        'Bootcamp: Capture-The-Flag (CTF) Drills',
      ],
    ],
  ),
];
