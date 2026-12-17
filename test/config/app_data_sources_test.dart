import 'package:flutter_test/flutter_test.dart';
import 'package:fitalgo/config/app_data_sources.dart';

void main() {
  test('runtime data-source config uses FITALGO DB filenames by default',
      () {
    expect(AppDataSources.trainingDbFileName, 'fitalgo_training.db');
    expect(
      AppDataSources.trainingAssetDbPath,
      'assets/db/fitalgo_training.db',
    );
    expect(AppDataSources.baseFoodsDbFileName, 'fitalgo_base_foods.db');
    expect(AppDataSources.exerciseCatalog.defaultDbPath,
        'fitalgo_training.db');
    expect(AppDataSources.exerciseCatalog.localCacheDbFileName,
        'fitalgo_training_remote.db');

    final us = AppDataSources.offCatalogForCountry(OffCatalogCountry.us);
    expect(us.defaultDbPath, 'fitalgo_off_us.db');
    expect(us.bundledAssetDbPath, 'assets/db/fitalgo_prep_us.db');
    expect(us.localCacheDbFileName, 'fitalgo_off_us_remote.db');

    final at = AppDataSources.offCatalogForCountry(OffCatalogCountry.at);
    expect(at.defaultDbPath, 'fitalgo_off_at.db');
    expect(at.bundledAssetDbPath, 'assets/db/fitalgo_prep_at.db');
    expect(at.localCacheDbFileName, 'fitalgo_off_at_remote.db');
  });

  test('legacy Hypertrack DB filenames remain explicit fallbacks', () {
    expect(AppDataSources.legacyTrainingDbFileName, 'hypertrack_training.db');
    expect(
      AppDataSources.legacyBaseFoodsDbFileName,
      'hypertrack_base_foods.db',
    );
    expect(
      AppDataSources.exerciseCatalog.legacyDefaultDbPath,
      'hypertrack_training.db',
    );

    final de = AppDataSources.offCatalogForCountry(OffCatalogCountry.de);
    expect(de.legacyDefaultDbPath, 'hypertrack_off_de.db');
    expect(de.legacyBundledAssetDbPath, 'assets/db/hypertrack_prep_de.db');
    expect(de.legacyLocalCacheDbFileName, 'hypertrack_off_de_remote.db');
  });
}
