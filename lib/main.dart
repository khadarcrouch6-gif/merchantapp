import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

import 'package:hive_flutter/hive_flutter.dart';
import 'features/pos/domain/models/product.dart';
import 'features/pos/domain/models/sale.dart';
import 'features/pos/domain/models/shift.dart';
import 'features/customers/domain/models/customer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive for offline storage
  await Hive.initFlutter();
  
  // Register Hive Adapters
  Hive.registerAdapter(ProductAdapter());
  Hive.registerAdapter(PaymentMethodAdapter());
  Hive.registerAdapter(SaleItemAdapter());
  Hive.registerAdapter(SaleAdapter());
  Hive.registerAdapter(CustomerAdapter());
  Hive.registerAdapter(ShiftStatusAdapter());
  Hive.registerAdapter(ShiftAdapter());

  // Open Hive Boxes
  await Hive.openBox<Product>('products');
  await Hive.openBox<Sale>('sales');
  await Hive.openBox<Customer>('customers');
  await Hive.openBox<Shift>('shifts');
  await Hive.openBox('settings');
  
  // Initialize Firebase (Disabled for now - Only UI)
  /*
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint("Firebase initialization failed: $e. Using offline mode.");
  }
  */
  
  runApp(
    const ProviderScope(
      child: MerchantApp(),
    ),
  );
}

class MerchantApp extends StatelessWidget {
  const MerchantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812), // Mobile base size
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp.router(
          title: 'Merchant POS',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          routerConfig: goRouter,
        );
      },
    );
  }
}
