import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:upwrkz/Utils/auth_user.dart';
import 'package:upwrkz/features/authentication/presentation/pages/otp_screen.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/localization/t.dart';
import '../../../../core/routes/smooth_route.dart';
import '../../../../core/session/session.dart';
import '../../../../core/widgets/buttons/dynamic_button.dart';
import '../../../../core/widgets/textfields/my_text_field.dart';
import '../../services/country_service.dart';
import '../../services/signup_service.dart';
import 'login.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController selectedCountryController =
      TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final FocusNode countryFocusNode = FocusNode();
  final FocusNode emailFocusNode = FocusNode();
  final FocusNode usernameFocusNode = FocusNode();

  bool isButtonEnabled = false;
  bool isFreelancer = true;
  bool isCheckingEmail = false;
  bool isCheckingUsername = false;
  bool emailAvailable = true;
  bool usernameAvailable = true;

  List<Map<String, dynamic>> countryList = [];
  Map<String, dynamic>? selectedCountry;
  bool isCountryLoading = true;

  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _countryOverlayEntry;
  bool _isDropdownOpen = false;
  BuildContext? _countryFieldContext;

  List<Map<String, dynamic>> filteredCountries = [];

  final SignupService _signupService = SignupService();
  final AuthUser _authUser = AuthUser();
  bool isLoading = false;

  bool isPasswordVisible = false;

  String? nameError;
  String? emailError;
  String? passwordError;
  String? usernameError;

  @override
  void initState() {
    super.initState();
    loadCountries();

    nameController.addListener(_validateForm);
    emailController.addListener(_validateForm);
    passwordController.addListener(_validateForm);
    usernameController.addListener(_validateForm);

    emailFocusNode.addListener(() {
      if (!emailFocusNode.hasFocus) {
        _validateFieldWithBackend("email");
      }
    });

    usernameFocusNode.addListener(() {
      if (!usernameFocusNode.hasFocus) {
        _validateFieldWithBackend("username");
      }
    });
  }

  Future<void> _validateFieldWithBackend(String field) async {
    final value = field == "email"
        ? emailController.text.trim()
        : usernameController.text.trim();

    if (value.isEmpty) return;
    if (field == "email" && !_isValidEmail(value)) return;

    setState(() {
      if (field == "email") isCheckingEmail = true;
      if (field == "username") isCheckingUsername = true;
    });

    // 🛡️ To check availability WITHOUT creating an account, 
    // we send a PARTIAL payload. The server will fail the signup
    // due to missing fields but will still report if the email/username exists.
    final data = await _authUser.callApi(
      method: "POST",
      api: "/signup",
      requireAuth: false,
      data: {
        field: value,
        "user_type": isFreelancer ? "F" : "E",
        "check_only": "1", // Hint for backend if supported, otherwise partial data will naturally fail signup
      },
    );

    setState(() {
      if (field == "email") isCheckingEmail = false;
      if (field == "username") isCheckingUsername = false;

      if (data != null && data["status"] == 0) {
        final errors = data["response"]?["errors"];
        if (errors is List && errors.isNotEmpty) {
          final firstError = errors.firstWhere(
            (e) => e["id"] == field,
            orElse: () => null,
          );

          if (firstError != null) {
            if (firstError["id"] == "email") {
              emailError = t('email_already_exists', fallback: "This email already exist");
              emailAvailable = false;
            } else if (firstError["id"] == "username") {
              usernameError = t('username_already_exists', fallback: "This username already exist");
              usernameAvailable = false;
            }
          } else {
            if (field == "email") emailAvailable = true;
            if (field == "username") usernameAvailable = true;
          }
        }
      } else {
        if (field == "email") emailAvailable = true;
        if (field == "username") usernameAvailable = true;
      }
      _validateForm();
    });
  }

  Future<void> loadCountries() async {
    final rawCountries = await CountryService.fetchCountries();

    countryList = rawCountries
        .where((c) {
          final name = c["country_name"] ?? c["name"];
          final iso2 = c["country_code_short"] ?? c["iso2"] ?? c["code"];

          return name != null &&
              name.toString().trim().isNotEmpty &&
              iso2 != null &&
              iso2.toString().length == 2;
        })
        .map((c) {
          final iso2 = c["country_code_short"] ?? c["iso2"] ?? c["code"];

          return {
            "country_name": c["country_name"] ?? c["name"],

            // ✅ 3-letter code (send to backend)
            "country_code": c["country_code"],

            // ✅ 2-letter code (flag only)
            "country_code_short": iso2,
          };
        })
        .toList();

    // Ensure signup starts with an empty country selection
    selectedCountry = null;
    selectedCountryController.clear();

    setState(() {
      isCountryLoading = false;
    });
  }

  @override
  void dispose() {
    _closeCountryDropdown();
    nameController.dispose();
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    selectedCountryController.dispose();
    countryFocusNode.dispose();
    emailFocusNode.dispose();
    usernameFocusNode.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    return RegExp(
      r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$",
    ).hasMatch(email);
  }

  // ✅ Max 3 words, each min 2 letters
  bool _isValidFullName(String name) {
    final trimmed = name.trim();
    return RegExp(r'^[A-Za-z]{2,}(?:\s[A-Za-z]{2,}){0,2}$').hasMatch(trimmed);
  }

  // ✅ Uppercase + number + special char
  bool _isValidPassword(String password) {
    return RegExp(r'^[A-Za-z\d]{6,}$').hasMatch(password);
  }

  void _validateForm() {
    setState(() {
      // FULL NAME - only show error if not empty but invalid
      if (nameController.text.isNotEmpty &&
          !_isValidFullName(nameController.text)) {
        nameError = t('enter_valid_name', fallback: "Enter a valid name");
      } else {
        nameError = null;
      }

      // EMAIL - only show error if not empty but invalid
      if (emailController.text.isNotEmpty &&
          !_isValidEmail(emailController.text)) {
        emailError = t(
          'enter_valid_email',
          fallback: "Enter a valid email address",
        );
        emailAvailable = true;
      } else if (emailAvailable == false) {
        // Keep backend error
      } else {
        emailError = null;
      }

      // USERNAME - for freelancers
      if (isFreelancer && usernameAvailable == false) {
        // Keep backend error
      } else {
        usernameError = null;
      }

      // PASSWORD - only show error if not empty but invalid
      if (passwordController.text.isNotEmpty &&
          !_isValidPassword(passwordController.text)) {
        passwordError = t(
          'password_requirement',
          fallback: "Min 6 characters, use only letters and numbers.",
        );
      } else {
        passwordError = null;
      }

      // Button is enabled only if:
      // - All fields are non-empty
      // - All fields are valid
      // - Country is selected
      // - Username is provided for freelancers
      bool isNameValid =
          nameController.text.isNotEmpty &&
          _isValidFullName(nameController.text);
      bool isEmailValid =
          emailController.text.isNotEmpty &&
          _isValidEmail(emailController.text);
      bool isPasswordValid =
          passwordController.text.isNotEmpty &&
          _isValidPassword(passwordController.text);
      bool isUsernameValid =
          !isFreelancer || usernameController.text.isNotEmpty;

      isButtonEnabled =
          isNameValid &&
          isEmailValid &&
          isPasswordValid &&
          selectedCountry != null &&
          isUsernameValid &&
          emailAvailable &&
          usernameAvailable &&
          !isCheckingEmail &&
          !isCheckingUsername;
    });
  }

  Future<void> _createAccount() async {
    if (!isButtonEnabled || isLoading) return;

    setState(() => isLoading = true);

    final data = await _signupService.signup(
      name: nameController.text.trim(),
      username: isFreelancer ? usernameController.text.trim() : null,
      email: emailController.text.trim(),
      password: passwordController.text,
      countryCode: selectedCountry?["country_code"] ?? "",
      isFreelancer: isFreelancer,
    );

    setState(() => isLoading = false);

    if (data != null && data["status"] == 1) {
      // ✅ PRINT OTP IN CONSOLE
      final otp = data["response"]?["code"];
      if (otp != null) {
        debugPrint("🔐 OTP FROM SIGNUP: $otp");
      } else {
        debugPrint("❌ OTP not found in response");
      }

      final memberId = data["response"]["data"]["member_id"].toString();

      Navigator.push(
        context,
        smoothRoute(
          OtpScreen(
            memberId: memberId,
            isFreelancer: isFreelancer,
            name: nameController.text.trim(),
            countryCode: selectedCountry?["country_code"] ?? "",
            countryName: selectedCountry?["country_name"] ?? "",
          ),
        ),
      );
    } else {
      String errorMessage = t(
        'signup_failed',
        fallback: "Signup failed. Try again",
      );

      final errors = data?["response"]?["errors"];
      if (errors is List && errors.isNotEmpty) {
        final firstError = errors.first;
        errorMessage = firstError["message"] ?? errorMessage;

        // If email already exists, show it under the email field
        if (firstError["id"] == "email") {
          setState(() {
            emailError = t('email_already_exists', fallback: "This email already exist");
            emailAvailable = false;
          });
        }
        // If username already exists, show it under the username field
        if (firstError["id"] == "username") {
          setState(() {
            usernameError = t('username_already_exists', fallback: "This username already exist");
            usernameAvailable = false;
          });
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            errorMessage,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(15, 5, 15, 0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _backButton(),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    t('sign_up', fallback: "Sign Up"),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),

                const SizedBox(height: 10),
                Text(
                  t(
                    'signup_description',
                    fallback:
                        "Create a new account to get started and enjoy seamless access to your account",
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 30),

                _userTypeTabs(),

                const SizedBox(height: 15),

                MyTextField(
                  controller: nameController,
                  label: t('full_name', fallback: "Full Name"),
                  prefixIcon: Icons.person,
                  keyboardType: TextInputType.name,
                  textCapitalization: TextCapitalization.words,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z\s]")),
                  ],
                  isError: nameError != null,
                  errorText: nameError,
                  onChanged: (_) => _validateForm(),
                ),

                const SizedBox(height: 15),

                MyTextField(
                  controller: emailController,
                  focusNode: emailFocusNode,
                  label: t('email_address', fallback: "Email Address"),
                  prefixIcon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  isError: emailError != null,
                  errorText: emailError,
                  onChanged: (_) {
                    if (!emailAvailable) {
                      setState(() => emailAvailable = true);
                    }
                    _validateForm();
                  },
                ),

                const SizedBox(height: 15),
                if (isFreelancer) ...[
                  MyTextField(
                    controller: usernameController,
                    focusNode: usernameFocusNode,
                    label: t('username', fallback: "Username"),
                    prefixIcon: Icons.person,
                    isError: usernameError != null,
                    errorText: usernameError,
                    onChanged: (_) {
                      if (!usernameAvailable) {
                        setState(() => usernameAvailable = true);
                      }
                      _validateForm();
                    },
                  ),
                  const SizedBox(height: 15),
                ],

                MyTextField(
                  controller: passwordController,
                  label: t('create_password', fallback: "Create Password"),
                  prefixIcon: Icons.lock,
                  obscureText: !isPasswordVisible,
                  suffixIcon: isPasswordVisible
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  onSuffixTap: () {
                    setState(() => isPasswordVisible = !isPasswordVisible);
                  },
                  isError: passwordError != null,
                  errorText: passwordError,
                  onChanged: (_) => _validateForm(),
                ),

                const SizedBox(height: 15),

                countryDropdown(),

                const SizedBox(height: 30),

                DynamicButton(
                  text: t('get_otp', fallback: "Get OTP"),
                  isLoading: isLoading,
                  isEnabled: isButtonEnabled && !isLoading,
                  onPressed: _createAccount,
                ),

                const SizedBox(height: 15),

                _loginText(),

                const SizedBox(height: 20),
                Divider(thickness: 1, color: Colors.black12),
                const SizedBox(height: 15),

                Center(
                  child: Text(
                    t('or_continue_with', fallback: "Or continue with"),
                    style: const TextStyle(color: AppColors.subtitleColor),
                  ),
                ),

                const SizedBox(height: 15),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _socialButton('assets/images/facebook.png'),
                    const SizedBox(width: 15),
                    _socialButton('assets/images/google.png'),
                  ],
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------- UI COMPONENTS ----------------------

  Widget _backButton() {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 0),
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Padding(
            padding: EdgeInsetsDirectional.only(start: 6),
            child: Icon(Icons.arrow_back_ios, size: 18, color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _userTypeTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        children: [
          _tabButton(
            t('freelancer', fallback: "Freelancer"),
            Icons.engineering,
            true,
          ),
          const SizedBox(width: 6),
          _tabButton(
            t('employer', fallback: "Employer"),
            Icons.business_center,
            false,
          ),
        ],
      ),
    );
  }

  Widget _tabButton(String label, IconData icon, bool freelancerTab) {
    final active = freelancerTab == isFreelancer;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            isFreelancer = freelancerTab;

            if (!isFreelancer) {
              usernameController.clear();
            }

            // ✅ Force revalidation after tab switch
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _validateForm();
            });
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active
                ? (freelancerTab ? AppColors.primary : AppColors.primary)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: active ? Colors.white : Colors.black87,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _loginText() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          t('already_have_account', fallback: "Already have an account? "),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        GestureDetector(
          onTap: () {
            Navigator.pushReplacement(context, smoothRoute(const Login()));
          },
          child: Text(
            t('sign_in', fallback: "Sign In"),
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _socialButton(String asset) {
    return Container(
      height: 40,
      width: 40,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Image.asset(asset),
    );
  }

  Widget countryDropdown() {
    if (isCountryLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    return Builder(
      builder: (fieldContext) {
        _countryFieldContext = fieldContext; // always up-to-date reference
        return CompositedTransformTarget(
          link: _layerLink,
          child: TextField(
            controller: selectedCountryController,
            focusNode: countryFocusNode,
            readOnly: false,
            cursorHeight: 18,
            cursorColor: Colors.grey,
            scrollPadding: const EdgeInsets.only(bottom: 300),
            magnifierConfiguration: TextMagnifierConfiguration.disabled,
            decoration: InputDecoration(
              prefixIcon: const Icon(
                Icons.public,
                color: Colors.grey,
                size: 18,
              ),
              suffixIcon: const Icon(
                Icons.arrow_drop_down,
                color: Colors.grey,
                size: 24,
              ),
              hintText: t('select_country', fallback: "Select Country"),
              hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(color: Colors.black12, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(color: Colors.black12, width: 1),
              ),
            ),

            onTap: () {
              if (_isDropdownOpen) {
                _closeCountryDropdown();
              } else {
                _showCountryDropdown(fieldContext);
              }
            },

            onChanged: (value) {
              _filterCountries(value);
              if (!_isDropdownOpen) {
                _showCountryDropdown(fieldContext);
              } else {
                // Refresh overlay with filtered results
                _countryOverlayEntry?.markNeedsBuild();
              }
            },
          ),
        );
      },
    );
  }

  void _filterCountries(String query) {
    setState(() {
      filteredCountries = countryList.where((c) {
        final name = c["country_name"];
        if (name == null) return false;
        return name.toString().toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  void _closeCountryDropdown() {
    _countryOverlayEntry?.remove();
    _countryOverlayEntry = null;
    if (mounted) {
      setState(() => _isDropdownOpen = false);
      FocusScope.of(context).unfocus();
    }
  }

  void _showCountryDropdown(BuildContext context) {
    _countryOverlayEntry?.remove();
    _countryOverlayEntry = null;
    setState(() => _isDropdownOpen = true);
    final ScrollController _scrollController = ScrollController();

    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    // Show full list if query is empty, otherwise keep filtered results (even if empty)
    if (selectedCountryController.text.isEmpty) {
      filteredCountries = countryList;
    }

    _countryOverlayEntry = OverlayEntry(
      builder: (overlayContext) {
        const dropdownHeight = 200.0;
        final keyboardHeight = MediaQuery.of(overlayContext).viewInsets.bottom;
        final screenHeight = MediaQuery.of(overlayContext).size.height;

        // Compute vertical offset dynamically (accounts for keyboard)
        double verticalOffset = size.height + 6;
        final fieldBox = _countryFieldContext?.findRenderObject() as RenderBox?;
        if (fieldBox != null && fieldBox.attached) {
          final currentPos = fieldBox.localToGlobal(Offset.zero);
          final fieldBottom = currentPos.dy + fieldBox.size.height;
          final dropdownBottom = fieldBottom + 6 + dropdownHeight;
          final availableBottom = screenHeight - keyboardHeight - 8;
          if (dropdownBottom > availableBottom) {
            verticalOffset =
                size.height + 6 - (dropdownBottom - availableBottom);
          }
        }

        return Stack(
          children: [
            // Transparent barrier to detect outside taps
            Positioned.fill(
              child: GestureDetector(
                onTap: _closeCountryDropdown,
                behavior: HitTestBehavior.translucent,
                child: const SizedBox.expand(),
              ),
            ),
            Positioned(
              width: size.width,
              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: Offset(0, verticalOffset),
                child: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 240,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Scrollbar(
                      controller: _scrollController,
                      thumbVisibility: true,
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: EdgeInsets.zero,
                        itemCount: filteredCountries.isEmpty ? 1 : filteredCountries.length,
                        itemBuilder: (context, index) {
                          if (filteredCountries.isEmpty) {
                            return const ListTile(
                              title: Text(
                                "No matches found",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            );
                          }
                          final country = filteredCountries[index];
                          final countryName =
                              country["country_name"]?.toString() ?? "";
                          final code =
                              country["country_code_short"]?.toString() ?? "";

                          return ListTile(
                            leading: code.length == 2
                                ? SizedBox(
                                    width: 28,
                                    height: 20,
                                    child: CountryFlag.fromCountryCode(
                                      code.toUpperCase(),
                                    ),
                                  )
                                : const SizedBox(width: 28),

                            title: Text(
                              countryName.isNotEmpty
                                  ? countryName
                                  : t(
                                      'unknown_country',
                                      fallback: "Unknown Country",
                                    ),
                            ),

                            onTap: countryName.isEmpty
                                ? null
                                : () {
                                    selectedCountryController.text =
                                        countryName;
                                    selectedCountry = country;
                                    _closeCountryDropdown();
                                    _validateForm();
                                  },
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context).insert(_countryOverlayEntry!);
  }

  Map<String, dynamic>? findCountryByCode(String iso3Code) {
    try {
      return countryList.firstWhere(
        (c) =>
            c["country_code"] != null &&
            c["country_code"].toString().toUpperCase() ==
                iso3Code.toUpperCase(),
      );
    } catch (_) {
      return null;
    }
  }
}
