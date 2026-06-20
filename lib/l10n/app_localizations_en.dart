// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Labor Connector';

  @override
  String get worker => 'Worker';

  @override
  String get contractor => 'Contractor';

  @override
  String get loginAs => 'Login As';

  @override
  String get findJobs => 'Find Jobs';

  @override
  String get postJobs => 'Post Jobs';

  @override
  String get apply => 'I want this job';

  @override
  String get dailyWage => 'Daily Wage';

  @override
  String get location => 'Location';

  @override
  String get hours => 'Hours';

  @override
  String get description => 'Description';

  @override
  String get hourlyWage => 'Hourly Wage';

  @override
  String get noJobsFound => 'No jobs found';
}
