// // lib/Pages/login_page.dart
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../services/api_service.dart';
// import 'dashboard_page.dart';
//
// class LoginPage extends StatefulWidget {
//   @override
//   _LoginPageState createState() => _LoginPageState();
// }
//
// class _LoginPageState extends State<LoginPage> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _usernameCtrl = TextEditingController();
//   final TextEditingController _passwordCtrl = TextEditingController();
//   final TextEditingController _fromCtrl = TextEditingController();
//
//   bool _isLoading = false;
//   String _errorMessage = '';
//
//   final ApiService _apiService = ApiService(baseUrl: 'https://phmc.bitbison.in/appadapter_installer.asmx');
//
//   @override
//   void initState() {
//     super.initState();
//     _checkExistingLogin();
//   }
//
//   void _checkExistingLogin() async {
//     final prefs = await SharedPreferences.getInstance();
//     final token = prefs.getString('accessToken');
//
//     if (token != null && token.isNotEmpty) {
//       // User is already logged in, redirect to dashboard
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => DashboardPage()),
//         );
//       });
//     }
//   }
//
//   Future<void> _login() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     setState(() {
//       _isLoading = true;
//       _errorMessage = '';
//     });
//
//     try {
//       final token = await _apiService.login(
//         username: _usernameCtrl.text.trim(),
//         password: _passwordCtrl.text.trim(),
//       );
//
//       if (token != null) {
//         // Login successful
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => DashboardPage()),
//         );
//       } else {
//         setState(() {
//           _errorMessage = 'Login failed. Please check your credentials.';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _errorMessage = 'Login error: $e';
//       });
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: EdgeInsets.all(24),
//           child: Column(
//             children: [
//               // Header
//               SizedBox(height: 40),
//               Icon(
//                 Icons.agriculture,
//                 size: 80,
//                 color: Colors.teal,
//               ),
//               SizedBox(height: 16),
//               Text(
//                 'Pump Installation',
//                 style: TextStyle(
//                   fontSize: 28,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.teal[800],
//                 ),
//               ),
//               Text(
//                 'Management System',
//                 style: TextStyle(
//                   fontSize: 16,
//                   color: Colors.grey[600],
//                 ),
//               ),
//               SizedBox(height: 40),
//
//               // Login Form
//               Card(
//                 elevation: 4,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: Padding(
//                   padding: EdgeInsets.all(24),
//                   child: Form(
//                     key: _formKey,
//                     child: Column(
//                       children: [
//                         Text(
//                           'Login',
//                           style: TextStyle(
//                             fontSize: 24,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.teal[800],
//                           ),
//                         ),
//                         SizedBox(height: 24),
//
//                         // Username
//                         TextFormField(
//                           controller: _usernameCtrl,
//                           decoration: InputDecoration(
//                             labelText: 'Username',
//                             prefixIcon: Icon(Icons.person),
//                             border: OutlineInputBorder(),
//                           ),
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return 'Please enter username';
//                             }
//                             return null;
//                           },
//                         ),
//                         SizedBox(height: 16),
//
//                         // Password
//                         TextFormField(
//                           controller: _passwordCtrl,
//                           obscureText: true,
//                           decoration: InputDecoration(
//                             labelText: 'Password',
//                             prefixIcon: Icon(Icons.lock),
//                             border: OutlineInputBorder(),
//                           ),
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return 'Please enter password';
//                             }
//                             return null;
//                           },
//                         ),
//                         SizedBox(height: 16),
//
//                         // From Field (Editable text field)
//                         TextFormField(
//                           controller: _fromCtrl,
//                           decoration: InputDecoration(
//                             labelText: 'From',
//                             //prefixIcon: Icon(Icons.phone_android),
//                             border: OutlineInputBorder(),
//                             hintText: 'From',
//                           ),
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return 'Please enter source';
//                             }
//                             return null;
//                           },
//                           onChanged: (value) {
//                             // Optional: You can save the value as user types
//                           },
//                         ),
//                         SizedBox(height: 16),
//
//                         // Login Button
//                         SizedBox(
//                           width: double.infinity,
//                           height: 50,
//                           child: ElevatedButton(
//                             onPressed: _isLoading ? null : _login,
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.teal,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                             ),
//                             child: _isLoading
//                                 ? SizedBox(
//                               height: 20,
//                               width: 20,
//                               child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                               ),
//                             )
//                                 : Text(
//                               'Login',
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//
//               // Footer
//               SizedBox(height: 40),
//               // Text(
//               //   'PHMC Pump Installation System',
//               //   style: TextStyle(
//               //     color: Colors.grey[600],
//               //     fontSize: 14,
//               //   ),
//               // ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }


// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../services/api_service.dart';
// import 'dashboard_page.dart';
//
// class LoginPage extends StatefulWidget {
//   @override
//   _LoginPageState createState() => _LoginPageState();
// }
//
// class _LoginPageState extends State<LoginPage> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _usernameCtrl = TextEditingController();
//   final TextEditingController _passwordCtrl = TextEditingController();
//   final TextEditingController _fromCtrl = TextEditingController();
//
//   bool _isLoading = false;
//   String _errorMessage = '';
//
//   // Same color combination
//   final Color _orange = Color(0xFFFF9800);
//   final Color _lightBlue = Color(0xFFE3F2FD);
//
//   final ApiService _apiService = ApiService(baseUrl: 'https://phmc.bitbison.in/appadapter_installer.asmx');
//
//   @override
//   void initState() {
//     super.initState();
//     _checkExistingLogin();
//   }
//
//   // void _checkExistingLogin() async {
//   //   final prefs = await SharedPreferences.getInstance();
//   //   final token = prefs.getString('accessToken');
//   //
//   //   if (token != null && token.isNotEmpty) {
//   //     WidgetsBinding.instance.addPostFrameCallback((_) {
//   //       Navigator.pushReplacement(
//   //         context,
//   //         MaterialPageRoute(builder: (context) => DashboardPage()),
//   //       );
//   //     });
//   //   }
//   // }
//
//
//   void _checkExistingLogin() async {
//     final prefs = await SharedPreferences.getInstance();
//
//     final savedUser = prefs.getString('savedUsername');
//     final savedPass = prefs.getString('savedPassword');
//
//     // Always refresh token if credentials exist
//     if (savedUser != null && savedPass != null) {
//       try {
//         final newToken = await _apiService.login(
//           username: savedUser,
//           password: savedPass,
//         );
//
//         if (newToken != null) {
//           await prefs.setString('accessToken', newToken);
//           WidgetsBinding.instance.addPostFrameCallback((_) {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (_) => DashboardPage()),
//             );
//           });
//           return;
//         }
//       } catch (_) {}
//     }
//
//     // If token still exists allow entry
//     final token = prefs.getString('accessToken');
//     if (token != null && token.isNotEmpty) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (_) => DashboardPage()),
//         );
//       });
//     }
//   }
//
//   Future<void> _login() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     setState(() {
//       _isLoading = true;
//       _errorMessage = '';
//     });
//
//     try {
//       final token = await _apiService.login(
//         username: _usernameCtrl.text.trim(),
//         password: _passwordCtrl.text.trim(),
//       );
//
//       // if (token != null) {
//       //   // Login successful
//       //   Navigator.pushReplacement(
//       //     context,
//       //     MaterialPageRoute(builder: (context) => DashboardPage()),
//       //   );
//       // }
//       //
//       if (token != null && token.isNotEmpty) {
//         final prefs = await SharedPreferences.getInstance();
//
//         // Save actual user credentials
//         await prefs.setString('savedUsername', _usernameCtrl.text.trim());
//         await prefs.setString('savedPassword', _passwordCtrl.text.trim());
//         await prefs.setString('accessToken', token);
//
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => DashboardPage()),
//         );
//       }
//       else {
//         setState(() {
//           _errorMessage = 'Login failed. Please check your credentials.';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _errorMessage = 'Login error: $e';
//       });
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: _lightBlue,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: EdgeInsets.all(24),
//           child: Column(
//             children: [
//               // Header
//               SizedBox(height: 40),
//               Container(
//                 width: 100,
//                 height: 100,
//                 decoration: BoxDecoration(
//                   color: _orange.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(50),
//                   border: Border.all(color: _orange, width: 2),
//                 ),
//                 child: Icon(
//                   Icons.agriculture,
//                   size: 50,
//                   color: _orange,
//                 ),
//               ),
//               SizedBox(height: 16),
//               Text(
//                 'Pump Installation',
//                 style: TextStyle(
//                   fontSize: 28,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.black87,
//                 ),
//               ),
//               Text(
//                 'Management System',
//                 style: TextStyle(
//                   fontSize: 16,
//                   color: Colors.grey[700],
//                 ),
//               ),
//               SizedBox(height: 40),
//
//               // Login Form
//               Card(
//                 elevation: 8,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: Container(
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                       colors: [Colors.white, _lightBlue],
//                     ),
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   child: Padding(
//                     padding: EdgeInsets.all(24),
//                     child: Form(
//                       key: _formKey,
//                       child: Column(
//                         children: [
//                           Text(
//                             'Login',
//                             style: TextStyle(
//                               fontSize: 24,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.black87,
//                             ),
//                           ),
//                           SizedBox(height: 24),
//
//                           // Username
//                           TextFormField(
//                             controller: _usernameCtrl,
//                             decoration: InputDecoration(
//                               labelText: 'Username',
//                               labelStyle: TextStyle(color: Colors.grey[700]),
//                               prefixIcon: Icon(Icons.person, color: _orange),
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                                 borderSide: BorderSide(color: _orange.withOpacity(0.3)),
//                               ),
//                               focusedBorder: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                                 borderSide: BorderSide(color: _orange),
//                               ),
//                             ),
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return 'Please enter username';
//                               }
//                               return null;
//                             },
//                           ),
//                           SizedBox(height: 16),
//
//                           // Password
//                           TextFormField(
//                             controller: _passwordCtrl,
//                             obscureText: true,
//                             decoration: InputDecoration(
//                               labelText: 'Password',
//                               labelStyle: TextStyle(color: Colors.grey[700]),
//                               prefixIcon: Icon(Icons.lock, color: _orange),
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                                 borderSide: BorderSide(color: _orange.withOpacity(0.3)),
//                               ),
//                               focusedBorder: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                                 borderSide: BorderSide(color: _orange),
//                               ),
//                             ),
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return 'Please enter password';
//                               }
//                               return null;
//                             },
//                           ),
//                           SizedBox(height: 16),
//
//                           // From Field
//                           TextFormField(
//                             controller: _fromCtrl,
//                             decoration: InputDecoration(
//                               labelText: 'From',
//                               labelStyle: TextStyle(color: Colors.grey[700]),
//                               hintText: 'From',
//                               hintStyle: TextStyle(color: Colors.grey[500]),
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                                 borderSide: BorderSide(color: _orange.withOpacity(0.3)),
//                               ),
//                               focusedBorder: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                                 borderSide: BorderSide(color: _orange),
//                               ),
//                             ),
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return 'Please enter source';
//                               }
//                               return null;
//                             },
//                           ),
//                           SizedBox(height: 24),
//
//                           // Error Message
//                           if (_errorMessage.isNotEmpty)
//                             Container(
//                               width: double.infinity,
//                               padding: EdgeInsets.all(12),
//                               decoration: BoxDecoration(
//                                 color: Colors.red[50],
//                                 borderRadius: BorderRadius.circular(8),
//                                 border: Border.all(color: Colors.red),
//                               ),
//                               child: Text(
//                                 _errorMessage,
//                                 style: TextStyle(color: Colors.red),
//                                 textAlign: TextAlign.center,
//                               ),
//                             ),
//
//                           if (_errorMessage.isNotEmpty) SizedBox(height: 16),
//
//                           // Login Button
//                           SizedBox(
//                             width: double.infinity,
//                             height: 50,
//                             child: ElevatedButton(
//                               onPressed: _isLoading ? null : _login,
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: _orange,
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 elevation: 4,
//                               ),
//                               child: _isLoading
//                                   ? SizedBox(
//                                 height: 20,
//                                 width: 20,
//                                 child: CircularProgressIndicator(
//                                   strokeWidth: 2,
//                                   valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                                 ),
//                               )
//                                   : Text(
//                                 'Login',
//                                 style: TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.bold,
//                                   color: Colors.white,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }


// app_login_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dashboard_page.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _fromCtrl = TextEditingController();

  bool _isLoading = false;
  String _errorMessage = '';
  bool _obscurePassword = true;


  final Color _orange = Color(0xFFFF9800);
  final Color _lightBlue = Color(0xFFE3F2FD);

  final String baseUrl = 'https://phmc.bitbison.in/appadapter_installer.asmx';

  @override
  void initState() {
    super.initState();
    _checkExistingLogin();
  }

  void _checkExistingLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken');

    if (token != null && token.isNotEmpty) {
      // We still attempt a background refresh using stored credentials if available
      final storedUser = prefs.getString('username');
      final storedPass = prefs.getString('password');
      final storedFrom = prefs.getString('from') ?? 'Mobile';

      if (storedUser != null && storedPass != null) {
        final refreshed = await _loginApi(username: storedUser, password: storedPass, from: storedFrom);
        if (refreshed != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DashboardPage()));
          });
          return;
        }
      }

      // If refresh didn't happen, but token exists, still proceed (you can change behavior if you want forced re-login)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DashboardPage()));
      });
    }
  }

  Future<String?> _loginApi({
    required String username,
    required String password,
    required String from,
  }) async {
    final uri = Uri.parse(
        '$baseUrl/login?UserName=$username&Password=$password&From=${Uri.encodeComponent(from)}');

    final res = await http.get(uri);
    print('Login raw response: ${res.statusCode} ${res.body}');

    if (res.statusCode != 200) return null;

    try {
      final Map<String, dynamic> parsed = json.decode(res.body);

      if (parsed['Status'] != 'Success') {
        print("Login failed: Status != Success");
        return null;
      }

      // Extract token
      String? token;
      if (parsed.containsKey('Token') && parsed['Token'] is String) {
        token = parsed['Token'];
      } else {
        print("Login error: Token not found");
        return null;
      }

      // Save token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('accessToken', token!);

      // Extract ClientId
      String clientId = '';
      if (parsed.containsKey('Data') &&
          parsed['Data'] is List &&
          parsed['Data'].isNotEmpty &&
          parsed['Data'][0] is Map &&
          parsed['Data'][0].containsKey('ClientFId')) {
        clientId = parsed['Data'][0]['ClientFId'].toString();
      }

      await prefs.setString('clientId', clientId);

      print("Saved token: $token");
      print("Saved clientId: $clientId");

      return token;
    } catch (e) {
      print('Login parse error: $e');
      return null;
    }
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final username = _usernameCtrl.text.trim();
      final password = _passwordCtrl.text.trim();
      final from = 'Mobile';  // Hardcoded

      final token = await _loginApi(username: username, password: password, from: from);


      if (token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('username', username);
        await prefs.setString('password', password);


        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => DashboardPage()),
        );
      } else {
        setState(() {
          _errorMessage = 'Login failed. Please check your credentials.';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Login error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _lightBlue,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            children: [
              SizedBox(height: 40),
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: _orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(color: _orange, width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(50), // same as container for circular shape
                  child: Image.asset(
                    'assets/icon/watter.jpg',
                    fit: BoxFit.cover, // make image cover the container
                  ),
                ),
              ),

              SizedBox(height: 16),
              Text(
                'AI Powered Irrigation',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Text(
                'Management System',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 40),
              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.white, _lightBlue],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          Text(
                            'Login',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(height: 24),
                          TextFormField(
                            controller: _usernameCtrl,
                            decoration: InputDecoration(
                              labelText: 'Username',
                              prefixIcon: Icon(Icons.person, color: _orange),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter username';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 16),

                      TextFormField(
                      controller: _passwordCtrl,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: Icon(Icons.lock, color: _orange),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter password';
                        }
                        return null;
                      },
                    ),


                      SizedBox(height: 24),
                          if (_errorMessage.isNotEmpty)
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red[50],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.red),
                              ),
                              child: Text(
                                _errorMessage,
                                style: TextStyle(color: Colors.red),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          if (_errorMessage.isNotEmpty) SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _orange,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 4,
                              ),
                              child: _isLoading
                                  ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                                  : Text(
                                'Login',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
