import "dart:async";

import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:uuid/uuid.dart";

import "../data/seed_data.dart";
import "../data/warranty_store.dart";
import "../models/models.dart";
import "../services/reminder_service.dart";

final storeProvider = Provider<WarrantyStore>((ref) {
  throw UnimplementedError("storeProvider must be overridden");
});

final reminderProvider = Provider<ReminderService>((ref) {
  throw UnimplementedError("reminderProvider must be overridden");
});

class WarrantySnapshot {
  const WarrantySnapshot({
    required this.products,
    required this.documents,
    required this.claims,
  });

  final List<Product> products;
  final List<DocumentFile> documents;
  final List<Claim> claims;

  List<DocumentFile> docsFor(String productId) =>
      documents.where((doc) => doc.productId == productId).toList();

  Product? productById(String id) {
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }
}

class WarrantyController extends AsyncNotifier<WarrantySnapshot> {
  WarrantyStore get _store => ref.read(storeProvider);
  ReminderService get _reminders => ref.read(reminderProvider);

  @override
  Future<WarrantySnapshot> build() async {
    await seedIfEmpty(_store);
    return _load();
  }

  Future<WarrantySnapshot> _load() async {
    final products = await _store.products();
    products.sort((a, b) {
      final aDate = a.createdAt ?? a.purchaseDate;
      final bDate = b.createdAt ?? b.purchaseDate;
      return bDate.compareTo(aDate);
    });
    final snapshot = WarrantySnapshot(
      products: products,
      documents: await _store.documents(),
      claims: await _store.claims(),
    );
    unawaited(_reminders.sync(products));
    return snapshot;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _load());
  }

  Future<Product> saveDraft({
    required String name,
    required String category,
    required DateTime purchaseDate,
    required int warrantyMonths,
    required DateTime warrantyEndDate,
    required String serialNumber,
    required String seller,
    required String imagePath,
    required String notes,
    required String warrantySource,
    required List<String> documentPaths,
    required String documentType,
  }) async {
    final product = Product(
      id: const Uuid().v4(),
      name: name,
      category: category,
      purchaseDate: purchaseDate,
      warrantyMonths: warrantyMonths,
      warrantyEndDate: warrantyEndDate,
      serialNumber: serialNumber,
      seller: seller,
      imagePath: imagePath,
      notes: notes,
      warrantySource: warrantySource,
      createdAt: DateTime.now(),
    );
    await _store.upsertProduct(product);
    for (final path in documentPaths) {
      await _store.upsertDocument(
        DocumentFile(
          id: const Uuid().v4(),
          productId: product.id,
          type: documentType,
          filePath: path,
        ),
      );
    }
    await refresh();
    return product;
  }

  Future<void> updateProduct(Product product) async {
    await _store.upsertProduct(product);
    await refresh();
  }

  Future<Claim> saveClaim({
    required String productId,
    required String issue,
    required List<String> photoPaths,
    required String status,
  }) async {
    final claim = Claim(
      id: const Uuid().v4(),
      productId: productId,
      issue: issue,
      status: status,
      createdAt: DateTime.now(),
      photoPaths: photoPaths,
    );
    await _store.upsertClaim(claim);
    await refresh();
    return claim;
  }
}

final warrantyProvider =
    AsyncNotifierProvider<WarrantyController, WarrantySnapshot>(
      WarrantyController.new,
    );

class DeviceFilter {
  const DeviceFilter({
    this.query = "",
    this.category = "Tất cả",
    this.status = "Tất cả",
  });

  final String query;
  final String category;
  final String status;

  DeviceFilter copyWith({String? query, String? category, String? status}) {
    return DeviceFilter(
      query: query ?? this.query,
      category: category ?? this.category,
      status: status ?? this.status,
    );
  }
}

class DeviceFilterController extends Notifier<DeviceFilter> {
  @override
  DeviceFilter build() => const DeviceFilter();

  void setQuery(String query) => state = state.copyWith(query: query);
  void setCategory(String category) => state = state.copyWith(category: category);
  void setStatus(String status) => state = state.copyWith(status: status);
}

final deviceFilterProvider =
    NotifierProvider<DeviceFilterController, DeviceFilter>(
      DeviceFilterController.new,
    );
