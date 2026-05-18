import 'package:firebase_core/firebase_core.dart';
import 'package:ecommerce_app/firebase_options.dart';

/// Initializes Firebase with the default options for the current platform.
/// 
/// This should be called once at app startup, typically in the main() function
/// before runApp().
/// 
/// Example:
/// ```dart
/// void main() async {
///   WidgetsFlutterBinding.ensureInitialized();
///   await initializeFirebase();
///   runApp(MyApp());
/// }
/// ```
Future<void> initializeFirebase() async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}
