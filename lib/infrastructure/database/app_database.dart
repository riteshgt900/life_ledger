import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';
import '../../domain/entities/entities.dart';
import 'package:uuid/uuid.dart';

List<LifeEvent> _parseLifeEvents(List<Map<String, dynamic>> results) {
  return results.map((r) => LifeEvent.fromMap(r)).toList();
}

class AppDatabase {
  static final AppDatabase _instance = AppDatabase._internal();
  factory AppDatabase() => _instance;
  AppDatabase._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, 'life_ledger.db');

    return await openDatabase(
      path,
      version: 18,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onOpen: (db) async {
        await _verifyAllTableSchemas(db);
      },
    );
  }

  Future<void> _verifyAllTableSchemas(Database db) async {
    // Define expected schema: Table Name -> Map of Column Name -> Alter SQL
    final expectedColumns = {
      'life_events': {
        'receipt_image_path': 'ALTER TABLE life_events ADD COLUMN receipt_image_path TEXT',
        'tags': 'ALTER TABLE life_events ADD COLUMN tags TEXT',
        'is_flagged': 'ALTER TABLE life_events ADD COLUMN is_flagged INTEGER NOT NULL DEFAULT 0',
      },
      'accounts': {
        'credit_limit': 'ALTER TABLE accounts ADD COLUMN credit_limit REAL',
      },
      'custom_categories': {
        'parent_path': 'ALTER TABLE custom_categories ADD COLUMN parent_path TEXT',
      },
      'recurring_transactions': {
        'is_income': 'ALTER TABLE recurring_transactions ADD COLUMN is_income INTEGER NOT NULL DEFAULT 0',
      },
    };

    for (final tableEntry in expectedColumns.entries) {
      final table = tableEntry.key;
      final columns = tableEntry.value;

      for (final colEntry in columns.entries) {
        await _ensureColumn(db, table: table, column: colEntry.key, alterSql: colEntry.value);
      }
    }
  }

  Future<void> repairDatabase() async {
    final db = await database;
    await _verifyAllTableSchemas(db);
    debugPrint('Database repair: Schema verification completed.');
  }

  Future<void> _ensureColumn(
    Database db, {
    required String table,
    required String column,
    required String alterSql,
  }) async {
    final tableExists =
        Sqflite.firstIntValue(
          await db.rawQuery(
            "SELECT COUNT(*) FROM sqlite_master WHERE type = 'table' AND name = ?",
            [table],
          ),
        ) ==
        1;
    if (!tableExists) return;

    final tableInfo = await db.rawQuery('PRAGMA table_info($table)');
    final hasColumn = tableInfo.any((c) => c['name'] == column);
    if (!hasColumn) {
      try {
        await db.execute(alterSql);
        debugPrint('Database Migration: Added column $column to $table');
      } catch (e) {
        debugPrint('Database Migration Error: Failed to add $column to $table: $e');
      }
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE life_events (
        id TEXT PRIMARY KEY,
        event_datetime INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        category TEXT NOT NULL,
        subcategory TEXT,
        event_type TEXT NOT NULL DEFAULT 'general',
        mood_score INTEGER,
        mood_emoji TEXT,
        energy_level INTEGER,
        notes TEXT,
        location_name TEXT,
        location_lat REAL,
        location_lng REAL,
        trip_id TEXT,
        is_recurring INTEGER NOT NULL DEFAULT 0,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        device_id TEXT NOT NULL,
        version INTEGER NOT NULL DEFAULT 1,
        schema_version INTEGER NOT NULL DEFAULT 1,
        receipt_image_path TEXT,
        tags TEXT,
        is_flagged INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE financial_details (
        id TEXT PRIMARY KEY,
        event_id TEXT NOT NULL UNIQUE,
        amount REAL NOT NULL,
        currency TEXT NOT NULL DEFAULT 'INR',
        transaction_type TEXT NOT NULL,
        payment_method TEXT,
        payment_platform TEXT,
        account_id TEXT,
        to_account_id TEXT,
        for_person_id TEXT,
        is_reimbursable INTEGER NOT NULL DEFAULT 0,
        is_reimbursed INTEGER NOT NULL DEFAULT 0,
        reimbursed_amount REAL DEFAULT 0,
        reimbursed_by TEXT,
        linked_event_id TEXT,
        is_tax_relevant INTEGER NOT NULL DEFAULT 0,
        tax_category TEXT,
        FOREIGN KEY (event_id) REFERENCES life_events(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE accounts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        account_type TEXT NOT NULL,
        bank_name TEXT,
        initial_balance REAL NOT NULL DEFAULT 0,
        current_balance REAL NOT NULL DEFAULT 0,
        currency TEXT NOT NULL DEFAULT 'INR',
        is_active INTEGER NOT NULL DEFAULT 1,
        credit_limit REAL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE persons (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        relationship TEXT,
        phone TEXT,
        notes TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE tags (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL UNIQUE,
        color TEXT,
        created_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE event_tags (
        event_id TEXT NOT NULL,
        tag_id TEXT NOT NULL,
        PRIMARY KEY (event_id, tag_id),
        FOREIGN KEY (event_id) REFERENCES life_events(id) ON DELETE CASCADE,
        FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE event_links (
        id TEXT PRIMARY KEY,
        source_event_id TEXT NOT NULL,
        target_event_id TEXT NOT NULL,
        link_type TEXT NOT NULL,
        notes TEXT,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (source_event_id) REFERENCES life_events(id) ON DELETE CASCADE,
        FOREIGN KEY (target_event_id) REFERENCES life_events(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE trips (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        destination TEXT,
        start_date INTEGER,
        end_date INTEGER,
        status TEXT NOT NULL DEFAULT 'planned',
        budget REAL,
        total_spent REAL NOT NULL DEFAULT 0,
        notes TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE budgets (
        id TEXT PRIMARY KEY,
        category TEXT NOT NULL,
        amount REAL NOT NULL,
        period TEXT NOT NULL DEFAULT 'monthly',
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE life_periods (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        start_date INTEGER NOT NULL,
        end_date INTEGER,
        description TEXT,
        color TEXT,
        icon TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE app_metadata (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    // Indexes
    await db.execute(
      'CREATE INDEX idx_events_datetime ON life_events(event_datetime)',
    );
    await db.execute(
      'CREATE INDEX idx_events_category ON life_events(category)',
    );
    await db.execute('CREATE INDEX idx_events_type ON life_events(event_type)');
    await db.execute(
      'CREATE INDEX idx_events_deleted ON life_events(is_deleted)',
    );
    await db.execute(
      'CREATE INDEX idx_financial_event ON financial_details(event_id)',
    );
    await db.execute(
      'CREATE INDEX idx_financial_type ON financial_details(transaction_type)',
    );
    await db.execute(
      'CREATE INDEX idx_links_source ON event_links(source_event_id)',
    );
    await db.execute(
      'CREATE INDEX idx_links_target ON event_links(target_event_id)',
    );

    await db.execute('''
      CREATE TABLE savings_goals (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        target_amount REAL NOT NULL,
        current_amount REAL NOT NULL DEFAULT 0,
        target_date INTEGER,
        color TEXT,
        icon TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE bill_reminders (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL DEFAULT 'Bills',
        due_day INTEGER NOT NULL,
        frequency TEXT NOT NULL DEFAULT 'monthly',
        is_active INTEGER NOT NULL DEFAULT 1,
        last_paid_at INTEGER,
        notes TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ai_models (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL UNIQUE,
        created_at INTEGER NOT NULL,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE subscriptions (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        amount REAL NOT NULL,
        currency TEXT NOT NULL DEFAULT 'INR',
        category TEXT NOT NULL,
        billing_cycle TEXT NOT NULL,
        next_billing_date INTEGER NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE custom_categories (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        icon_code INTEGER NOT NULL,
        color_hex TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        parent_path TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE recurring_transactions (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        frequency TEXT NOT NULL,
        next_due_date INTEGER NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        is_income INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE split_transactions (
        id TEXT PRIMARY KEY,
        transaction_id TEXT NOT NULL,
        person_name TEXT NOT NULL,
        share_amount REAL NOT NULL,
        is_settled INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE investments (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        asset_class TEXT NOT NULL,
        invested_amount REAL NOT NULL,
        current_value REAL NOT NULL,
        maturity_date INTEGER,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE health_metrics (
        id TEXT PRIMARY KEY,
        date_ms INTEGER NOT NULL,
        weight REAL,
        body_fat REAL,
        water_intake INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE fitness_logs (
        id TEXT PRIMARY KEY,
        date_ms INTEGER NOT NULL,
        activity_type TEXT NOT NULL,
        duration_mins INTEGER NOT NULL,
        calories_burned INTEGER,
        intensity TEXT,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE nutrition_logs (
        id TEXT PRIMARY KEY,
        date_ms INTEGER NOT NULL,
        meal_type TEXT NOT NULL,
        food_name TEXT NOT NULL,
        calories INTEGER NOT NULL,
        protein REAL,
        carbs REAL,
        fat REAL,
        barcode TEXT
      )
    ''');

    // Phase 12
    await db.execute('''
      CREATE TABLE sleep_logs (
        id TEXT PRIMARY KEY,
        date_ms INTEGER NOT NULL,
        bedtime_ms INTEGER NOT NULL,
        wake_time_ms INTEGER NOT NULL,
        duration_mins INTEGER NOT NULL,
        quality INTEGER NOT NULL,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE mood_entries (
        id TEXT PRIMARY KEY,
        date_ms INTEGER NOT NULL,
        mood_score INTEGER NOT NULL,
        emotion_tags TEXT,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE journal_entries (
        id TEXT PRIMARY KEY,
        date_ms INTEGER NOT NULL,
        content TEXT NOT NULL,
        photo_path TEXT,
        entry_type TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE mindfulness_logs (
        id TEXT PRIMARY KEY,
        date_ms INTEGER NOT NULL,
        type TEXT NOT NULL,
        duration_mins INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE caffeine_logs (
        id TEXT PRIMARY KEY,
        datetime_ms INTEGER NOT NULL,
        drink_type TEXT NOT NULL,
        caffeine_mg INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE energy_logs (
        id TEXT PRIMARY KEY,
        datetime_ms INTEGER NOT NULL,
        level INTEGER NOT NULL
      )
    ''');

    // Phase 13
    await db.execute('''
      CREATE TABLE time_logs (
        id TEXT PRIMARY KEY,
        date_ms INTEGER NOT NULL,
        activity_name TEXT NOT NULL,
        category TEXT NOT NULL,
        duration_mins INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE habits (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        frequency TEXT NOT NULL,
        start_date_ms INTEGER NOT NULL,
        icon_string TEXT,
        color_int INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE habit_completions (
        id TEXT PRIMARY KEY,
        habit_id TEXT NOT NULL,
        date_ms INTEGER NOT NULL,
        FOREIGN KEY (habit_id) REFERENCES habits(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE vision_board_items (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        image_path TEXT,
        target_date_ms INTEGER
      )
    ''');

    // Phase 14A: Learning, Career & Home
    await db.execute('''
      CREATE TABLE learning_logs (
        id TEXT PRIMARY KEY, date_ms INTEGER NOT NULL, topic TEXT NOT NULL, duration_mins INTEGER NOT NULL, notes TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE career_events (
        id TEXT PRIMARY KEY, date_ms INTEGER NOT NULL, title TEXT NOT NULL, type TEXT NOT NULL, notes TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE home_tasks (
        id TEXT PRIMARY KEY, title TEXT NOT NULL, category TEXT NOT NULL, due_date_ms INTEGER NOT NULL, is_completed INTEGER NOT NULL DEFAULT 0, notes TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE vehicle_logs (
        id TEXT PRIMARY KEY, date_ms INTEGER NOT NULL, vehicle_name TEXT NOT NULL, log_type TEXT NOT NULL, cost REAL, notes TEXT
      )
    ''');

    // Phase 14B: Travel Expansion
    await db.execute('''
      CREATE TABLE packing_items (
        id TEXT PRIMARY KEY, trip_id TEXT NOT NULL, name TEXT NOT NULL, category TEXT NOT NULL, is_packed INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE forex_rates (
        id TEXT PRIMARY KEY, from_currency TEXT NOT NULL, to_currency TEXT NOT NULL, rate REAL NOT NULL, recorded_at_ms INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE trip_days (
        id TEXT PRIMARY KEY, trip_id TEXT NOT NULL, date_ms INTEGER NOT NULL, plan TEXT, notes TEXT
      )
    ''');

    // Phase 15: Document Vault
    await db.execute('''
      CREATE TABLE vault_documents (
        id TEXT PRIMARY KEY, title TEXT NOT NULL, category TEXT NOT NULL, file_path TEXT NOT NULL, expiry_date_ms INTEGER, added_at_ms INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE gift_logs (
        id TEXT PRIMARY KEY, person_name TEXT NOT NULL, occasion TEXT NOT NULL, gift_description TEXT NOT NULL, cost REAL, date_ms INTEGER NOT NULL
      )
    ''');

    // Phase 16: Shopping Intelligence
    await db.execute('''
      CREATE TABLE wishlist_items (
        id TEXT PRIMARY KEY, name TEXT NOT NULL, url TEXT, target_price REAL, notes TEXT, is_purchased INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE return_trackers (
        id TEXT PRIMARY KEY, item_name TEXT NOT NULL, store_name TEXT NOT NULL, amount REAL NOT NULL, purchase_date_ms INTEGER NOT NULL, return_deadline_ms INTEGER NOT NULL, is_returned INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Seed default metadata

    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert('app_metadata', {
      'key': 'db_schema_version',
      'value': '18',
      'updated_at': now,
    });
    await db.insert('app_metadata', {
      'key': 'last_backup_timestamp',
      'value': '0',
      'updated_at': now,
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {


    // Always ensure these tables exist safely via IF NOT EXISTS to prevent silent failures on version skips
    await db.execute('''
      CREATE TABLE IF NOT EXISTS subscriptions (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        amount REAL NOT NULL,
        currency TEXT NOT NULL DEFAULT 'INR',
        category TEXT NOT NULL,
        billing_cycle TEXT NOT NULL,
        next_billing_date INTEGER NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS budgets (
        id TEXT PRIMARY KEY,
        category TEXT NOT NULL,
        amount REAL NOT NULL,
        period TEXT NOT NULL DEFAULT 'monthly',
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS savings_goals (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        target_amount REAL NOT NULL,
        current_amount REAL NOT NULL DEFAULT 0,
        target_date INTEGER,
        color TEXT,
        icon TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS bill_reminders (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL DEFAULT 'Bills',
        due_day INTEGER NOT NULL,
        frequency TEXT NOT NULL DEFAULT 'monthly',
        is_active INTEGER NOT NULL DEFAULT 1,
        last_paid_at INTEGER,
        notes TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    if (oldVersion < 5) {
      // Ensure columns added in v4 but missed in onCreate are present
      final tableInfo = await db.rawQuery("PRAGMA table_info(life_events)");
      final hasReceiptPath = tableInfo.any(
        (column) => column['name'] == 'receipt_image_path',
      );
      if (!hasReceiptPath) {
        await db.execute(
          "ALTER TABLE life_events ADD COLUMN receipt_image_path TEXT",
        );
      }
    }

    if (oldVersion < 6) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS ai_models (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL UNIQUE,
          created_at INTEGER NOT NULL,
          is_deleted INTEGER NOT NULL DEFAULT 0
        )
      ''');

      final now = DateTime.now().millisecondsSinceEpoch;
      await db.insert('ai_models', {
        'id': 'model_1',
        'name': 'gemini-1.5-flash',
        'created_at': now,
        'is_deleted': 0,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      await db.insert('ai_models', {
        'id': 'model_2',
        'name': 'gemini-1.5-pro',
        'created_at': now,
        'is_deleted': 0,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }

    if (oldVersion < 9) {
      // Bumped from < 8 to < 9
      // Phase 10A: Recurring & Split Expenses
      await db.execute('''
        CREATE TABLE IF NOT EXISTS recurring_transactions (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          amount REAL NOT NULL,
          category TEXT NOT NULL,
          frequency TEXT NOT NULL,
          next_due_date INTEGER NOT NULL,
          is_active INTEGER NOT NULL DEFAULT 1,
          is_income INTEGER NOT NULL DEFAULT 0
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS split_transactions (
          id TEXT PRIMARY KEY,
          transaction_id TEXT NOT NULL,
          person_name TEXT NOT NULL,
          share_amount REAL NOT NULL,
          is_settled INTEGER NOT NULL DEFAULT 0
        )
      ''');
    }

    if (oldVersion < 10) {
      // Phase 10C: Wealth & Investments

      // Add credit_limit to accounts table
      final tableInfo = await db.rawQuery("PRAGMA table_info(accounts)");
      final hasCreditLimit = tableInfo.any(
        (column) => column['name'] == 'credit_limit',
      );
      if (!hasCreditLimit) {
        await db.execute("ALTER TABLE accounts ADD COLUMN credit_limit REAL");
      }

      await db.execute('''
        CREATE TABLE IF NOT EXISTS investments (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          asset_class TEXT NOT NULL,
          invested_amount REAL NOT NULL,
          current_value REAL NOT NULL,
          maturity_date INTEGER,
          notes TEXT
        )
      ''');
    }

    if (oldVersion < 11) {
      // Phase 11: Health & Fitness
      await db.execute('''
        CREATE TABLE IF NOT EXISTS health_metrics (
          id TEXT PRIMARY KEY,
          date_ms INTEGER NOT NULL,
          weight REAL,
          body_fat REAL,
          water_intake INTEGER
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS fitness_logs (
          id TEXT PRIMARY KEY,
          date_ms INTEGER NOT NULL,
          activity_type TEXT NOT NULL,
          duration_mins INTEGER NOT NULL,
          calories_burned INTEGER,
          intensity TEXT,
          notes TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS nutrition_logs (
          id TEXT PRIMARY KEY,
          date_ms INTEGER NOT NULL,
          meal_type TEXT NOT NULL,
          food_name TEXT NOT NULL,
          calories INTEGER NOT NULL,
          protein REAL,
          carbs REAL,
          fat REAL,
          barcode TEXT
        )
      ''');
    }

    if (oldVersion < 12) {
      // Phase 12: Sleep, Mind & Emotional Well-being
      await db.execute('''
        CREATE TABLE IF NOT EXISTS sleep_logs (
          id TEXT PRIMARY KEY,
          date_ms INTEGER NOT NULL,
          bedtime_ms INTEGER NOT NULL,
          wake_time_ms INTEGER NOT NULL,
          duration_mins INTEGER NOT NULL,
          quality INTEGER NOT NULL,
          notes TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS mood_entries (
          id TEXT PRIMARY KEY,
          date_ms INTEGER NOT NULL,
          mood_score INTEGER NOT NULL,
          emotion_tags TEXT,
          notes TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS journal_entries (
          id TEXT PRIMARY KEY,
          date_ms INTEGER NOT NULL,
          content TEXT NOT NULL,
          photo_path TEXT,
          entry_type TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS mindfulness_logs (
          id TEXT PRIMARY KEY,
          date_ms INTEGER NOT NULL,
          type TEXT NOT NULL,
          duration_mins INTEGER NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS caffeine_logs (
          id TEXT PRIMARY KEY,
          datetime_ms INTEGER NOT NULL,
          drink_type TEXT NOT NULL,
          caffeine_mg INTEGER NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS energy_logs (
          id TEXT PRIMARY KEY,
          datetime_ms INTEGER NOT NULL,
          level INTEGER NOT NULL
        )
      ''');
    }

    if (oldVersion < 13) {
      // Phase 13: Time, Productivity & Habits
      await db.execute('''
        CREATE TABLE IF NOT EXISTS time_logs (
          id TEXT PRIMARY KEY,
          date_ms INTEGER NOT NULL,
          activity_name TEXT NOT NULL,
          category TEXT NOT NULL,
          duration_mins INTEGER NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS habits (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          frequency TEXT NOT NULL,
          start_date_ms INTEGER NOT NULL,
          icon_string TEXT,
          color_int INTEGER NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS habit_completions (
          id TEXT PRIMARY KEY,
          habit_id TEXT NOT NULL,
          date_ms INTEGER NOT NULL,
          FOREIGN KEY (habit_id) REFERENCES habits(id) ON DELETE CASCADE
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS vision_board_items (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          description TEXT NOT NULL,
          image_path TEXT,
          target_date_ms INTEGER
        )
      ''');
    }

    if (oldVersion < 14) {
      // Phase 14A: Learning, Career & Home
      await db.execute(
        'CREATE TABLE IF NOT EXISTS learning_logs (id TEXT PRIMARY KEY, date_ms INTEGER NOT NULL, topic TEXT NOT NULL, duration_mins INTEGER NOT NULL, notes TEXT)',
      );
      await db.execute(
        'CREATE TABLE IF NOT EXISTS career_events (id TEXT PRIMARY KEY, date_ms INTEGER NOT NULL, title TEXT NOT NULL, type TEXT NOT NULL, notes TEXT)',
      );
      await db.execute(
        'CREATE TABLE IF NOT EXISTS home_tasks (id TEXT PRIMARY KEY, title TEXT NOT NULL, category TEXT NOT NULL, due_date_ms INTEGER NOT NULL, is_completed INTEGER NOT NULL DEFAULT 0, notes TEXT)',
      );
      await db.execute(
        'CREATE TABLE IF NOT EXISTS vehicle_logs (id TEXT PRIMARY KEY, date_ms INTEGER NOT NULL, vehicle_name TEXT NOT NULL, log_type TEXT NOT NULL, cost REAL, notes TEXT)',
      );
      // Phase 14B: Travel Expansion
      await db.execute(
        'CREATE TABLE IF NOT EXISTS packing_items (id TEXT PRIMARY KEY, trip_id TEXT NOT NULL, name TEXT NOT NULL, category TEXT NOT NULL, is_packed INTEGER NOT NULL DEFAULT 0)',
      );
      await db.execute(
        'CREATE TABLE IF NOT EXISTS forex_rates (id TEXT PRIMARY KEY, from_currency TEXT NOT NULL, to_currency TEXT NOT NULL, rate REAL NOT NULL, recorded_at_ms INTEGER NOT NULL)',
      );
      await db.execute(
        'CREATE TABLE IF NOT EXISTS trip_days (id TEXT PRIMARY KEY, trip_id TEXT NOT NULL, date_ms INTEGER NOT NULL, plan TEXT, notes TEXT)',
      );
      // Phase 15: Document Vault
      await db.execute(
        'CREATE TABLE IF NOT EXISTS vault_documents (id TEXT PRIMARY KEY, title TEXT NOT NULL, category TEXT NOT NULL, file_path TEXT NOT NULL, expiry_date_ms INTEGER, added_at_ms INTEGER NOT NULL)',
      );
      await db.execute(
        'CREATE TABLE IF NOT EXISTS gift_logs (id TEXT PRIMARY KEY, person_name TEXT NOT NULL, occasion TEXT NOT NULL, gift_description TEXT NOT NULL, cost REAL, date_ms INTEGER NOT NULL)',
      );
      // Phase 16: Shopping Intelligence
      await db.execute(
        'CREATE TABLE IF NOT EXISTS wishlist_items (id TEXT PRIMARY KEY, name TEXT NOT NULL, url TEXT, target_price REAL, notes TEXT, is_purchased INTEGER NOT NULL DEFAULT 0)',
      );
      await db.execute(
        'CREATE TABLE IF NOT EXISTS return_trackers (id TEXT PRIMARY KEY, item_name TEXT NOT NULL, store_name TEXT NOT NULL, amount REAL NOT NULL, purchase_date_ms INTEGER NOT NULL, return_deadline_ms INTEGER NOT NULL, is_returned INTEGER NOT NULL DEFAULT 0)',
      );
    }

    if (oldVersion < 15) {
      // Add receipt_image_path column for receipt scanning feature
      try {
        await db.execute(
          'ALTER TABLE life_events ADD COLUMN receipt_image_path TEXT',
        );
      } catch (_) {
        // Column may already exist from _onCreate
      }
    }

    if (oldVersion < 16) {
      // v16: add is_income to recurring_transactions for proper income/expense classification
      try {
        await db.execute(
          'ALTER TABLE recurring_transactions ADD COLUMN is_income INTEGER NOT NULL DEFAULT 0',
        );
      } catch (e) {
        debugPrint('Migration v16: is_income column may already exist: $e');
      }
    }

    if (oldVersion < 17) {
      // v17: Tags, flags, and subcategory support for custom categories
      try {
        await db.execute('ALTER TABLE life_events ADD COLUMN tags TEXT');
      } catch (_) {}
      try {
        await db.execute(
          'ALTER TABLE life_events ADD COLUMN is_flagged INTEGER NOT NULL DEFAULT 0',
        );
      } catch (_) {}
      try {
        await db.execute(
          'ALTER TABLE custom_categories ADD COLUMN parent_path TEXT',
        );
      } catch (_) {}
    }

    if (oldVersion < 18) {
      await _verifyAllTableSchemas(db);
    }
  }

  // =================================
  // RECURRING EXPENSE OPERATIONS
  // ========================

  Future<void> insertRecurringTransaction(RecurringTransaction tx) async {
    final db = await database;
    await db.insert(
      'recurring_transactions',
      tx.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateRecurringTransaction(RecurringTransaction tx) async {
    final db = await database;
    await db.update(
      'recurring_transactions',
      tx.toMap(),
      where: 'id = ?',
      whereArgs: [tx.id],
    );
  }

  Future<void> deleteRecurringTransaction(String id) async {
    final db = await database;
    await db.delete('recurring_transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<RecurringTransaction>> getActiveRecurringTransactions() async {
    final db = await database;
    final results = await db.query(
      'recurring_transactions',
      where: 'is_active = 1',
      orderBy: 'next_due_date ASC',
    );
    return results.map((r) => RecurringTransaction.fromMap(r)).toList();
  }

  // ========================
  // SPLIT TRANSACTION OPERATIONS
  // ========================

  Future<void> insertSplitTransaction(SplitTransaction split) async {
    final db = await database;
    // Dedup: remove any unsettled record for same (event, person) before inserting
    await db.delete(
      'split_transactions',
      where: 'transaction_id = ? AND person_name = ? AND is_settled = 0',
      whereArgs: [split.transactionId, split.personName],
    );
    await db.insert('split_transactions', split.toMap());
  }

  /// Clears all unsettled split debt events linked to [originalEventId].
  /// Called before re-confirming a split to prevent duplicate debt accumulation.
  Future<void> clearUnsettledSplitsForEvent(String originalEventId) async {
    final db = await database;
    await db.transaction((txn) async {
      // 1. Find all unsettled debt events linked to this original expense
      final debtEvents = await txn.rawQuery(
        '''
        SELECT le.id 
        FROM life_events le
        JOIN financial_details fd ON fd.event_id = le.id
        WHERE fd.linked_event_id = ? 
          AND fd.is_reimbursable = 1 
          AND fd.is_reimbursed = 0
          AND le.is_deleted = 0
      ''',
        [originalEventId],
      );

      if (debtEvents.isNotEmpty) {
        final ids = debtEvents.map((r) => r['id'] as String).toList();
        // 2. Soft-delete those debt events
        for (final id in ids) {
          await txn.update(
            'life_events',
            {'is_deleted': 1},
            where: 'id = ?',
            whereArgs: [id],
          );
        }
        // 3. Delete their financial_details
        for (final id in ids) {
          await txn.delete(
            'financial_details',
            where: 'event_id = ?',
            whereArgs: [id],
          );
        }
        // 4. Delete their event_links
        for (final id in ids) {
          await txn.delete(
            'event_links',
            where: 'source_event_id = ? OR target_event_id = ?',
            whereArgs: [originalEventId, id],
          );
        }
      }

      // 5. Delete unsettled split_transactions for this event
      await txn.delete(
        'split_transactions',
        where: 'transaction_id = ? AND is_settled = 0',
        whereArgs: [originalEventId],
      );

      // 6. Reset any reimbursed_amount on the original expense that was set by previous splits
      await txn.rawUpdate(
        '''
        UPDATE financial_details
        SET reimbursed_amount = 0
        WHERE event_id = ? AND is_reimbursable = 0 AND reimbursed_amount > 0
      ''',
        [originalEventId],
      );
    });
  }

  Future<List<SplitTransaction>> getSplitsForEvent(String eventId) async {
    final db = await database;
    final results = await db.query(
      'split_transactions',
      where: 'transaction_id = ? AND is_settled = 0',
      whereArgs: [eventId],
    );
    return results.map((m) => SplitTransaction.fromMap(m)).toList();
  }

  Future<List<SplitTransaction>> getSplitsForTransaction(
    String transactionId,
  ) async {
    final db = await database;
    final results = await db.query(
      'split_transactions',
      where: 'transaction_id = ?',
      whereArgs: [transactionId],
    );
    return results.map((r) => SplitTransaction.fromMap(r)).toList();
  }

  /// Returns a rich ledger of all split entries (settled + unsettled) for an expense event,
  /// including the debt sub-event ID (for settlement), and linked reimbursement income entry if any.
  Future<List<Map<String, dynamic>>> getFullSplitLedger(
    String originalEventId,
  ) async {
    final db = await database;
    return await db.rawQuery(
      '''
      SELECT 
        st.id as split_id,
        st.person_name,
        st.share_amount,
        st.is_settled,
        fd_debt.event_id as debt_event_id,
        fd_debt.for_person_id,
        fd_debt.is_reimbursed,
        le_income.id as income_event_id,
        le_income.event_datetime as settled_at,
        le_income.title as income_title
      FROM split_transactions st
      LEFT JOIN financial_details fd_debt 
        ON fd_debt.linked_event_id = st.transaction_id
        AND fd_debt.is_reimbursable = 1
        AND fd_debt.event_id IN (
          SELECT le2.id FROM life_events le2
          JOIN financial_details fd2 ON fd2.event_id = le2.id
          WHERE fd2.linked_event_id = st.transaction_id
            AND fd2.is_reimbursable = 1
            AND le2.is_deleted = 0
        )
      LEFT JOIN life_events le_debt ON le_debt.id = fd_debt.event_id AND le_debt.is_deleted = 0
      LEFT JOIN financial_details fd_income
        ON fd_income.linked_event_id = fd_debt.event_id
        AND fd_income.transaction_type = 'credit'
      LEFT JOIN life_events le_income ON le_income.id = fd_income.event_id AND le_income.is_deleted = 0
      WHERE st.transaction_id = ?
      ORDER BY st.is_settled ASC, st.share_amount DESC
    ''',
      [originalEventId],
    );
  }

  /// Checks if all splits for an expense are unsettled, then clears them.
  /// Returns true if unsplit succeeded, false if any split is already settled.
  Future<bool> unsplitEvent(String originalEventId) async {
    final db = await database;
    // Check for any settled splits
    final settled = await db.query(
      'split_transactions',
      where: 'transaction_id = ? AND is_settled = 1',
      whereArgs: [originalEventId],
    );
    if (settled.isNotEmpty) return false; // Cannot unsplit — settlements exist

    await clearUnsettledSplitsForEvent(originalEventId);
    return true;
  }

  Future<void> markSplitAsSettled(String splitId) async {
    final db = await database;
    await db.update(
      'split_transactions',
      {'is_settled': 1},
      where: 'id = ?',
      whereArgs: [splitId],
    );
  }

  // ========================
  // AI MODEL OPERATIONS
  // ========================

  Future<void> insertAIModel(AIModel model) async {
    final db = await database;
    await db.insert(
      'ai_models',
      model.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<AIModel>> getAIModels() async {
    final db = await database;
    final results = await db.query(
      'ai_models',
      where: 'is_deleted = 0',
      orderBy: 'created_at ASC',
    );
    return results.map((r) => AIModel.fromMap(r)).toList();
  }

  Future<void> deleteAIModel(String id) async {
    final db = await database;
    await db.update(
      'ai_models',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ========================
  // TRIP OPERATIONS
  // ========================

  // ========================
  // LIFE EVENT OPERATIONS
  // ========================

  Future<String> insertEvent(
    LifeEvent event, {
    FinancialDetail? financial,
  }) async {
    final db = await database;
    await _verifyAllTableSchemas(db);
    await db.transaction((txn) async {
      await txn.insert('life_events', event.toMap());
      if (financial != null) {
        await txn.insert('financial_details', financial.toMap());
      }
    });
    return event.id;
  }

  Future<void> updateEvent(LifeEvent event) async {
    final db = await database;
    await db.update(
      'life_events',
      event.toMap(),
      where: 'id = ?',
      whereArgs: [event.id],
    );
  }

  Future<void> softDeleteEvent(String eventId) async {
    final db = await database;
    await db.update(
      'life_events',
      {'is_deleted': 1, 'updated_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [eventId],
    );
  }

  Future<LifeEvent?> getEventById(String id) async {
    final db = await database;
    final results = await db.query(
      'life_events',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (results.isEmpty) return null;
    final event = LifeEvent.fromMap(results.first);
    // Load financial detail
    final financials = await db.query(
      'financial_details',
      where: 'event_id = ?',
      whereArgs: [id],
    );
    if (financials.isNotEmpty) {
      event.financialDetail = FinancialDetail.fromMap(financials.first);
    }
    return event;
  }

  Future<List<LifeEvent>> getEventsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await database;
    final results = await db.query(
      'life_events',
      where: 'event_datetime BETWEEN ? AND ? AND is_deleted = 0',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'event_datetime DESC',
    );

    final events = await compute(_parseLifeEvents, results);

    // Load financial details for all events
    for (final event in events) {
      final financials = await db.query(
        'financial_details',
        where: 'event_id = ?',
        whereArgs: [event.id],
      );
      if (financials.isNotEmpty) {
        event.financialDetail = FinancialDetail.fromMap(financials.first);
      }
    }

    return events;
  }

  Future<List<LifeEvent>> getAllEvents() async {
    final db = await database;
    final results = await db.query(
      'life_events',
      where: 'is_deleted = 0',
      orderBy: 'event_datetime DESC',
    );

    final events = await compute(_parseLifeEvents, results);

    for (final event in events) {
      final financials = await db.query(
        'financial_details',
        where: 'event_id = ?',
        whereArgs: [event.id],
      );
      if (financials.isNotEmpty) {
        event.financialDetail = FinancialDetail.fromMap(financials.first);
      }
    }

    return events;
  }

  Future<List<LifeEvent>> getEventsForDay(DateTime day) async {
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day, 23, 59, 59, 999);
    return getEventsByDateRange(start, end);
  }

  Future<List<LifeEvent>> getEventsForMonth(int year, int month) async {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59, 999);
    return getEventsByDateRange(start, end);
  }

  // ========================
  // FINANCIAL OPERATIONS
  // ========================

  Future<void> updateFinancialDetail(FinancialDetail detail) async {
    final db = await database;
    await db.update(
      'financial_details',
      detail.toMap(),
      where: 'id = ?',
      whereArgs: [detail.id],
    );
  }

  Future<Map<String, double>> getMonthlySummary(int year, int month) async {
    final db = await database;
    final start = DateTime(year, month, 1).millisecondsSinceEpoch;
    final end = DateTime(
      year,
      month + 1,
      0,
      23,
      59,
      59,
      999,
    ).millisecondsSinceEpoch;

    final incomeResult = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(fd.amount), 0) as total
      FROM financial_details fd
      JOIN life_events le ON fd.event_id = le.id
      WHERE le.event_datetime BETWEEN ? AND ?
        AND fd.transaction_type = 'credit'
        AND le.is_deleted = 0
        AND le.event_type = 'income'
    ''',
      [start, end],
    );

    final expenseResult = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(fd.amount - fd.reimbursed_amount), 0) as total
      FROM financial_details fd
      JOIN life_events le ON fd.event_id = le.id
      WHERE le.event_datetime BETWEEN ? AND ?
        AND fd.transaction_type = 'debit'
        AND le.is_deleted = 0
        AND le.event_type = 'expense'
    ''',
      [start, end],
    );

    return {
      'income': (incomeResult.first['total'] as num?)?.toDouble() ?? 0,
      'expense': (expenseResult.first['total'] as num?)?.toDouble() ?? 0,
    };
  }

  Future<List<Map<String, dynamic>>> getCategoryBreakdown(
    int year,
    int month,
  ) async {
    final db = await database;
    final start = DateTime(year, month, 1).millisecondsSinceEpoch;
    final end = DateTime(
      year,
      month + 1,
      0,
      23,
      59,
      59,
      999,
    ).millisecondsSinceEpoch;

    return await db.rawQuery(
      '''
      SELECT le.category,
             COUNT(*) as count,
             SUM(fd.amount) as total,
             SUM(fd.amount - fd.reimbursed_amount) as net_total
      FROM life_events le
      JOIN financial_details fd ON le.id = fd.event_id
      WHERE le.event_datetime BETWEEN ? AND ?
        AND fd.transaction_type = 'debit'
        AND le.is_deleted = 0
      GROUP BY le.category
      ORDER BY total DESC
    ''',
      [start, end],
    );
  }

  Future<List<Map<String, dynamic>>> getDailyTotals(int year, int month) async {
    final db = await database;
    final start = DateTime(year, month, 1).millisecondsSinceEpoch;
    final end = DateTime(
      year,
      month + 1,
      0,
      23,
      59,
      59,
      999,
    ).millisecondsSinceEpoch;

    return await db.rawQuery(
      '''
      SELECT date(le.event_datetime / 1000, 'unixepoch', 'localtime') as day,
             SUM(CASE WHEN fd.transaction_type = 'debit' THEN fd.amount ELSE 0 END) as expense,
             SUM(CASE WHEN fd.transaction_type = 'credit' THEN fd.amount ELSE 0 END) as income
      FROM life_events le
      JOIN financial_details fd ON le.id = fd.event_id
      WHERE le.event_datetime BETWEEN ? AND ?
        AND le.is_deleted = 0
      GROUP BY day
      ORDER BY day
    ''',
      [start, end],
    );
  }

  // ========================
  // SEARCH OPERATIONS
  // ========================

  Future<List<LifeEvent>> searchEvents(
    String query, {
    String? category,
    double? minAmount,
    double? maxAmount,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await database;
    final where = StringBuffer('le.is_deleted = 0');
    final args = <dynamic>[];

    if (query.isNotEmpty) {
      where.write(
        ' AND (le.title LIKE ? OR le.description LIKE ? OR le.notes LIKE ? OR le.category LIKE ?)',
      );
      final q = '%$query%';
      args.addAll([q, q, q, q]);
    }

    if (category != null) {
      where.write(' AND le.category LIKE ?');
      args.add('$category%');
    }

    if (startDate != null) {
      where.write(' AND le.event_datetime >= ?');
      args.add(startDate.millisecondsSinceEpoch);
    }

    if (endDate != null) {
      where.write(' AND le.event_datetime <= ?');
      args.add(endDate.millisecondsSinceEpoch);
    }

    String sql = '''
      SELECT le.* FROM life_events le
    ''';

    if (minAmount != null || maxAmount != null) {
      sql += ' JOIN financial_details fd ON le.id = fd.event_id';
      if (minAmount != null) {
        where.write(' AND fd.amount >= ?');
        args.add(minAmount);
      }
      if (maxAmount != null) {
        where.write(' AND fd.amount <= ?');
        args.add(maxAmount);
      }
    }

    sql += ' WHERE $where ORDER BY le.event_datetime DESC LIMIT 100';

    final results = await db.rawQuery(sql, args);
    final events = results.map((r) => LifeEvent.fromMap(r)).toList();

    for (final event in events) {
      final financials = await db.query(
        'financial_details',
        where: 'event_id = ?',
        whereArgs: [event.id],
      );
      if (financials.isNotEmpty) {
        event.financialDetail = FinancialDetail.fromMap(financials.first);
      }
    }

    return events;
  }

  // ========================
  // ACCOUNT OPERATIONS
  // ========================

  Future<void> insertAccount(Account account) async {
    final db = await database;
    await db.insert('accounts', account.toMap());
  }

  Future<List<Account>> getAccounts() async {
    final db = await database;
    final results = await db.query('accounts', where: 'is_active = 1');
    return results.map((r) => Account.fromMap(r)).toList();
  }

  // ========================
  // PERSON OPERATIONS
  // ========================

  // PERSON & DEBT OPERATIONS
  // ========================

  Future<void> insertPerson(Person person) async {
    final db = await database;
    await db.insert('persons', person.toMap());
  }

  Future<List<Person>> getPersons() async {
    final db = await database;
    final maps = await db.query(
      'persons',
      where: 'is_deleted = 0',
      orderBy: 'name ASC',
    );
    return maps.map((e) => Person.fromMap(e)).toList();
  }

  Future<List<Map<String, dynamic>>> getDebts() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT 
        p.id as person_id,
        p.name as person_name,
        COALESCE(SUM(fd.amount), 0) as total_owed,
        COUNT(fd.id) as transaction_count
      FROM persons p
      LEFT JOIN financial_details fd ON p.id = fd.for_person_id AND fd.is_reimbursable = 1 AND fd.is_reimbursed = 0
      WHERE p.is_deleted = 0
      GROUP BY p.id, p.name
      ORDER BY total_owed DESC
    ''');
  }

  Future<void> settleDebt(
    String personId, {
    bool recordIncome = false,
    String? deviceId,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      // 1. Get all pending reimbursable details for this person to find linked events
      final pending = await txn.query(
        'financial_details',
        where:
            'for_person_id = ? AND is_reimbursable = 1 AND is_reimbursed = 0',
        whereArgs: [personId],
      );

      if (pending.isEmpty) return;

      // 2. Mark as reimbursed
      await txn.rawUpdate(
        '''
        UPDATE financial_details 
        SET is_reimbursed = 1, reimbursed_amount = amount
        WHERE for_person_id = ? AND is_reimbursable = 1 AND is_reimbursed = 0
      ''',
        [personId],
      );

      // 3. Sync back to original events OR record income (Accounting Choice)
      for (final row in pending) {
        final linkedId = row['linked_event_id'] as String?;
        final amount = (row['amount'] as num?)?.toDouble() ?? 0;

        if (recordIncome && deviceId != null) {
          final now = DateTime.now();
          final eventId = Uuid().v4();

          // Insert "Reimbursement" income event
          await txn.insert('life_events', {
            'id': eventId,
            'title': 'Reimbursement: Received',
            'event_datetime': now.millisecondsSinceEpoch,
            'category': 'Income',
            'event_type': 'income', // Corrected from 'general'
            'is_deleted': 0,
            'created_at': now.millisecondsSinceEpoch,
            'updated_at': now.millisecondsSinceEpoch,
            'device_id': deviceId,
            'version': 1,
            'schema_version': 1,
          });

          await txn.insert('financial_details', {
            'id': Uuid().v4(),
            'event_id': eventId,
            'amount': amount,
            'transaction_type': 'credit',
            'currency': 'INR',
            'is_reimbursable': 0,
            'is_reimbursed': 0,
            'reimbursed_amount': 0.0,
          });
        } else if (linkedId != null) {
          // Only reduce expense if income entry was NOT recorded (to avoid double benefit)
          await txn.rawUpdate(
            '''
            UPDATE financial_details 
            SET reimbursed_amount = MIN(amount, reimbursed_amount + ?)
            WHERE event_id = ?
          ''',
            [amount, linkedId],
          );
        }
      }

      // Mark SplitTransaction records as settled
      await txn.update(
        'split_transactions',
        {'is_settled': 1},
        where:
            'transaction_id IN (SELECT linked_event_id FROM financial_details WHERE for_person_id = ?) AND is_settled = 0',
        whereArgs: [personId],
      );
    });
  }

  Future<void> settleEventDebt(
    String debtEventId, {
    bool recordIncome = false,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      // 1. Get the debt record
      final results = await txn.query(
        'financial_details',
        where: 'event_id = ? AND is_reimbursable = 1 AND is_reimbursed = 0',
        whereArgs: [debtEventId],
      );

      if (results.isEmpty) return;
      final row = results.first;
      final linkedId = row['linked_event_id'] as String?;
      final amount = (row['amount'] as num?)?.toDouble() ?? 0;

      // 2. Mark as reimbursed
      await txn.rawUpdate(
        '''
        UPDATE financial_details 
        SET is_reimbursed = 1, reimbursed_amount = amount
        WHERE event_id = ? AND is_reimbursable = 1 AND is_reimbursed = 0
      ''',
        [debtEventId],
      );

      // 3. Choice-based bookkeeping
      if (recordIncome) {
        // Fetch original event to get deviceId
        final evResults = await txn.query(
          'life_events',
          where: 'id = ?',
          whereArgs: [debtEventId],
        );
        final deviceId = evResults.isNotEmpty
            ? evResults.first['device_id'] as String
            : 'system';

        final now = DateTime.now();
        final incomeEventId = Uuid().v4();

        await txn.insert('life_events', {
          'id': incomeEventId,
          'title': 'Reimbursement for Split',
          'event_datetime': now.millisecondsSinceEpoch,
          'category': 'Income',
          'event_type': 'income', // Corrected from 'general'
          'is_deleted': 0,
          'created_at': now.millisecondsSinceEpoch,
          'updated_at': now.millisecondsSinceEpoch,
          'device_id': deviceId,
          'version': 1,
          'schema_version': 1,
        });

        await txn.insert('financial_details', {
          'id': Uuid().v4(),
          'event_id': incomeEventId,
          'amount': amount,
          'transaction_type': 'credit',
          'currency': 'INR',
          'is_reimbursable': 0,
          'is_reimbursed': 0,
          'reimbursed_amount': 0.0,
          'linked_event_id':
              debtEventId, // Traceability: links income back to debt sub-event
        });

        // Still mark the split transaction record as settled if linked
        if (linkedId != null) {
          await txn.update(
            'split_transactions',
            {'is_settled': 1},
            where: 'transaction_id = ? AND share_amount = ?',
            whereArgs: [linkedId, amount],
          );
        }
      } else if (linkedId != null) {
        // Just settle: reduce parent expense
        await txn.rawUpdate(
          '''
          UPDATE financial_details 
          SET reimbursed_amount = MIN(amount, reimbursed_amount + ?)
          WHERE event_id = ?
        ''',
          [amount, linkedId],
        );

        // Mark the split transaction record as settled
        await txn.update(
          'split_transactions',
          {'is_settled': 1},
          where: 'transaction_id = ? AND share_amount = ?',
          whereArgs: [linkedId, amount],
        );
      }
    });
  }

  Future<void> deletePerson(String personId) async {
    final db = await database;
    await db.update(
      'persons',
      {'is_deleted': 1},
      where: 'id = ?',
      whereArgs: [personId],
    );
  }
  // ========================

  Future<void> insertEventLink(EventLink link) async {
    final db = await database;
    await db.insert('event_links', link.toMap());
  }

  // ========================
  // ANALYTICS & STATS
  // ========================

  Future<List<Map<String, dynamic>>> getMoodSpendingStats() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT 
        mood_score, 
        AVG(fd.amount) as avg_spent, 
        COUNT(*) as count
      FROM life_events le
      JOIN financial_details fd ON le.id = fd.event_id
      WHERE le.event_type = 'expense' 
        AND le.mood_score IS NOT NULL 
        AND le.is_deleted = 0
        AND fd.transaction_type = 'debit'
      GROUP BY mood_score
      ORDER BY mood_score ASC
    ''');
  }

  Future<int> getTotalEventCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM life_events WHERE is_deleted = 0',
    );
    return (result.first['count'] as int?) ?? 0;
  }

  // ========================
  // BACKUP / EXPORT
  // ========================

  Future<Map<String, dynamic>> exportAllData() async {
    final db = await database;
    return {
      'life_events': await db.query('life_events'),
      'financial_details': await db.query('financial_details'),
      'accounts': await db.query('accounts'),
      'persons': await db.query('persons'),
      'tags': await db.query('tags'),
      'event_tags': await db.query('event_tags'),
      'event_links': await db.query('event_links'),
      'trips': await db.query('trips'),
      'life_periods': await db.query('life_periods'),
      'app_metadata': await db.query('app_metadata'),
    };
  }

  Future<void> importAllData(Map<String, dynamic> data) async {
    final db = await database;
    await db.transaction((txn) async {
      // Clear existing data
      for (final table in [
        'event_tags',
        'event_links',
        'financial_details',
        'life_events',
        'accounts',
        'persons',
        'tags',
        'trips',
        'life_periods',
      ]) {
        await txn.delete(table);
      }

      // Insert imported data
      for (final entry in (data['life_events'] as List? ?? [])) {
        await txn.insert('life_events', Map<String, dynamic>.from(entry));
      }
      for (final entry in (data['financial_details'] as List? ?? [])) {
        await txn.insert('financial_details', Map<String, dynamic>.from(entry));
      }
      for (final entry in (data['accounts'] as List? ?? [])) {
        await txn.insert('accounts', Map<String, dynamic>.from(entry));
      }
      for (final entry in (data['persons'] as List? ?? [])) {
        await txn.insert('persons', Map<String, dynamic>.from(entry));
      }
      for (final entry in (data['tags'] as List? ?? [])) {
        await txn.insert('tags', Map<String, dynamic>.from(entry));
      }
      for (final entry in (data['event_tags'] as List? ?? [])) {
        await txn.insert('event_tags', Map<String, dynamic>.from(entry));
      }
      for (final entry in (data['event_links'] as List? ?? [])) {
        await txn.insert('event_links', Map<String, dynamic>.from(entry));
      }
      for (final entry in (data['trips'] as List? ?? [])) {
        await txn.insert('trips', Map<String, dynamic>.from(entry));
      }
      for (final entry in (data['life_periods'] as List? ?? [])) {
        await txn.insert('life_periods', Map<String, dynamic>.from(entry));
      }
    });
  }

  // ========================
  // TRIP OPERATIONS
  // ========================

  Future<void> upsertTrip({
    required String id,
    required String name,
    String? description,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    String status = 'planned',
    double? budget,
    double totalSpent = 0,
    String? notes,
  }) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;

    // Check if exists to preserve created_at
    final existing = await db.query(
      'trips',
      columns: ['created_at'],
      where: 'id = ?',
      whereArgs: [id],
    );
    int createdAt = now;
    if (existing.isNotEmpty) {
      createdAt = existing.first['created_at'] as int;
    }

    await db.insert('trips', {
      'id': id,
      'name': name,
      'description': description,
      'destination': destination,
      'start_date': startDate?.millisecondsSinceEpoch,
      'end_date': endDate?.millisecondsSinceEpoch,
      'status': status,
      'budget': budget,
      'total_spent': totalSpent,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': now,
      'is_deleted': 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Trip>> getTrips() async {
    final db = await database;
    final results = await db.query(
      'trips',
      where: 'is_deleted = 0',
      orderBy: 'created_at DESC',
    );
    return results.map((r) => Trip.fromMap(r)).toList();
  }

  Future<void> updateTripStatus(String tripId, String status) async {
    final db = await database;
    await db.update(
      'trips',
      {'status': status, 'updated_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [tripId],
    );
  }

  Future<void> updateTripSpent(String tripId) async {
    final db = await database;
    final result = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(fd.amount), 0) as total
      FROM financial_details fd
      JOIN life_events le ON fd.event_id = le.id
      WHERE le.trip_id = ? AND le.is_deleted = 0 AND fd.transaction_type = 'debit'
    ''',
      [tripId],
    );
    final total = (result.first['total'] as num?)?.toDouble() ?? 0;
    await db.update(
      'trips',
      {
        'total_spent': total,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [tripId],
    );
  }

  Future<void> deleteTrip(String tripId) async {
    final db = await database;
    await db.update(
      'trips',
      {'is_deleted': 1, 'updated_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [tripId],
    );
  }

  Future<List<LifeEvent>> getEventsForTrip(String tripId) async {
    final db = await database;
    final results = await db.query(
      'life_events',
      where: 'trip_id = ? AND is_deleted = 0',
      whereArgs: [tripId],
      orderBy: 'event_datetime DESC',
    );
    final events = results.map((r) => LifeEvent.fromMap(r)).toList();
    for (final event in events) {
      final financials = await db.query(
        'financial_details',
        where: 'event_id = ?',
        whereArgs: [event.id],
      );
      if (financials.isNotEmpty) {
        event.financialDetail = FinancialDetail.fromMap(financials.first);
      }
    }
    return events;
  }

  // ========================
  // BUDGET OPERATIONS
  // ========================

  Future<List<Map<String, dynamic>>> getBudgets() async {
    final db = await database;
    return await db.query('budgets', orderBy: 'category ASC');
  }

  Future<void> upsertBudget(String id, String category, double amount) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert('budgets', {
      'id': id,
      'category': category,
      'amount': amount,
      'period': 'monthly',
      'created_at': now,
      'updated_at': now,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteBudget(String id) async {
    final db = await database;
    await db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }

  /// Returns a map of category → total spent in the given month
  Future<Map<String, double>> getMonthlySpentByCategory(
    int year,
    int month,
  ) async {
    final db = await database;
    final start = DateTime(year, month, 1).millisecondsSinceEpoch;
    final end = DateTime(year, month + 1, 1).millisecondsSinceEpoch;
    final results = await db.rawQuery(
      '''
      SELECT le.category, COALESCE(SUM(fd.amount), 0) as total
      FROM life_events le
      JOIN financial_details fd ON fd.event_id = le.id
      WHERE le.is_deleted = 0
        AND fd.transaction_type = 'debit'
        AND le.event_datetime >= ? AND le.event_datetime < ?
      GROUP BY le.category
    ''',
      [start, end],
    );
    final map = <String, double>{};
    for (final row in results) {
      map[row['category'] as String] = (row['total'] as num).toDouble();
    }
    return map;
  }

  // ========================
  // CSV EXPORT
  // ========================

  Future<List<Map<String, dynamic>>> getAllEventsForExport() async {
    final db = await database;
    final results = await db.rawQuery('''
      SELECT
        le.event_datetime, le.title, le.category, le.event_type, le.notes,
        fd.amount, fd.transaction_type, fd.payment_platform
      FROM life_events le
      LEFT JOIN financial_details fd ON fd.event_id = le.id
      WHERE le.is_deleted = 0
      ORDER BY le.event_datetime DESC
    ''');
    return results;
  }

  // ========================
  // 6-MONTH TREND
  // ========================

  /// Returns a list of {year, month, income, expense} for the last 6 months
  Future<List<Map<String, dynamic>>> getLast6MonthsSummary() async {
    final db = await database;
    final results = <Map<String, dynamic>>[];
    final now = DateTime.now();
    for (int i = 5; i >= 0; i--) {
      int year = now.year;
      int month = now.month - i;
      while (month <= 0) {
        month += 12;
        year--;
      }
      final start = DateTime(year, month, 1).millisecondsSinceEpoch;
      final end = DateTime(year, month + 1, 1).millisecondsSinceEpoch;

      final rows = await db.rawQuery(
        '''
        SELECT
          COALESCE(SUM(CASE WHEN fd.transaction_type = 'credit' THEN fd.amount ELSE 0 END), 0) AS income,
          COALESCE(SUM(CASE WHEN fd.transaction_type = 'debit'  THEN fd.amount ELSE 0 END), 0) AS expense
        FROM life_events le
        JOIN financial_details fd ON fd.event_id = le.id
        WHERE le.is_deleted = 0 AND le.event_datetime >= ? AND le.event_datetime < ?
      ''',
        [start, end],
      );

      results.add({
        'year': year,
        'month': month,
        'income': (rows.first['income'] as num).toDouble(),
        'expense': (rows.first['expense'] as num).toDouble(),
      });
    }
    return results;
  }

  // ========================
  // SAVINGS GOALS
  // ========================

  Future<List<Map<String, dynamic>>> getSavingsGoals() async {
    final db = await database;
    return await db.query('savings_goals', orderBy: 'created_at DESC');
  }

  Future<void> upsertSavingsGoal({
    required String id,
    required String name,
    required double targetAmount,
    required double currentAmount,
    DateTime? targetDate,
    String? color,
    String? icon,
  }) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert('savings_goals', {
      'id': id,
      'name': name,
      'target_amount': targetAmount,
      'current_amount': currentAmount,
      'target_date': targetDate?.millisecondsSinceEpoch,
      'color': color,
      'icon': icon,
      'created_at': now,
      'updated_at': now,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateGoalAmount(String id, double amount) async {
    final db = await database;
    await db.update(
      'savings_goals',
      {
        'current_amount': amount,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteSavingsGoal(String id) async {
    final db = await database;
    await db.delete('savings_goals', where: 'id = ?', whereArgs: [id]);
  }

  // ========================
  // DAILY SPENDING (HEATMAP)
  // ========================

  Future<Map<int, double>> getDailySpendingForMonth(int year, int month) async {
    final db = await database;
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 1);
    final results = await db.rawQuery(
      '''
      SELECT
        le.event_datetime,
        COALESCE(SUM(fd.amount), 0) as total
      FROM life_events le
      JOIN financial_details fd ON le.id = fd.event_id
      WHERE le.is_deleted = 0
        AND fd.transaction_type = 'debit'
        AND le.event_datetime >= ?
        AND le.event_datetime < ?
      GROUP BY CAST((le.event_datetime - ?) / 86400000 AS INTEGER)
    ''',
      [
        start.millisecondsSinceEpoch,
        end.millisecondsSinceEpoch,
        start.millisecondsSinceEpoch,
      ],
    );

    final map = <int, double>{};
    for (final row in results) {
      final ms = row['event_datetime'] as int;
      final day = DateTime.fromMillisecondsSinceEpoch(ms).day;
      map[day] = (map[day] ?? 0) + (row['total'] as num).toDouble();
    }
    return map;
  }

  // ========================
  // BILL REMINDERS
  // ========================

  Future<List<Map<String, dynamic>>> getBillReminders() async {
    final db = await database;
    return await db.query('bill_reminders', orderBy: 'due_day ASC');
  }

  Future<void> upsertBillReminder({
    required String id,
    required String title,
    required double amount,
    required String category,
    required int dueDay,
    String frequency = 'monthly',
    String? notes,
  }) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert('bill_reminders', {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'due_day': dueDay,
      'frequency': frequency,
      'is_active': 1,
      'notes': notes,
      'created_at': now,
      'updated_at': now,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> markBillPaid(String id) async {
    final db = await database;
    await db.update(
      'bill_reminders',
      {
        'last_paid_at': DateTime.now().millisecondsSinceEpoch,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteBillReminder(String id) async {
    final db = await database;
    await db.delete('bill_reminders', where: 'id = ?', whereArgs: [id]);
  }

  // ========================
  // TRIP OPERATIONS
  // ========================

  Future<List<Map<String, dynamic>>> getTripEvents(String tripId) async {
    final db = await database;
    // Join with financial_details to get amount and populated LifeEvent.fromMap
    return await db.rawQuery(
      '''
      SELECT le.*, 
             fd.amount, 
             fd.transaction_type, 
             fd.payment_platform,
             fd.for_person_id,
             fd.is_reimbursable,
             fd.id as financial_id
      FROM life_events le
      LEFT JOIN financial_details fd ON le.id = fd.event_id
      WHERE le.trip_id = ? AND le.is_deleted = 0
      ORDER BY le.event_datetime DESC
    ''',
      [tripId],
    );
  }

  // ========================
  // RECEIPT IMAGE
  // ========================

  Future<void> updateReceiptPath(String eventId, String? path) async {
    final db = await database;
    await db.update(
      'life_events',
      {
        'receipt_image_path': path,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [eventId],
    );
  }

  Future<String?> getReceiptPath(String eventId) async {
    final db = await database;
    final results = await db.query(
      'life_events',
      columns: ['receipt_image_path'],
      where: 'id = ?',
      whereArgs: [eventId],
    );
    if (results.isNotEmpty) {
      return results.first['receipt_image_path'] as String?;
    }
    return null;
  }

  // ========================
  // INVESTMENTS (PHASE 10C)
  // ========================

  Future<void> insertInvestment(Investment investment) async {
    final db = await database;
    await db.insert(
      'investments',
      investment.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateInvestment(Investment investment) async {
    final db = await database;
    await db.update(
      'investments',
      investment.toMap(),
      where: 'id = ?',
      whereArgs: [investment.id],
    );
  }

  Future<void> deleteInvestment(String id) async {
    final db = await database;
    await db.delete('investments', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Investment>> getInvestments() async {
    final db = await database;
    final results = await db.query('investments', orderBy: 'name ASC');
    return results.map((r) => Investment.fromMap(r)).toList();
  }

  // ========================
  // SUBSCRIPTIONS
  // ========================

  Future<List<Map<String, dynamic>>> getSubscriptions() async {
    final db = await database;
    return await db.query('subscriptions', orderBy: 'next_billing_date ASC');
  }

  Future<void> upsertSubscription(Subscription sub) async {
    final db = await database;
    await db.insert(
      'subscriptions',
      sub.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteSubscription(String id) async {
    final db = await database;
    await db.delete('subscriptions', where: 'id = ?', whereArgs: [id]);
  }

  // ========================
  // CUSTOM CATEGORIES
  // ========================

  Future<List<Map<String, dynamic>>> getCustomCategories() async {
    final db = await database;
    return await db.query(
      'custom_categories',
      orderBy: 'parent_path ASC, created_at ASC',
    );
  }

  Future<void> insertCustomCategory(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert(
      'custom_categories',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteCustomCategory(String id) async {
    final db = await database;
    await db.delete('custom_categories', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateEventTags(String eventId, List<String> tags) async {
    final db = await database;
    await db.update(
      'life_events',
      {
        'tags': tags.join(','),
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [eventId],
    );
  }

  Future<void> toggleEventFlag(String eventId, bool flagged) async {
    final db = await database;
    await db.update(
      'life_events',
      {
        'is_flagged': flagged ? 1 : 0,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [eventId],
    );
  }

  // ========================
  // HEALTH & FITNESS (PHASE 11)
  // ========================

  Future<void> insertHealthMetric(HealthMetric metric) async {
    final db = await database;
    await db.insert(
      'health_metrics',
      metric.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<HealthMetric>> getHealthMetricsForDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await database;
    final results = await db.query(
      'health_metrics',
      where: 'date_ms >= ? AND date_ms <= ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'date_ms ASC',
    );
    return results.map((r) => HealthMetric.fromMap(r)).toList();
  }

  Future<HealthMetric?> getLatestHealthMetric() async {
    final db = await database;
    final results = await db.query(
      'health_metrics',
      orderBy: 'date_ms DESC',
      limit: 1,
    );
    if (results.isEmpty) return null;
    return HealthMetric.fromMap(results.first);
  }

  Future<void> insertFitnessLog(FitnessLog log) async {
    final db = await database;
    await db.insert(
      'fitness_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<FitnessLog>> getFitnessLogsForDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await database;
    final results = await db.query(
      'fitness_logs',
      where: 'date_ms >= ? AND date_ms <= ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'date_ms DESC',
    );
    return results.map((r) => FitnessLog.fromMap(r)).toList();
  }

  Future<void> deleteFitnessLog(String id) async {
    final db = await database;
    await db.delete('fitness_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> insertNutritionLog(NutritionLog log) async {
    final db = await database;
    await db.insert(
      'nutrition_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<NutritionLog>> getNutritionLogsForDate(DateTime date) async {
    final db = await database;
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    final results = await db.query(
      'nutrition_logs',
      where: 'date_ms >= ? AND date_ms < ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'date_ms DESC',
    );
    return results.map((r) => NutritionLog.fromMap(r)).toList();
  }

  Future<void> deleteNutritionLog(String id) async {
    final db = await database;
    await db.delete('nutrition_logs', where: 'id = ?', whereArgs: [id]);
  }

  // ========================
  // PHASE 12: SLEEP, MIND & EMOTIONAL WELL-BEING
  // ========================

  // Sleep Logs
  Future<void> insertSleepLog(SleepLog log) async {
    final db = await database;
    await db.insert(
      'sleep_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteSleepLog(String id) async {
    final db = await database;
    await db.delete('sleep_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<SleepLog>> getSleepLogsForDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await database;
    final results = await db.query(
      'sleep_logs',
      where: 'date_ms >= ? AND date_ms < ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'date_ms DESC',
    );
    return results.map((r) => SleepLog.fromMap(r)).toList();
  }

  // Mood Entries
  Future<void> insertMoodEntry(MoodEntry entry) async {
    final db = await database;
    await db.insert(
      'mood_entries',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteMoodEntry(String id) async {
    final db = await database;
    await db.delete('mood_entries', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<MoodEntry>> getMoodEntriesForDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await database;
    final results = await db.query(
      'mood_entries',
      where: 'date_ms >= ? AND date_ms < ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'date_ms DESC',
    );
    return results.map((r) => MoodEntry.fromMap(r)).toList();
  }

  Future<List<MoodEntry>> getAllMoodEntries() async {
    final db = await database;
    final results = await db.query('mood_entries', orderBy: 'date_ms DESC');
    return results.map((r) => MoodEntry.fromMap(r)).toList();
  }

  // Journal Entries
  Future<void> insertJournalEntry(JournalEntry entry) async {
    final db = await database;
    await db.insert(
      'journal_entries',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteJournalEntry(String id) async {
    final db = await database;
    await db.delete('journal_entries', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<JournalEntry>> getJournalEntriesForDate(DateTime date) async {
    final db = await database;
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    final results = await db.query(
      'journal_entries',
      where: 'date_ms >= ? AND date_ms < ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'date_ms DESC',
    );
    return results.map((r) => JournalEntry.fromMap(r)).toList();
  }

  // Mindfulness Logs
  Future<void> insertMindfulnessLog(MindfulnessLog log) async {
    final db = await database;
    await db.insert(
      'mindfulness_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteMindfulnessLog(String id) async {
    final db = await database;
    await db.delete('mindfulness_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<MindfulnessLog>> getMindfulnessLogsForDate(DateTime date) async {
    final db = await database;
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    final results = await db.query(
      'mindfulness_logs',
      where: 'date_ms >= ? AND date_ms < ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'date_ms DESC',
    );
    return results.map((r) => MindfulnessLog.fromMap(r)).toList();
  }

  // Caffeine Logs
  Future<void> insertCaffeineLog(CaffeineLog log) async {
    final db = await database;
    await db.insert(
      'caffeine_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteCaffeineLog(String id) async {
    final db = await database;
    await db.delete('caffeine_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<CaffeineLog>> getCaffeineLogsForDate(DateTime date) async {
    final db = await database;
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    final results = await db.query(
      'caffeine_logs',
      where: 'datetime_ms >= ? AND datetime_ms < ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'datetime_ms ASC',
    );
    return results.map((r) => CaffeineLog.fromMap(r)).toList();
  }

  // Energy Logs
  Future<void> insertEnergyLog(EnergyLog log) async {
    final db = await database;
    await db.insert(
      'energy_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteEnergyLog(String id) async {
    final db = await database;
    await db.delete('energy_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<EnergyLog>> getEnergyLogsForDate(DateTime date) async {
    final db = await database;
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    final results = await db.query(
      'energy_logs',
      where: 'datetime_ms >= ? AND datetime_ms < ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'datetime_ms ASC',
    );
    return results.map((r) => EnergyLog.fromMap(r)).toList();
  }

  // ==========================================
  // PHASE 13: TIME, PRODUCTIVITY & HABITS
  // ==========================================

  // Time Logs
  Future<void> insertTimeLog(TimeLog log) async {
    final db = await database;
    await db.insert(
      'time_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteTimeLog(String id) async {
    final db = await database;
    await db.delete('time_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<TimeLog>> getTimeLogsForDate(DateTime date) async {
    final db = await database;
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    final results = await db.query(
      'time_logs',
      where: 'date_ms >= ? AND date_ms < ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'date_ms DESC',
    );
    return results.map((r) => TimeLog.fromMap(r)).toList();
  }

  // Habits
  Future<void> insertHabit(Habit habit) async {
    final db = await database;
    await db.insert(
      'habits',
      habit.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteHabit(String id) async {
    final db = await database;
    await db.delete('habits', where: 'id = ?', whereArgs: [id]);
    // Also delete completions due to foreign key cascade emulation if needed,
    // but SQLite PRAGMA foreign_keys = ON might handle it if enabled.
    // To be safe:
    await db.delete(
      'habit_completions',
      where: 'habit_id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Habit>> getAllHabits() async {
    final db = await database;
    final results = await db.query('habits', orderBy: 'start_date_ms ASC');
    return results.map((r) => Habit.fromMap(r)).toList();
  }

  // Habit Completions
  Future<void> insertHabitCompletion(HabitCompletion completion) async {
    final db = await database;
    await db.insert(
      'habit_completions',
      completion.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteHabitCompletion(String habitId, DateTime date) async {
    final db = await database;
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    await db.delete(
      'habit_completions',
      where: 'habit_id = ? AND date_ms >= ? AND date_ms < ?',
      whereArgs: [
        habitId,
        start.millisecondsSinceEpoch,
        end.millisecondsSinceEpoch,
      ],
    );
  }

  Future<List<HabitCompletion>> getHabitCompletionsForDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await database;
    final results = await db.query(
      'habit_completions',
      where: 'date_ms >= ? AND date_ms < ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'date_ms DESC',
    );
    return results.map((r) => HabitCompletion.fromMap(r)).toList();
  }

  // Vision Board
  Future<void> insertVisionBoardItem(VisionBoardItem item) async {
    final db = await database;
    await db.insert(
      'vision_board_items',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteVisionBoardItem(String id) async {
    final db = await database;
    await db.delete('vision_board_items', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<VisionBoardItem>> getAllVisionBoardItems() async {
    final db = await database;
    final results = await db.query(
      'vision_board_items',
      orderBy: 'target_date_ms ASC',
    );
    return results.map((r) => VisionBoardItem.fromMap(r)).toList();
  }

  // ==========================================
  // PHASE 14A: LEARNING, CAREER & HOME
  // ==========================================

  Future<void> insertLearningLog(LearningLog log) async {
    final db = await database;
    await db.insert(
      'learning_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteLearningLog(String id) async {
    final db = await database;
    await db.delete('learning_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<LearningLog>> getAllLearningLogs() async {
    final db = await database;
    final r = await db.query('learning_logs', orderBy: 'date_ms DESC');
    return r.map((m) => LearningLog.fromMap(m)).toList();
  }

  Future<void> insertCareerEvent(CareerEvent event) async {
    final db = await database;
    await db.insert(
      'career_events',
      event.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteCareerEvent(String id) async {
    final db = await database;
    await db.delete('career_events', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<CareerEvent>> getAllCareerEvents() async {
    final db = await database;
    final r = await db.query('career_events', orderBy: 'date_ms DESC');
    return r.map((m) => CareerEvent.fromMap(m)).toList();
  }

  Future<void> insertHomeTask(HomeTask task) async {
    final db = await database;
    await db.insert(
      'home_tasks',
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteHomeTask(String id) async {
    final db = await database;
    await db.delete('home_tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateHomeTask(HomeTask task) async {
    final db = await database;
    await db.update(
      'home_tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<List<HomeTask>> getAllHomeTasks() async {
    final db = await database;
    final r = await db.query('home_tasks', orderBy: 'due_date_ms ASC');
    return r.map((m) => HomeTask.fromMap(m)).toList();
  }

  Future<void> insertVehicleLog(VehicleLog log) async {
    final db = await database;
    await db.insert(
      'vehicle_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteVehicleLog(String id) async {
    final db = await database;
    await db.delete('vehicle_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<VehicleLog>> getAllVehicleLogs() async {
    final db = await database;
    final r = await db.query('vehicle_logs', orderBy: 'date_ms DESC');
    return r.map((m) => VehicleLog.fromMap(m)).toList();
  }

  // ==========================================
  // PHASE 14B: TRAVEL LEDGER EXPANSION
  // ==========================================

  Future<void> insertPackingItem(PackingItem item) async {
    final db = await database;
    await db.insert(
      'packing_items',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deletePackingItem(String id) async {
    final db = await database;
    await db.delete('packing_items', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updatePackingItem(PackingItem item) async {
    final db = await database;
    await db.update(
      'packing_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<List<PackingItem>> getPackingItemsForTrip(String tripId) async {
    final db = await database;
    final r = await db.query(
      'packing_items',
      where: 'trip_id = ?',
      whereArgs: [tripId],
    );
    return r.map((m) => PackingItem.fromMap(m)).toList();
  }

  Future<void> insertForexRate(ForexRate rate) async {
    final db = await database;
    await db.insert(
      'forex_rates',
      rate.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ForexRate>> getAllForexRates() async {
    final db = await database;
    final r = await db.query('forex_rates', orderBy: 'recorded_at_ms DESC');
    return r.map((m) => ForexRate.fromMap(m)).toList();
  }

  Future<void> insertTripDay(TripDay day) async {
    final db = await database;
    await db.insert(
      'trip_days',
      day.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteTripDay(String id) async {
    final db = await database;
    await db.delete('trip_days', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<TripDay>> getTripDaysForTrip(String tripId) async {
    final db = await database;
    final r = await db.query(
      'trip_days',
      where: 'trip_id = ?',
      whereArgs: [tripId],
      orderBy: 'date_ms ASC',
    );
    return r.map((m) => TripDay.fromMap(m)).toList();
  }

  // ==========================================
  // PHASE 15: DOCUMENT VAULT & RELATIONSHIPS
  // ==========================================

  Future<void> insertVaultDocument(VaultDocument doc) async {
    final db = await database;
    await db.insert(
      'vault_documents',
      doc.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteVaultDocument(String id) async {
    final db = await database;
    await db.delete('vault_documents', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<VaultDocument>> getAllVaultDocuments() async {
    final db = await database;
    final r = await db.query('vault_documents', orderBy: 'added_at_ms DESC');
    return r.map((m) => VaultDocument.fromMap(m)).toList();
  }

  Future<void> insertGiftLog(GiftLog log) async {
    final db = await database;
    await db.insert(
      'gift_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteGiftLog(String id) async {
    final db = await database;
    await db.delete('gift_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<GiftLog>> getAllGiftLogs() async {
    final db = await database;
    final r = await db.query('gift_logs', orderBy: 'date_ms DESC');
    return r.map((m) => GiftLog.fromMap(m)).toList();
  }

  // ==========================================
  // PHASE 16: SUBSCRIPTIONS & SHOPPING INTELLIGENCE
  // ==========================================

  Future<void> insertWishlistItem(WishlistItem item) async {
    final db = await database;
    await db.insert(
      'wishlist_items',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteWishlistItem(String id) async {
    final db = await database;
    await db.delete('wishlist_items', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateWishlistItem(WishlistItem item) async {
    final db = await database;
    await db.update(
      'wishlist_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<List<WishlistItem>> getAllWishlistItems() async {
    final db = await database;
    final r = await db.query('wishlist_items', orderBy: 'name ASC');
    return r.map((m) => WishlistItem.fromMap(m)).toList();
  }

  Future<void> insertReturnTracker(ReturnTracker tracker) async {
    final db = await database;
    await db.insert(
      'return_trackers',
      tracker.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteReturnTracker(String id) async {
    final db = await database;
    await db.delete('return_trackers', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<ReturnTracker>> getAllReturnTrackers() async {
    final db = await database;
    final r = await db.query(
      'return_trackers',
      orderBy: 'return_deadline_ms ASC',
    );
    return r.map((m) => ReturnTracker.fromMap(m)).toList();
  }
}
