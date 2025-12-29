import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:quit_smoking_01/features/auth/login_screen.dart';
import 'package:quit_smoking_01/providers/auth_provider.dart';
import 'package:quit_smoking_01/data/repositories/user_repository.dart';

// Mock UserRepository
class MockUserRepository extends Mock implements UserRepository {
  @override
  Future<bool> login(String? username, String? password) async {
    if (username == 'testuser' && password == 'password123') {
      return true;
    }
    return false;
  }

  @override
  Future<bool> register(String? username, String? password) async {
    if (username == 'newuser') {
      return true;
    }
    return false;
  }
}

void main() {
  late MockUserRepository mockRepo;

  setUp(() {
    mockRepo = MockUserRepository();
  });

  testWidgets('LoginScreen shows login form by default', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });

  testWidgets('Toggling switches to Sign Up form', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    // Find the toggle button
    final toggleButton = find.text("Don't have an account? Sign Up");
    expect(toggleButton, findsOneWidget);

    await tester.tap(toggleButton);
    await tester.pump();

    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);
  });

  testWidgets('Empty fields show validation error', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    final loginButton = find.widgetWithText(ElevatedButton, 'Login');
    await tester.tap(loginButton);
    await tester.pump();

    expect(find.text('Please enter a username'), findsOneWidget);
    expect(find.text('Please enter a password'), findsOneWidget);
  });
}
