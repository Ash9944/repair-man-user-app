import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:repair_man_test/common/secureStorage.dart';
import 'package:repair_man_test/common/snackbar.dart';
import 'package:repair_man_test/models/user.model.dart';
import 'package:repair_man_test/pages/HomeBottomNavigation.dart';
import 'package:repair_man_test/pages/Login.dart';
import 'package:repair_man_test/pages/UserDetailsForm.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  AuthWrapperState createState() => AuthWrapperState();
}

class AuthWrapperState extends State<AuthWrapper> {
  bool _isAuthenticated = false;
  bool _isLoading = true; // <-- Added loading flag
  User? _user;

  @override
  void initState() {
    super.initState();
    _checkAuthentication();
  }

  Future<void> _checkAuthentication() async {
    try {
      String? token = await SecureCache.read('token');
      String? cachedUser = await SecureCache.read('userDetails');

      _user = User.fromJson(jsonDecode(cachedUser!));
    
      if (token!.isNotEmpty && _user != null) {
        setState(() {
          _isAuthenticated = true;
        });
      }
    } catch (e) {
      AppSnackbar.error(context, 'Auth check failed: $e');
    } finally {
      // <-- Mark loading done no matter what
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _onLoginSuccess(String token, User userDetails) async {
    try {
      await SecureCache.save('token', token);
      await SecureCache.save('userDetails', jsonEncode(userDetails));

      setState(() {
        _isAuthenticated = true;
        _user = userDetails;
      });
    } catch (e) {
      setState(() {
        _isAuthenticated = false;
        _user = null;
      });
      AppSnackbar.error(context, e.toString());
    }
  }

  Future<void> updateUserCache(User userDetails) async {
    await SecureCache.save('userDetails', jsonEncode(userDetails));
    setState(() {
      _user = userDetails;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF05050A),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFFFFC107),
            strokeWidth: 2,
          ),
        ),
      );
    }

    if (!_isAuthenticated && _user == null) {
      return Login(onLoginSucess: _onLoginSuccess);
    } else if (_isAuthenticated && (_user?.email == null)) {
      return UserDetailsScreen(updateUserCache: updateUserCache);
    } else {
      return const HomeBottomNavigation();
    }
  }
}
