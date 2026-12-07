class AppConstants {
  AppConstants._();

  static const String appName = 'PG App';
  static const String fcmAllUsersTopic = 'all_users';

  static const String roleUser = 'user';
  static const String roleOwner = 'owner';

  static const List<String> userGenders = ['Male', 'Female', 'Other'];
  static const List<String> pgGenders = ['Boys', 'Girls', 'Unisex'];
  static const List<String> occupations = ['Studying', 'Employee'];
  static const List<String> sharingOptions = [
    '1 Sharing',
    '2 Sharing',
    '3 Sharing',
    '4 Sharing',
    '5+ Sharing',
  ];

  static const List<String> defaultFeatures = [
    'WiFi',
    'Washing Machine',
    'Parking',
    'CCTV',
    'Power Backup',
    'Hot Water',
    'Housekeeping',
    'Study Table',
    'Refrigerator',
    'Gym',
  ];

  static const List<String> popularLocations = [
    'Pallavaram, Chennai',
    'Velachery, Chennai',
    'T. Nagar, Chennai',
    'Adyar, Chennai',
    'Maduravoyal, Chennai',
    'Anna Nagar, Chennai',
    'Koramangala, Bengaluru',
    'BTM Layout, Bengaluru',
    'Madhapur, Hyderabad',
    'Pune, Maharashtra',
  ];

  static const List<Map<String, String>> motivationalQuotes = [
    {
      'quote': 'Success is the sum of small efforts, repeated day in and day out.',
      'author': 'Robert Collier',
    },
    {
      'quote': 'Every great achievement begins with the decision to try.',
      'author': 'Gail Devers',
    },
    {
      'quote': 'Believe you can and you are halfway there.',
      'author': 'Theodore Roosevelt',
    },
    {
      'quote': 'The secret of getting ahead is getting started.',
      'author': 'Mark Twain',
    },
    {
      'quote': 'Do something today that your future self will thank you for.',
      'author': 'Sean Patrick Flanery',
    },
    {
      'quote': 'Quality means doing it right when no one is looking.',
      'author': 'Henry Ford',
    },
    {
      'quote': 'Dream big, start small, act now.',
      'author': 'Robin Sharma',
    },
    {
      'quote': 'Hard work beats talent when talent does not work hard.',
      'author': 'Tim Notke',
    },
    {
      'quote': 'Your only limit is your mind.',
      'author': 'Anonymous',
    },
    {
      'quote': 'Small steps in the right direction can turn out to be the biggest step of your life.',
      'author': 'Naeem Callaway',
    },
    {
      'quote': 'Stay hungry, stay foolish, and keep building.',
      'author': 'Steve Jobs',
    },
    {
      'quote': 'Discipline is choosing between what you want now and what you want most.',
      'author': 'Abraham Lincoln',
    },
    {
      'quote': 'Great things never come from comfort zones.',
      'author': 'Neil Strauss',
    },
    {
      'quote': 'Consistency turns average into excellence.',
      'author': 'Anonymous',
    },
    {
      'quote': 'Focus on progress, not perfection.',
      'author': 'Bill Phillips',
    },
    {
      'quote': 'A comfortable home fuels an unstoppable mind.',
      'author': 'PG App Daily',
    },
  ];

  // Android Home Screen Widget identifiers
  static const String androidWidgetName = 'PGHomeWidgetProvider';
  static const String iOSWidgetName = 'PGHomeWidget';
}
