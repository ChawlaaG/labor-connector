import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Companies, Workers, Attendance, Advances])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2; // Bump version for migration

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.createTable(advances);
        }
      },
    );
  }

  // Companies CRUD
  Future<List<Company>> getAllCompanies() => select(companies).get();
  Future<int> insertCompany(CompaniesCompanion entry) => into(companies).insert(entry);
  Future<bool> updateCompany(CompaniesCompanion entry) => update(companies).replace(entry);
  Future<int> deleteCompany(int id) => (delete(companies)..where((tbl) => tbl.id.equals(id))).go();

  // Workers CRUD
  Future<List<Worker>> getAllWorkers() => select(workers).get();
  Future<int> insertWorker(WorkersCompanion entry) => into(workers).insert(entry);
  Future<bool> updateWorker(WorkersCompanion entry) => update(workers).replace(entry);
  Future<int> deleteWorker(int id) => (delete(workers)..where((tbl) => tbl.id.equals(id))).go();
  
  // Attendance CRUD
  Future<List<AttendanceData>> getAttendanceForWorker(int workerId) => 
      (select(attendance)..where((tbl) => tbl.workerId.equals(workerId))).get();
  Future<int> insertAttendance(AttendanceCompanion entry) => into(attendance).insert(entry);

  // Advances CRUD
  Future<List<Advance>> getAdvancesForWorker(int workerId) => 
      (select(advances)..where((tbl) => tbl.workerId.equals(workerId))).get();
  Future<int> insertAdvance(AdvancesCompanion entry) => into(advances).insert(entry);
  Future<int> deleteAdvance(int id) => (delete(advances)..where((tbl) => tbl.id.equals(id))).go();

  // Analytics Helpers
  Future<int> getWorkerCount() async {
    final result = await select(workers).get();
    return result.length;
  }

  Future<int> getTodayAttendanceCount() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    
    final result = await (select(attendance)..where((tbl) => 
      tbl.date.isBetweenValues(startOfDay, endOfDay) & tbl.status.equals('Present'))).get();
    return result.length;
  }

  Future<double> getEstimatedMonthlyLiability() async {
    final allWorkers = await select(workers).get();
    double totalDailyWage = 0;
    for (var w in allWorkers) {
      totalDailyWage += (w.wageOverride ?? 500.0);
    }
    return totalDailyWage * 30; // 30 Days estimate
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'db.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
