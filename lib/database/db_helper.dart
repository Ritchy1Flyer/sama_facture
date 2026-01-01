import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/invoice_models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('facture_pro_v1.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // On garde la version 1.
    // N'OUBLIEZ PAS DE DÉSINSTALLER L'APP POUR RECRÉER LA BASE PROPREMENT
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const realType = 'REAL NOT NULL';
    const intType = 'INTEGER NOT NULL';

    // 1. Table PROFIL (Corrigée avec logoPath)
    await db.execute('''
      CREATE TABLE profile (
        id INTEGER PRIMARY KEY,
        name TEXT,
        profession TEXT,
        address TEXT,
        phone TEXT,
        logoPath TEXT
      )
    ''');

    // Insertion du profil vide par défaut
    await db.insert('profile', Profile(
        name: "",
        profession: "",
        address: "",
        phone: "",
        logoPath: null // Explicitement null au début
    ).toMap());

    // 2. Table FACTURES (Corrigée : pas de logoPath ici, et syntaxe propre)
    await db.execute('''
      CREATE TABLE invoices (
        id $idType,
        clientName $textType,
        clientPhone $textType,
        laborCost $realType,
        date $textType
      )
    ''');

    // 3. Table ARTICLES (Inchangée)
    await db.execute('''
      CREATE TABLE invoice_items (
        id $idType,
        invoice_id $intType,
        designation $textType,
        quantity $intType,
        unitPrice $realType,
        FOREIGN KEY (invoice_id) REFERENCES invoices (id) ON DELETE CASCADE
      )
    ''');
  }

  // --- CRUD Profil ---
  Future<Profile> getProfile() async {
    final db = await instance.database;
    final result = await db.query('profile', where: 'id = ?', whereArgs: [1]);

    if (result.isNotEmpty) {
      return Profile.fromMap(result.first);
    } else {
      // Sécurité si jamais le profil est vide
      return Profile();
    }
  }

  Future<int> updateProfile(Profile profile) async {
    final db = await instance.database;
    return await db.update('profile', profile.toMap(), where: 'id = ?', whereArgs: [1]);
  }

  // --- CRUD Factures ---
  Future<int> createInvoice(Invoice invoice) async {
    final db = await instance.database;
    // On insère d'abord la facture pour récupérer son ID
    final id = await db.insert('invoices', invoice.toMap());

    // Ensuite on insère chaque article lié à cet ID
    for (var item in invoice.items) {
      item.invoiceId = id;
      await db.insert('invoice_items', item.toMap());
    }
    return id;
  }

  Future<List<Invoice>> getAllInvoices() async {
    final db = await instance.database;
    final result = await db.query('invoices', orderBy: 'date DESC');

    List<Invoice> invoices = [];
    for (var json in result) {
      var invoice = Invoice.fromMap(json);
      // Récupérer les articles pour chaque facture
      final itemsResult = await db.query('invoice_items', where: 'invoice_id = ?', whereArgs: [invoice.id]);
      invoice.items = itemsResult.map((e) => InvoiceItem.fromMap(e)).toList();
      invoices.add(invoice);
    }
    return invoices;
  }

  Future<int> deleteInvoice(int id) async {
    final db = await instance.database;
    return await db.delete('invoices', where: 'id = ?', whereArgs: [id]);
  }
}