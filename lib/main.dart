import 'package:flutter/material.dart';
import 'package:skillspeak/pages/home_page.dart';
import 'package:skillspeak/pages/recording_page.dart';
import 'package:skillspeak/pages/results_page.dart';
import 'package:skillspeak/pages/history_page.dart';
import 'package:skillspeak/pages/settings_page.dart';
import 'package:skillspeak/pages/login_page.dart';
import 'package:skillspeak/pages/profile_page.dart';
import 'package:skillspeak/pages/admin_page.dart';
import 'package:skillspeak/pages/verification_page.dart';
import 'package:skillspeak/utils/app_state.dart';
import 'package:skillspeak/utils/auth_service.dart';
import 'package:skillspeak/utils/glass_components.dart';
import 'package:provider/provider.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthService()),
        ChangeNotifierProvider(create: (context) => AppState()),
      ],
      child: MaterialApp(
        title: 'Skillspeak',
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          primarySwatch: Colors.blue,
          scaffoldBackgroundColor: const Color(0xFF667EEA),
          visualDensity: VisualDensity.adaptivePlatformDensity,
          fontFamily: 'Arial', 
        ),
        home: AuthWrapper(),
        routes: {
          '/home': (context) => HomePage(),
          '/record': (context) => RecordingPage(),
          '/results': (context) => ResultsPage(),
          '/history': (context) => HistoryPage(),
          '/settings': (context) => SettingsPage(),
          '/login': (context) => LoginPage(),
          '/profile': (context) => ProfilePage(),
          '/admin': (context) => AdminPage(),
          '/verification': (context) {
            final Map<String, dynamic> args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
            return VerificationPage(
              email: args['email'],
              password: args['password'], 
              name: args['name'],
            );
          },
        },
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  @override
  _AuthWrapperState createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    
    return Container(
      decoration: const BoxDecoration(gradient: kBackgroundGradient),
      child: Consumer<AuthService>(
        builder: (context, authService, child) {
          if (authService.isLoading) {
            return const Scaffold(
              backgroundColor: Colors.transparent,
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 20),
                    Text('Authenticating...', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            );
          }
          
          if (authService.isLoggedIn) {
            return HomePage();
          } else {
            return LoginPage();
          }
        },
      ),
    );
  }
}