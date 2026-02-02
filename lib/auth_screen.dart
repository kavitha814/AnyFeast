import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'constants.dart';

enum AuthMode { phone, otp, emailSignIn, emailSignUp }

class AuthScreen extends StatefulWidget {
  final Function(String name) onLoginSuccess;
  final VoidCallback onBack;

  const AuthScreen({
    super.key,
    required this.onLoginSuccess,
    required this.onBack,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final FocusNode _otpFocusNode = FocusNode();

  // State to manage flow
  AuthMode _authMode = AuthMode.phone;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  void _sendOtp() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please enter your name")));
      return;
    }
    if (_phoneController.text.isNotEmpty) {
      if (_phoneController.text.length < 10) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please enter a valid phone number")),
        );
        return;
      }
      setState(() => _authMode = AuthMode.otp);
      // Auto-focus OTP field after transition
      Future.delayed(const Duration(milliseconds: 500), () {
        _otpFocusNode.requestFocus();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your phone number")),
      );
    }
  }

  void _verifyOtp() {
    if (_otpController.text.length == 6) {
      widget.onLoginSuccess(_nameController.text);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid 6-digit code")),
      );
    }
  }

  void _signInWithEmail() {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }
    // Mock validation success
    widget.onLoginSuccess("User");
  }

  void _signUpWithEmail() {
    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Passwords do not match")));
      return;
    }
    // Mock validation success
    widget.onLoginSuccess(_nameController.text);
  }

  void _handleBack() {
    setState(() {
      if (_authMode == AuthMode.otp) {
        _authMode = AuthMode.phone;
      } else if (_authMode == AuthMode.emailSignIn) {
        _authMode = AuthMode.phone;
      } else if (_authMode == AuthMode.emailSignUp) {
        _authMode = AuthMode.emailSignIn;
      } else {
        widget.onBack();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        _handleBack();
      },
      child: Scaffold(
        backgroundColor: kBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: kTextColor),
            onPressed: _handleBack,
          ),
        ),
        // Wrapped in SingleChildScrollView to prevent pixel overflow when keyboard opens
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: AnimatedSize(
              duration: const Duration(milliseconds: 300),
              alignment: Alignment.topCenter,
              curve: Curves.easeInOut,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                layoutBuilder: (currentChild, previousChildren) {
                  return Stack(
                    alignment: Alignment.topCenter,
                    children: <Widget>[
                      ...previousChildren,
                      if (currentChild != null) currentChild,
                    ],
                  );
                },
                transitionBuilder: (child, animation) {
                  // Direction Logic
                  Offset begin = Offset.zero;
                  final end = Offset.zero;

                  // Simple logic: if we are going "deeper" (phone -> otp/email), slide from right.
                  // If we are going "back" (otp/email -> phone), slide from left.
                  // Note: This logic can be complex with 4 states. Simplified for linear navigation feel.
                  // Real implementation would track previous state to decide direction.
                  // For now, assuming forward flow mostly pushes from right.

                  // Default
                  begin = const Offset(1.0, 0.0);

                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: begin,
                      end: end,
                    ).animate(animation),
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: _buildCurrentAuthWidget(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentAuthWidget() {
    switch (_authMode) {
      case AuthMode.phone:
        return _buildPhoneScreen();
      case AuthMode.otp:
        return _buildOtpScreen();
      case AuthMode.emailSignIn:
        return _buildEmailSignInScreen();
      case AuthMode.emailSignUp:
        return _buildEmailSignUpScreen();
    }
  }

  Widget _buildPhoneScreen() {
    return Column(
      key: const ValueKey("PhoneScreen"),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- HEADER: LOGO + APP NAME ---
        FadeInDown(
          duration: const Duration(milliseconds: 600),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/images/logo.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                "AnyFeast",
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: kTextColor,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 32),

        FadeInDown(
          child: Text(
            "Let's get started",
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: kTextColor,
            ),
          ),
        ),
        const SizedBox(height: 8),
        FadeInDown(
          delay: const Duration(milliseconds: 100),
          child: Text(
            "Enter your details to continue.",
            style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600]),
          ),
        ),
        const SizedBox(height: 32),

        // Name Input
        FadeInLeft(
          delay: const Duration(milliseconds: 150),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: _nameController,
              keyboardType: TextInputType.name,
              textCapitalization: TextCapitalization.words,
              style: GoogleFonts.poppins(fontSize: 16, color: Colors.black),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: "Full Name",
                hintStyle: GoogleFonts.poppins(color: Colors.grey.shade400),
                icon: Icon(Icons.person_outline, color: Colors.black),
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Phone Number Input
        FadeInLeft(
          delay: const Duration(milliseconds: 200),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Text(
                  "+91", // Default country code
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: kTextColor,
                  ),
                ),
                const SizedBox(width: 8),
                Container(height: 24, width: 1, color: Colors.grey.shade300),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    style: GoogleFonts.poppins(fontSize: 16, color: kTextColor),
                    decoration: InputDecoration(
                      counterText: "",
                      border: InputBorder.none,
                      hintText: "Phone Number",
                      hintStyle: GoogleFonts.poppins(
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Continue Button
        FadeInUp(
          delay: const Duration(milliseconds: 300),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _sendOtp,
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 5,
                shadowColor: kPrimaryColor.withOpacity(0.4),
              ),
              child: Text(
                "Let's Get Started",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 40),

        // Divider
        Row(
          children: [
            Expanded(child: Divider(color: Colors.grey.shade300)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Or continue with",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[500],
                ),
              ),
            ),
            Expanded(child: Divider(color: Colors.grey.shade300)),
          ],
        ),

        const SizedBox(height: 32),

        // Social Buttons (Google + Email)
        Row(
          children: [
            Expanded(
              child: FadeInUp(
                delay: const Duration(milliseconds: 400),
                child: OutlinedButton(
                  onPressed: () =>
                      widget.onLoginSuccess("User"), // Mock Google Login
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.g_mobiledata, size: 32, color: kTextColor),
                      const SizedBox(width: 8),
                      Text(
                        "Google",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: kTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: FadeInUp(
                delay: const Duration(milliseconds: 500),
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _authMode = AuthMode.emailSignIn;
                    });
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.email_outlined, size: 24, color: kTextColor),
                      const SizedBox(width: 8),
                      Text(
                        "Email",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: kTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 40),

        // Terms (Spacer removed)
        Center(
          child: Text(
            "By continuing, you agree to our Terms & Privacy Policy.",
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[400]),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildOtpScreen() {
    return Column(
      key: const ValueKey("OtpScreen"),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        FadeInDown(
          child: Text(
            "Verification Code",
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: kTextColor,
            ),
          ),
        ),
        const SizedBox(height: 8),
        FadeInDown(
          delay: const Duration(milliseconds: 100),
          child: Row(
            children: [
              Text(
                "We sent a code to ",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                "+91 ${_phoneController.text}",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: kTextColor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 48),

        // OTP Input implementation (Custom PinCode Field)
        Center(
          child: SizedBox(
            width: double.infinity,
            height: 60,
            child: Stack(
              children: [
                // Visual Boxes
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(6, (index) {
                    final text = _otpController.text;
                    final isFilled = index < text.length;

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 48,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isFilled
                              ? kPrimaryColor
                              : Colors.grey.shade300,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          isFilled && index < text.length ? text[index] : "",
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: kTextColor,
                          ),
                        ),
                      ),
                    );
                  }),
                ),

                // Hidden TextField for actual input
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.0,
                    child: TextField(
                      controller: _otpController,
                      focusNode: _otpFocusNode,
                      maxLength: 6,
                      keyboardType: TextInputType.number,
                      onChanged: (val) {
                        setState(() {});
                        if (val.length == 6) _verifyOtp();
                      },
                      decoration: const InputDecoration(counterText: ""),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 32),

        // Verify Button
        FadeInUp(
          delay: const Duration(milliseconds: 300),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _verifyOtp,
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 5,
                shadowColor: kPrimaryColor.withOpacity(0.4),
              ),
              child: Text(
                "Verify",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Resend Text
        Center(
          child: TextButton(
            onPressed: () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("Resending OTP...")));
            },
            child: Text(
              "Didn't receive code? Resend",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: kPrimaryColor,
              ),
            ),
          ),
        ),

        // Change Number Button
        Center(
          child: TextButton(
            onPressed: () {
              setState(() {
                _authMode = AuthMode.phone;
              });
            },
            child: Text(
              "Change Phone Number",
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmailSignInScreen() {
    return Column(
      key: const ValueKey("EmailSignIn"),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- HEADER: LOGO + APP NAME ---
        FadeInDown(
          duration: const Duration(milliseconds: 600),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/images/logo.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                "AnyFeast",
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: kTextColor,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 32),

        FadeInDown(
          child: Text(
            "Welcome Back",
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: kTextColor,
            ),
          ),
        ),
        const SizedBox(height: 8),
        FadeInDown(
          delay: const Duration(milliseconds: 100),
          child: Text(
            "Sign in to continue",
            style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600]),
          ),
        ),
        const SizedBox(height: 32),
        _buildTextField(
          "Email",
          _emailController,
          Icons.email_outlined,
          TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          "Password",
          _passwordController,
          Icons.lock_outline,
          TextInputType.visiblePassword,
          isObscure: true,
        ),
        const SizedBox(height: 24),
        FadeInUp(
          delay: const Duration(milliseconds: 300),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _signInWithEmail,
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 5,
              ),
              child: Text(
                "Sign In",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: TextButton(
            onPressed: () {
              setState(() {
                _authMode = AuthMode.emailSignUp;
              });
            },
            child: RichText(
              text: TextSpan(
                text: "Don't have an account? ",
                style: GoogleFonts.poppins(color: Colors.grey[600]),
                children: [
                  TextSpan(
                    text: "Sign Up",
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: kPrimaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmailSignUpScreen() {
    return Column(
      key: const ValueKey("EmailSignUp"),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- HEADER: LOGO + APP NAME ---
        FadeInDown(
          duration: const Duration(milliseconds: 600),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/images/logo.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                "AnyFeast",
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: kTextColor,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 32),

        FadeInDown(
          child: Text(
            "Create Account",
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: kTextColor,
            ),
          ),
        ),
        const SizedBox(height: 32),
        _buildTextField(
          "Full Name",
          _nameController,
          Icons.person_outline,
          TextInputType.name,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          "Email",
          _emailController,
          Icons.email_outlined,
          TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          "Password",
          _passwordController,
          Icons.lock_outline,
          TextInputType.visiblePassword,
          isObscure: true,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          "Confirm Password",
          _confirmPasswordController,
          Icons.lock_outline,
          TextInputType.visiblePassword,
          isObscure: true,
        ),

        const SizedBox(height: 24),
        FadeInUp(
          delay: const Duration(milliseconds: 300),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _signUpWithEmail,
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 5,
              ),
              child: Text(
                "Sign Up",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: TextButton(
            onPressed: () {
              setState(() {
                _authMode = AuthMode.emailSignIn;
              });
            },
            child: RichText(
              text: TextSpan(
                text: "Already have an account? ",
                style: GoogleFonts.poppins(color: Colors.grey[600]),
                children: [
                  TextSpan(
                    text: "Sign In",
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: kPrimaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    String hint,
    TextEditingController controller,
    IconData icon,
    TextInputType type, {
    bool isObscure = false,
  }) {
    return FadeInLeft(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          controller: controller,
          keyboardType: type,
          obscureText: isObscure,
          style: GoogleFonts.poppins(fontSize: 16, color: Colors.black),
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: hint,
            hintStyle: GoogleFonts.poppins(color: Colors.grey.shade400),
            icon: Icon(icon, color: Colors.black),
          ),
        ),
      ),
    );
  }
}
