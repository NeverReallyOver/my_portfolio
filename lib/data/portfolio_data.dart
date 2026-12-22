/// All site copy lives here. Every figure is backed by commits, PRs or the
/// Play Store listing (last checked 22 December 2026); keep it that way when
/// editing.
library;

class Profile {
  static const name = 'Janakiraman Velayutham';
  static const shortName = 'Janakiraman V';

  static const email = 'vjanakiraman03@gmail.com';
  static const phone = '+91 74010 33915';
  static const githubUrl = 'https://github.com/NeverReallyOver';
  static const linkedinUrl =
      'https://www.linkedin.com/in/janakiraman-velayutham-6507bb208';
  static const resumePath = 'Janakiraman_Velayutham_Resume.pdf';
}

class HeroCopy {
  static const headline = 'I build apps people use every day.';
  static const intro =
      'I’m Janakiraman, a Flutter developer in Chennai. I design and build apps for '
      'Android, iOS and the web, from support desks to drone bookings.';
}

/// The full-screen sentence after the hero. True marks the parts to pick out.
class Statement {
  static const parts = [
    ('For almost two years I’ve helped build an app with', false),
    ('10,000+ downloads.', true),
    ('I’ve merged', false),
    ('130 pull requests,', true),
    ('shipped', false),
    ('13 releases in a row', true),
    ('and cut stutters by', false),
    ('96% on a cheap phone.', true),
  ];
}

/// The four apps on the scrolling phone.
class Apps {
  static const title = 'Four apps, four different jobs';
  static const intro =
      'A support desk, a call tracker, drone bookings and an investing app. The phone '
      'below works, so try it.';
  static const note = 'Rebuilt for this page with sample data.';

  /// Title, story and tools, in the order of [AppScreen].
  static const all = [
    (
      'Helpdesk',
      'Tickets, tasks, a knowledge base and reports for a support team. I’m the sole '
          'developer: 42,000 lines of Dart, more than 380 automated tests, and updates '
          'shipped over the air.',
      'Flutter, Riverpod, Dio, FCM, Shorebird'
    ),
    (
      'Call tracker',
      'Logs a sales team’s work calls and matches each one to its recording. Native '
          'Kotlin services keep it syncing after the phone restarts. It matched 35 of 35 '
          'calls in testing.',
      'Flutter, Kotlin, WorkManager, Drift'
    ),
    (
      'Drone booking',
      'A freelance app for booking spraying and survey drones and buying drone '
          'equipment. Phone OTP login, location-based booking and Razorpay payments.',
      'Flutter, Riverpod, Google Maps, Firebase'
    ),
    (
      'Mynt',
      'Zebu’s investing app, with more than 10,000 downloads. I work on it in a team of '
          'ten. Prices stream in, and the list repaints once per batch to stay smooth.',
      'Flutter, WebSockets, Riverpod'
    ),
  ];
}

class Mynt {
  static const title = 'Inside Mynt';
  static const summary =
      'My full-time work: stocks, mutual funds, IPOs and bonds in one 440,000-line '
      'Flutter codebase. I’m the main author of 130 merged pull requests, the most on '
      'the team as of December 2026.';
  static const playUrl =
      'https://play.google.com/store/apps/details?id=com.mynt.trading_app_zebu';
  static const webUrl = 'https://myntweb.web.app/';

  static const more = [
    (
      'Payments',
      'About 20 order and payment actions guarded against double taps.'
    ),
    (
      'Accounts',
      'Profile updates with eSign, DigiLocker and nominees, plus in-app support tickets '
          'with attachments.'
    ),
    (
      'Live data',
      'Each screen owns its own WebSocket subscriptions, and updates are batched every '
          '150 ms.'
    ),
    ('Web', 'A desktop layout in Flutter Web, from the same codebase.'),
    (
      'Security',
      'Tokens in Android Keystore and iOS Keychain, SHA-256 certificate pinning, '
          'and secrets redacted from logs.'
    ),
    (
      'Releases',
      'Prepared and submitted 13 releases in a row, v1.0.64 to v1.0.89, to Google '
          'Play and the App Store.'
    ),
  ];
}

class Stutter {
  static const before = 1378;
  static const after = 59;
  static const title = '1,378 stutters, cut to 59';
  static const count = 'frames that stuttered in one session';
  static const detailTitle = 'How I made it smooth';
  static const intro =
      'Apps have to stay smooth on cheap phones too. I scripted a 24-step session in Mynt on '
      'a Galaxy A04e, recorded every frame, and fixed what made it stutter.';
  static const legend = 'Each dot is one frame that took longer than 50 ms.';
  static const hint = 'Scroll to apply the fixes.';
  static const note =
      'Profile builds on a Galaxy A04e, same 24-step session, median of two runs. '
      'The fixes were merged in October 2026.';

  static const measures = [
    ('Median screen load', '1.19 s', '0.41 s'),
    ('Portfolio screen load', '4.8 s', '1.5 s'),
    ('Orders screen load', '3.3 s', '0.4 s'),
    ('Peak memory', '535 MB', '477 MB'),
  ];

  static const fixes = [
    'Moved heavy parsing off the main thread, into background isolates.',
    'Batched live updates every 150 ms, and stopped them in the background.',
    'Stopped totals from recalculating on every single update.',
    'Fixed more than 400 places that rebuilt widgets for no reason.',
  ];
}

class Project {
  const Project(this.title, this.kind, this.body, this.stack,
      [this.url, this.image]);

  final String title;
  final String kind;
  final String body;
  final String stack;
  final String? url;

  /// A real screenshot, opened from the row.
  final String? image;
}

const moreProjects = [
  Project(
    'eKYC account opening',
    'Zebu',
    'Screens that take a customer from sign-up to an open account: OTP, PAN, nominee '
        'and UPI bank verification.',
    'Flutter, Riverpod, GetIt',
  ),
  Project(
    'Business Software Factory',
    'Personal',
    'A SaaS starter with authentication, roles, invites, audit logging and row-level '
        'security on Postgres.',
    'Next.js, TypeScript, Supabase',
    'https://github.com/NeverReallyOver/business-software-factory',
  ),
  Project(
    'Data terminal',
    'Personal',
    'A dense desktop app for Windows and the web, on a Python backend that records live '
        'data and replays any day of it. About 890 automated tests.',
    'Flutter, Python, FastAPI, WebSockets',
    null,
    'assets/work/terminal.webp',
  ),
  Project(
    'Crypto Research',
    'Personal',
    'Market charts, a watchlist and stats, behind a caching API that keeps the data key '
        'off the device.',
    'Flutter, Node.js, TypeScript',
    'https://github.com/NeverReallyOver/crypto-research',
  ),
  Project(
    'Flutter App Starter',
    'Open source',
    'A template with Firebase sign-in, Riverpod auth state, AdMob and light and dark '
        'themes.',
    'Flutter, Firebase, Riverpod',
    'https://github.com/NeverReallyOver/flutter_app_starter',
  ),
  Project(
    'This site',
    'Personal',
    'One Flutter app, compiled to WebAssembly. The phones, the dots and the '
        'road are all live widgets.',
    'Flutter Web, Firebase Hosting',
    'https://github.com/NeverReallyOver/my_portfolio',
  ),
];

/// [need] must match one of the options in the project form.
class Offer {
  const Offer(this.title, this.body, this.proof, this.need);
  final String title;
  final String body;
  final String proof;
  final String need;
}

class Freelance {
  static const title = 'Need an app built, or a slow one fixed?';
  static const intro =
      'I take on a small number of freelance projects alongside my full-time work. '
      'One codebase, shipped to Android, iOS and the web.';

  static const offers = [
    Offer(
      'Build a new app',
      'Booking, payments, maps, logins and push notifications, built and released to '
          'the stores.',
      'Done before: a drone-services booking app with Razorpay and Google Maps.',
      'A new app',
    ),
    Offer(
      'Add real-time data',
      'Live dashboards, tracking, prices and notifications that stay correct under load.',
      'My daily work on Mynt, an app with 10,000+ downloads.',
      'Real-time or fintech',
    ),
    Offer(
      'Make a slow app fast',
      'Profiling on real low-end phones, then fixing stutter, slow screens, startup time '
          'and memory.',
      'Cut stutters by 96% on a low-end phone in a 440,000-line app.',
      'Speed up an app',
    ),
  ];
}

/// The drifting band above the services.
const toolbox = [
  ['Flutter', 'Kotlin', 'WebSockets', 'Riverpod', 'Firebase'],
  ['Android', 'iOS', 'Web', 'Windows', 'Play Store', 'App Store'],
];

class TimelineEntry {
  const TimelineEntry(this.when, this.title, this.place, this.note);
  final String when;
  final String title;
  final String place;
  final String note;
}

class Experience {
  static const title = 'From IT support to app developer';
  static const intro =
      'I moved into app development in 2024. Since then I’ve shipped features, chased '
      'stutter on cheap phones and run releases for an app with 10,000+ downloads.';

  static const timeline = [
    TimelineEntry(
        'Feb 2025 to now',
        'Flutter Developer',
        'Zebu Share and Wealth Managements',
        'Mynt on mobile and web, the helpdesk and call tracker apps, and eKYC screens.'),
    TimelineEntry('Aug 2024 to Jan 2025', 'Full-time Flutter and Dart study',
        'Self-directed', 'Switched from IT support to app development.'),
    TimelineEntry('Jul 2024', 'Java Full Stack Development course',
        'Pumo Technovation, Chennai', ''),
    TimelineEntry(
        'Aug 2023 to Jul 2024',
        'Admin Executive, IT and Network',
        'Capricorn Food Products India',
        'Systems, LAN and Windows Server administration.'),
    TimelineEntry('2022', 'B.E. Computer Science and Engineering',
        'ARM College of Engineering and Technology', ''),
  ];

  static const skills = [
    (
      'Flutter',
      'Dart, Riverpod, Provider, GetIt, go_router, isolates, Flutter Web'
    ),
    (
      'Mobile platforms',
      'Android, iOS, Kotlin services, WorkManager, Play Console, App Store Connect, '
          'Shorebird'
    ),
    (
      'Data and services',
      'REST APIs, WebSockets, Dio, Firebase, secure storage, Drift and SQLite'
    ),
    ('Also', 'Python, TypeScript, Next.js, Supabase, Node.js, Git'),
  ];
}

class ContactCopy {
  static const title = 'Hiring, or building an app?';
  static const hiring =
      'I’m open to Flutter roles in Chennai, Bangalore, Dubai and Ireland, with 30 '
      'days’ notice.';
  static const freelance =
      'Tell me what you’re building in a few lines and I’ll reply by email.';
}
