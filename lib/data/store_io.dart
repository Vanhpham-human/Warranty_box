import "package:path/path.dart" as p;
import "package:path_provider/path_provider.dart";
import "package:sqflite/sqflite.dart";

import "../models/models.dart";
import "warranty_store.dart";

Future<WarrantyStore> openWarrantyStore() async {
  final store = SqliteWarrantyStore();
  await store.init();
  return store;
}

class SqliteWarrantyStore implements WarrantyStore {
  Database? _db;

  Database get db => _db!;

  @override
  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, "warranty_box.db");
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (database, _) async {
        await database.execute("""
          CREATE TABLE products (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            category TEXT,
            purchaseDate TEXT,
            warrantyMonths INTEGER,
            warrantyEndDate TEXT,
            serialNumber TEXT,
            seller TEXT,
            imagePath TEXT,
            notes TEXT,
            warrantySource TEXT,
            createdAt TEXT
          )
        """);
        await database.execute("""
          CREATE TABLE documents (
            id TEXT PRIMARY KEY,
            productId TEXT NOT NULL,
            type TEXT NOT NULL,
            filePath TEXT NOT NULL
          )
        """);
        await database.execute("""
          CREATE TABLE claims (
            id TEXT PRIMARY KEY,
            productId TEXT NOT NULL,
            issue TEXT NOT NULL,
            status TEXT NOT NULL,
            createdAt TEXT NOT NULL,
            photoPaths TEXT
          )
        """);
      },
    );
  }

  @override
  Future<List<Product>> products() async {
    final rows = await db.query("products", orderBy: "createdAt DESC");
    return rows.map(Product.fromMap).toList();
  }

  @override
  Future<List<DocumentFile>> documents() async {
    final rows = await db.query("documents");
    return rows.map(DocumentFile.fromMap).toList();
  }

  @override
  Future<List<Claim>> claims() async {
    final rows = await db.query("claims", orderBy: "createdAt DESC");
    return rows.map(Claim.fromMap).toList();
  }

  @override
  Future<void> upsertProduct(Product product) {
    return db.insert(
      "products",
      product.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> upsertDocument(DocumentFile document) {
    return db.insert(
      "documents",
      document.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> upsertClaim(Claim claim) {
    return db.insert(
      "claims",
      claim.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteProduct(String id) async {
    await db.delete("documents", where: "productId = ?", whereArgs: [id]);
    await db.delete("claims", where: "productId = ?", whereArgs: [id]);
    await db.delete("products", where: "id = ?", whereArgs: [id]);
  }
}
