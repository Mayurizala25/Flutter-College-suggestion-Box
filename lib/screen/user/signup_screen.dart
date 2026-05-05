import 'package:flutter/material.dart';
import 'auth_service.dart';
import '../../utils/app_routes.dart';
import '../../widgets/app_background.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();

  bool loading = false;
  int selectedRoleIndex = 0;

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  Future<void> signup() async {
    if (name.text.trim().isEmpty ||
        !email.text.contains('@') ||
        password.text.length < 6) {
      _showSnack("Fill all fields correctly");
      return;
    }

    if (password.text != confirmPassword.text) {
      _showSnack("Passwords do not match");
      return;
    }

    if (selectedRoleIndex != 0) {
      _showSnack("Only student signup allowed");
      return;
    }

    setState(() => loading = true);

    try {
      await AuthService().signup(
        name: name.text.trim(),
        email: email.text.trim(),
        password: password.text,
      );

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    } catch (e) {
      _showSnack("Signup Failed");
    }

    if (mounted) setState(() => loading = false);
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            children: [
              const SizedBox(height: 30),

              /// HEADER
              const Icon(
                Icons.lightbulb_outline,
                size: 50,
                color: Colors.white,
              ),
              const SizedBox(height: 10),
              const Text(
                "Create Account",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Text(
                "Join our community",
                style: TextStyle(color: Colors.white70),
              ),

              const SizedBox(height: 20),

              /// FORM BOX
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromRGBO(0, 0, 0, 0.18),
                      blurRadius: 24,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildRoleSelector(),
                    const SizedBox(height: 15),

                    _input(name, "Full Name", Icons.person),
                    _input(email, "Email", Icons.email),

                    _input(
                      password,
                      "Password",
                      Icons.lock,
                      isPassword: true,
                      obscure: obscurePassword,
                      onToggle: () {
                        setState(() => obscurePassword = !obscurePassword);
                      },
                    ),

                    _input(
                      confirmPassword,
                      "Confirm Password",
                      Icons.lock,
                      isPassword: true,
                      obscure: obscureConfirmPassword,
                      onToggle: () {
                        setState(
                          () =>
                              obscureConfirmPassword = !obscureConfirmPassword,
                        );
                      },
                    ),

                    const SizedBox(height: 20),

                    /// BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: loading ? null : signup,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF9E0000),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: const StadiumBorder(),
                          elevation: 8,
                          shadowColor: Colors.black45,
                        ),
                        child: loading
                            ? const CircularProgressIndicator(
                                color: Color(0xFF9E0000),
                              )
                            : const Text(
                                "Create Account",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    /// LOGIN LINK
                    GestureDetector(
                      onTap: () => Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.login,
                      ),
                      child: const Text(
                        "Already have account? Sign In",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              /// BACK BUTTON
              TextButton(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, AppRoutes.splash),
                child: const Text(
                  "Back to Home",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ROLE SELECTOR FIXED (NO OVERFLOW)
  Widget _buildRoleSelector() {
    return Row(
      children: [_role(0, "Student"), _role(1, "Admin"), _role(2, "Super")],
    );
  }

  Widget _role(int index, String label) {
    final isSelected = selectedRoleIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedRoleIndex = index),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFDECEC) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFFC62828)
                  : Colors.grey.shade300,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? const Color(0xFFC62828) : Colors.grey,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// INPUT FIELD FIXED
  Widget _input(
    TextEditingController controller,
    String hint,
    IconData icon, {
    bool isPassword = false,
    bool obscure = false,
    VoidCallback? onToggle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        obscureText: isPassword ? obscure : false,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(obscure ? Icons.visibility : Icons.visibility_off),
                  onPressed: onToggle,
                )
              : null,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
