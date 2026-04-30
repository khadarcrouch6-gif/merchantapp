import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:merchantapp/features/pos/domain/models/sale.dart';
import 'package:merchantapp/features/pos/domain/models/product.dart';

class FirebaseService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // --- Auth ---
  static User? get currentUser => _auth.currentUser;

  // --- Products ---
  static Future<void> syncProduct(Product product) async {
    await _db.collection('products').doc(product.id).set(product.toJson());
  }

  static Stream<List<Product>> getProductsStream() {
    return _db.collection('products').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Product.fromJson(doc.data())).toList();
    });
  }

  // --- Sales ---
  static Future<void> uploadSale(Sale sale) async {
    await _db.collection('sales').doc(sale.id).set(sale.toJson());
    
    // Update product stock in Firestore (simplified)
    for (var item in sale.items) {
      await _db.collection('products').doc(item.productId).update({
        'stock': FieldValue.increment(-item.quantity),
      });
    }
  }

  static Stream<List<Sale>> getSalesStream({String? branchId}) {
    Query query = _db.collection('sales').orderBy('timestamp', descending: true);
    if (branchId != null) {
      query = query.where('branchId', isEqualTo: branchId);
    }
    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Sale.fromJson(doc.data() as Map<String, dynamic>)).toList();
    });
  }
}
