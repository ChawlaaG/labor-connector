import 'package:drift/drift.dart';

class Companies extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get role => text()();
  RealColumn get wage => real()();
  TextColumn get location => text()();
  TextColumn get hours => text()();
  TextColumn get description => text().nullable()();
}

class Workers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get phone => text()();
  TextColumn get skill => text()();
  IntColumn get assignedCompanyId => integer().nullable().references(Companies, #id)();
  RealColumn get wageOverride => real().nullable()();
}

class Attendance extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get workerId => integer().references(Workers, #id)();
  DateTimeColumn get date => dateTime()();
  TextColumn get status => text()(); // Present, Absent
  RealColumn get hoursWorked => real().withDefault(const Constant(8.0))();
}

class Advances extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get workerId => integer().references(Workers, #id)();
  RealColumn get amount => real()();
  DateTimeColumn get date => dateTime()();
  TextColumn get reason => text().nullable()();
}
