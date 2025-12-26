import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart';

class UserProfiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get quitDate => dateTime().nullable()();
  IntColumn get cigarettesPerDay => integer().withDefault(const Constant(0))();
  TextColumn get financialTrackingJson => text().withDefault(const Constant('{}'))();
  TextColumn get userName => text().withDefault(const Constant('Alex'))();
}

@DriftDatabase(tables: [UserProfiles])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // Migration from shared_preferences
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      // Handle future migrations here
    },
  );

  // Get or create the single user profile (id = 1)
  Future<UserProfile?> getProfile() async {
    return await (select(userProfiles)..where((tbl) => tbl.id.equals(1))).getSingleOrNull();
  }

  Future<void> updateProfile({
    DateTime? quitDate,
    int? cigarettesPerDay,
    String? financialTrackingJson,
    String? userName,
  }) async {
    final existing = await getProfile();
    
    if (existing == null) {
      // Create new profile
      await into(userProfiles).insert(
        UserProfilesCompanion(
          id: const Value(1),
          quitDate: quitDate != null ? Value(quitDate) : const Value.absent(),
          cigarettesPerDay: cigarettesPerDay != null ? Value(cigarettesPerDay) : const Value.absent(),
          financialTrackingJson: financialTrackingJson != null ? Value(financialTrackingJson) : const Value.absent(),
          userName: userName != null ? Value(userName) : const Value.absent(),
        ),
      );
    } else {
      // Update existing profile
      await (update(userProfiles)..where((tbl) => tbl.id.equals(1))).write(
        UserProfilesCompanion(
          quitDate: quitDate != null ? Value(quitDate) : const Value.absent(),
          cigarettesPerDay: cigarettesPerDay != null ? Value(cigarettesPerDay) : const Value.absent(),
          financialTrackingJson: financialTrackingJson != null ? Value(financialTrackingJson) : const Value.absent(),
          userName: userName != null ? Value(userName) : const Value.absent(),
        ),
      );
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'app.db'));
    return NativeDatabase(file);
  });
}

