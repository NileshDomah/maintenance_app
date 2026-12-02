import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../demo/demo_data.dart';
import '../models/machine.dart';

class MachineService {
  MachineService({FirebaseFirestore? firestore}) : _injectedFirestore = firestore;

  final FirebaseFirestore? _injectedFirestore;
  static const _uuid = Uuid();

  // Lazy: only touches Firestore once a non-demo method actually runs, so
  // constructing this service never requires Firebase to be initialized.
  FirebaseFirestore get _firestore => _injectedFirestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _machines =>
      _firestore.collection('machines');

  Stream<List<Machine>> watchAll() {
    if (kDemoMode) return Stream.value(List.of(demoMachines));
    return _machines.orderBy('name').snapshots().map(
          (snap) => snap.docs.map(Machine.fromDoc).toList(),
        );
  }

  Future<Machine?> getByAssetId(String assetId) async {
    if (kDemoMode) {
      return demoMachines.where((m) => m.assetId == assetId.trim()).firstOrNull;
    }
    final query = await _machines
        .where('assetId', isEqualTo: assetId.trim())
        .limit(1)
        .get();
    if (query.docs.isEmpty) return null;
    return Machine.fromDoc(query.docs.first);
  }

  Future<Machine?> getByQrData(String qrData) async {
    if (kDemoMode) {
      return demoMachines.where((m) => m.qrCodeData == qrData).firstOrNull;
    }
    final query =
        await _machines.where('qrCodeData', isEqualTo: qrData).limit(1).get();
    if (query.docs.isEmpty) return null;
    return Machine.fromDoc(query.docs.first);
  }

  Future<Machine> getById(String id) async {
    if (kDemoMode) return demoMachines.firstWhere((m) => m.id == id);
    final doc = await _machines.doc(id).get();
    return Machine.fromDoc(doc);
  }

  /// Admin-only (enforced by Firestore rules). qrCodeData is a stable,
  /// unique token embedded in the printed QR code so it keeps working
  /// even if the asset ID is later edited.
  Future<Machine> create({
    required String assetId,
    required String name,
    required String brand,
    required String model,
    required String serialNumber,
    String department = '',
    String location = '',
    String description = '',
    String? photoUrl,
  }) async {
    final qrCodeData = 'RTK-MACHINE-${_uuid.v4()}';
    if (kDemoMode) {
      final machine = Machine(
        id: 'demo-${_uuid.v4()}',
        assetId: assetId.trim(),
        name: name.trim(),
        brand: brand.trim(),
        model: model.trim(),
        serialNumber: serialNumber.trim(),
        department: department.trim(),
        location: location.trim(),
        description: description.trim(),
        photoUrl: photoUrl,
        qrCodeData: qrCodeData,
      );
      demoMachines.add(machine);
      return machine;
    }
    final doc = _machines.doc();
    final machine = Machine(
      id: doc.id,
      assetId: assetId.trim(),
      name: name.trim(),
      brand: brand.trim(),
      model: model.trim(),
      serialNumber: serialNumber.trim(),
      department: department.trim(),
      location: location.trim(),
      description: description.trim(),
      photoUrl: photoUrl,
      qrCodeData: qrCodeData,
    );
    await doc.set(machine.toMap());
    return machine;
  }

  Future<void> update(Machine machine) {
    if (kDemoMode) {
      final idx = demoMachines.indexWhere((m) => m.id == machine.id);
      if (idx != -1) demoMachines[idx] = machine;
      return Future.value();
    }
    return _machines.doc(machine.id).update(machine.toMap());
  }

  Future<void> delete(String id) {
    if (kDemoMode) {
      demoMachines.removeWhere((m) => m.id == id);
      return Future.value();
    }
    return _machines.doc(id).delete();
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
