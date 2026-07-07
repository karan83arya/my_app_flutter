import 'package:flutter/material.dart';
import 'package:my_app/src/core/api/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_app/src/features/auth/login_forget_password.dart';
import 'package:my_app/src/core/storage/secure_storage.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool rememberMe = false;
  bool obscurePassword = true;

  // 🔥 Validation states
  bool emailError = false;
  bool passwordError = false;
  String? emailErrorText;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // 🔥 Email validator
  bool isValidEmail(String email) {
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return regex.hasMatch(email);
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              "assets/images/bg2.jpeg",
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 40),

                Image.asset(
                  "assets/images/new.png",
                  height: 150,
                ),

                Expanded(
                  child: Align(
                    alignment: const Alignment(0, -0.7),
                    child: SingleChildScrollView(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: width < 600 ? width * 0.95 : 400,
                          ),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 10,
                                  offset: Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  "Login",
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 20),

                                // 🔥 EMAIL FIELD
                                TextField(
                                  controller: emailController,
                                  onChanged: (value) {
                                    setState(() {
                                      emailError = false;
                                      emailErrorText = null;
                                    });
                                  },
                                  decoration: InputDecoration(
                                    hintText: "Enter your email",
                                    prefixIcon: const Icon(Icons.email),
                                    filled: true,
                                    fillColor: Colors.grey[200],

                                    errorText:
                                        emailError ? emailErrorText : null,

                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: emailError
                                            ? Colors.red
                                            : Colors.transparent,
                                        width: 1.5,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: emailError
                                            ? Colors.red
                                            : Colors.blue,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 15),

                                // 🔥 PASSWORD FIELD
                                TextField(
                                  controller: passwordController,
                                  obscureText: obscurePassword,
                                  onChanged: (value) {
                                    setState(() {
                                      passwordError = false;
                                    });
                                  },
                                  decoration: InputDecoration(
                                    hintText: "Password",
                                    prefixIcon: const Icon(Icons.lock),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        obscurePassword
                                            ? Icons.visibility_off
                                            : Icons.visibility,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          obscurePassword =
                                              !obscurePassword;
                                        });
                                      },
                                    ),
                                    filled: true,
                                    fillColor: Colors.grey[200],

                                    errorText: passwordError
                                        ? "Password required"
                                        : null,

                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: passwordError
                                            ? Colors.red
                                            : Colors.transparent,
                                        width: 1.5,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: passwordError
                                            ? Colors.red
                                            : Colors.blue,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 10),

                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Checkbox(
                                          value: rememberMe,
                                          onChanged: (value) {
                                            setState(() {
                                              rememberMe = value!;
                                            });
                                          },
                                        ),
                                        const Text("Remember me"),
                                      ],
                                    ),
TextButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const ForgotPasswordScreen(),
      ),
    );
  },
  child: const Text("Forgot Password?"),
),
                                  ],
                                ),

                                const SizedBox(height: 10),

                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          const Color.fromARGB(
                                              255, 72, 135, 236),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () async {
                                      final email =
                                          emailController.text.trim();
                                      final password =
                                          passwordController.text.trim();

                                      setState(() {
                                        emailError = false;
                                        passwordError = false;
                                        emailErrorText = null;
                                      });

                                      bool isValid = true;

                                      // 🔥 EMAIL VALIDATION
                                      if (email.isEmpty) {
                                        emailError = true;
                                        emailErrorText =
                                            "Email required";
                                        isValid = false;
                                      } else if (!isValidEmail(email)) {
                                        emailError = true;
                                        emailErrorText =
                                            "Enter valid email";
                                        isValid = false;
                                      }

                                      // 🔥 PASSWORD VALIDATION
                                      if (password.isEmpty) {
                                        passwordError = true;
                                        isValid = false;
                                      }

                                      setState(() {});

                                      if (!isValid) return;

                                      try {
final response =
    await ApiService.login(email, password);

SharedPreferences prefs =
    await SharedPreferences.getInstance();

// ALWAYS SAVE TOKEN
await SecureStorage.saveToken(
  response['token'],
);

// SAVE USER ID
await prefs.setInt(
  'userId',
  response['userId'],
);

// ONLY EMAIL IF REMEMBER ME
if (rememberMe) {

  await prefs.setString(
    'email',
    email,
  );
}

Navigator.pushReplacementNamed(
  context,
  '/dashboard',
  arguments: response,
);
                                      } catch (e) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            backgroundColor: Colors.red,
                                            content: Text(
                                              e.toString(),
                                              style: const TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    child: const Text(
                                      "Login",
                                      style:
                                          TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
