import 'package:flutter/material.dart';
import 'package:instagram/models/user_model.dart';
import 'package:instagram/resources/auth_methods.dart';

class UserProvider with ChangeNotifier {
  final AuthMethods _authMethods = AuthMethods();
  UserModel? _userModel;

  UserModel? get getUser => _userModel;

  Future<void> refreshUser() async {
    UserModel user = await _authMethods.getUserData();
    _userModel = user;
    notifyListeners();
  }
}
