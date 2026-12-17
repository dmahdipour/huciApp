import 'app_language.dart';
import 'incomes_data.dart';
export 'app_language.dart';
export 'incomes_data.dart';

class AppLocalizations {
  final AppLanguage language;

  AppLocalizations(this.language);

  static AppLocalizations of(AppLanguage lang) => AppLocalizations(lang);

  // ── EXISTING TRANSLATIONS ───
  String get welcomeTitle => switch (language) {
    AppLanguage.en => 'Welcome to HUCI!',
    AppLanguage.fr => 'Bienvenue sur HUCI !',
    AppLanguage.fa => 'به HUCI خوش آمدید!',
  };

  String get dontShowAgain => switch (language) {
    AppLanguage.en => "Don't show this message again",
    AppLanguage.fr => 'Ne plus afficher ce message',
    AppLanguage.fa => 'دیگر این پیام را نشان نده',
  };

  String get gotIt => switch (language) {
    AppLanguage.en => 'Got it!',
    AppLanguage.fr => 'Compris !',
    AppLanguage.fa => 'فهمیدم!',
  };

  String get guideText => switch (language) {
    AppLanguage.en => _englishGuide,
    AppLanguage.fr => _frenchGuide,
    AppLanguage.fa => _persianGuide,
  };

  String get guideImagePath => switch (language) {
    AppLanguage.en => 'assets/img/GameGuideEnglish.jpeg',
    AppLanguage.fr => 'assets/img/GameGuideFrench.jpeg',
    AppLanguage.fa => 'assets/img/GameGuidePersian.jpeg',
  };

  // Referral screen
  String get friendsAndReferral => switch (language) {
    AppLanguage.en => 'Friends & Referral',
    AppLanguage.fr => 'Amis et Parrainage',
    AppLanguage.fa => 'دوستان و دعوت',
  };

  String get share => switch (language) {
    AppLanguage.en => 'Share',
    AppLanguage.fr => 'Partager',
    AppLanguage.fa => 'به اشتراک‌گذاری',
  };

  String get inviteFriendsEarnRewards => switch (language) {
    AppLanguage.en => 'Invite friends and earn rewards',
    AppLanguage.fr => 'Invitez des amis et gagnez des recompenses',
    AppLanguage.fa => 'دوستان خود را دعوت کنید و پاداش بگیرید',
  };

  String get myReferralCode => switch (language) {
    AppLanguage.en => 'My Referral Code:',
    AppLanguage.fr => 'Mon code de parrainage :',
    AppLanguage.fa => 'کد دعوت من:',
  };

  String get referralCodeCopied => switch (language) {
    AppLanguage.en => 'Referral code copied!',
    AppLanguage.fr => 'Code de parrainage copie !',
    AppLanguage.fa => 'کد دعوت کپی شد!',
  };

  String get joinHuciUsingMyReferralCode => switch (language) {
    AppLanguage.en => 'Join HUCI using my referral code:',
    AppLanguage.fr => 'Rejoignez HUCI en utilisant mon code de parrainage :',
    AppLanguage.fa => 'با استفاده از کد دعوت من به HUCI بپیوندید:',
  };

  String getPercentFromScore(String percent) => switch (language) {
    AppLanguage.en => 'Get $percent% from each individual\'s score',
    AppLanguage.fr => 'Obtenez $percent% du score de chaque personne',
    AppLanguage.fa => '$percent٪ از امتیاز هر فرد را دریافت کنید',
  };

  String get referralBenefitUnavailable => switch (language) {
    AppLanguage.en => 'Benefit percentage currently unavailable',
    AppLanguage.fr => 'Pourcentage de avantage actuellement indisponible',
    AppLanguage.fa => 'درصد پاداش در حال حاضر در دسترس نیست',
  };

  String get yourReferralStats => switch (language) {
    AppLanguage.en => 'Your Referral Stats',
    AppLanguage.fr => 'Vos statistiques de parrainage',
    AppLanguage.fa => 'آمار دعوت شما',
  };

  String get totalReferrals => switch (language) {
    AppLanguage.en => 'Total Referrals',
    AppLanguage.fr => 'Total des parrainages',
    AppLanguage.fa => 'مجموع دعوت‌ها',
  };

  String get totalEarned => switch (language) {
    AppLanguage.en => 'Total Earned',
    AppLanguage.fr => 'Total gagne',
    AppLanguage.fa => 'مجموع درآمد',
  };

  String get noReferrals => switch (language) {
    AppLanguage.en => 'No referrals yet',
    AppLanguage.fr => 'Aucun parrainage pour l\'instant',
    AppLanguage.fa => 'هیچ دوستی ندارید',
  };

  String get noReferralsDescription => switch (language) {
    AppLanguage.en => 'Invite friends to see them here',
    AppLanguage.fr => 'Invitez des amis pour les voir ici',
    AppLanguage.fa => 'دوستان خود را دعوت کنید تا آنها را در اینجا ببینید',
  };

  // ─── NEW AUTH TRANSLATIONS ──

  String get welcomeBack => switch (language) {
    AppLanguage.en => 'Welcome Back!',
    AppLanguage.fr => 'Bon retour !',
    AppLanguage.fa => 'خوش آمدید!',
  };

  String get joinCipher => switch (language) {
    AppLanguage.en => 'Join the Cipher',
    AppLanguage.fr => 'Rejoignez le Cipher',
    AppLanguage.fa => 'به HumanCipher بپیوندید',
  };

  String get loginContinue => switch (language) {
    AppLanguage.en => 'Login to continue your journey',
    AppLanguage.fr => 'Connectez-vous pour continuer votre voyage',
    AppLanguage.fa => 'برای ادامه سفر خود وارد شوید',
  };

  String get createAccount => switch (language) {
    AppLanguage.en => 'Create your account to start',
    AppLanguage.fr => 'Créez votre compte pour commencer',
    AppLanguage.fa => 'حساب کاربری خود را ایجاد کنید',
  };

  String get login => switch (language) {
    AppLanguage.en => 'Login',
    AppLanguage.fr => 'Connexion',
    AppLanguage.fa => 'ورود',
  };

  String get signup => switch (language) {
    AppLanguage.en => 'Signup',
    AppLanguage.fr => "S'inscrire",
    AppLanguage.fa => 'ثبت‌نام',
  };

  String get emailOrUsername => switch (language) {
    AppLanguage.en => 'Email or Username',
    AppLanguage.fr => 'Email ou Nom d\'utilisateur',
    AppLanguage.fa => 'ایمیل یا نام کاربری',
  };

  String get password => switch (language) {
    AppLanguage.en => 'Password',
    AppLanguage.fr => 'Mot de passe',
    AppLanguage.fa => 'رمز عبور',
  };

  String get forgotPassword => switch (language) {
    AppLanguage.en => 'Forgot Password?',
    AppLanguage.fr => 'Mot de passe oublié ?',
    AppLanguage.fa => 'رمز عبور را فراموش کرده‌اید؟',
  };

  String get username => switch (language) {
    AppLanguage.en => 'Username',
    AppLanguage.fr => 'Nom d\'utilisateur',
    AppLanguage.fa => 'نام کاربری',
  };

  String get email => switch (language) {
    AppLanguage.en => 'Email',
    AppLanguage.fr => 'Email',
    AppLanguage.fa => 'ایمیل',
  };

  String get referralCode => switch (language) {
    AppLanguage.en => 'Referral Code (Optional)',
    AppLanguage.fr => 'Code de parrainage (Optionnel)',
    AppLanguage.fa => 'کد معرف (اختیاری)',
  };

  String get verifyEmail => switch (language) {
    AppLanguage.en => 'Verify Your Email',
    AppLanguage.fr => 'Vérifiez votre email',
    AppLanguage.fa => 'تأیید ایمیل',
  };

  String get verificationSent => switch (language) {
    AppLanguage.en => 'We\'ve sent a code to your email:',
    AppLanguage.fr => 'Nous avons envoyé un code de vérification à :',
    AppLanguage.fa => 'یک کد به ایمیلتان ارسال کردیم:',
  };

  String get verify => switch (language) {
    AppLanguage.en => 'Verify Email',
    AppLanguage.fr => 'Vérifier l\'email',
    AppLanguage.fa => 'تأیید ایمیل',
  };

  String get checkSpamHint => switch (language) {
    AppLanguage.en => "Can't see the email? Check your Spam / Junk folder.",
    AppLanguage.fr =>
      "Vous ne voyez pas l'e-mail ? Vérifiez le dossier Spam / Courrier indésirable.",
    AppLanguage.fa => 'ایمیل را نمی‌بینید؟ پوشه اسپم (هرزنامه) را بررسی کنید.',
  };

  String get resendCode => switch (language) {
    AppLanguage.en => 'Resend Code',
    AppLanguage.fr => 'Renvoyer le code',
    AppLanguage.fa => 'ارسال مجدد کد',
  };

  String get logout => switch (language) {
    AppLanguage.en => 'Logout',
    AppLanguage.fr => 'Déconnexion',
    AppLanguage.fa => 'خروج',
  };

  String get logoutConfirm => switch (language) {
    AppLanguage.en => 'Are you sure you want to logout?',
    AppLanguage.fr => 'Êtes-vous sûr de vouloir vous déconnecter ?',
    AppLanguage.fa => 'آیا مطمئن هستید می‌خواهید خارج شوید؟',
  };

  String get cancel => switch (language) {
    AppLanguage.en => 'Cancel',
    AppLanguage.fr => 'Annuler',
    AppLanguage.fa => 'لغو',
  };

  String get online => switch (language) {
    AppLanguage.en => 'Online',
    AppLanguage.fr => 'En ligne',
    AppLanguage.fa => 'آنلاین',
  };

  static const _monthNames = [
    '',
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  // String memberSinceDate(DateTime? date) {
  //   if (date == null) return '';

  //   // Using a simple format for now. Can be expanded with intl package if needed.
  //   final formattedDate =
  //       "${date.day} ${AppLocalizations._monthNames[date.month]} ${date.year}";
  //   return switch (language) {
  //     AppLanguage.en => 'Member since $formattedDate',
  //     AppLanguage.fr => 'Membre depuis le $formattedDate',
  //     AppLanguage.fa => 'عضویت از $formattedDate',
  //   };
  // }

  // ─── ERROR MESSAGES ───

  String get userNotFound => switch (language) {
    AppLanguage.en =>
      'User not found!\n\nPlease check your credentials or create a new account.',
    AppLanguage.fr =>
      'Utilisateur non trouvé !\n\nVeuillez vérifier vos identifiants ou créer un nouveau compte.',
    AppLanguage.fa =>
      'کاربری یافت نشد!\n\nلطفاً مشخصات خود را بررسی کنید یا حساب جدید ایجاد کنید.',
  };

  String get incorrectPassword => switch (language) {
    AppLanguage.en =>
      'Incorrect password!\n\nPlease try again or use "Forgot Password" to reset it.',
    AppLanguage.fr =>
      'Mot de passe incorrect !\n\nVeuillez réessayer ou utiliser "Mot de passe oublié" pour le réinitialiser.',
    AppLanguage.fa =>
      'رمز عبور اشتباه است!\n\nلطفاً دوباره تلاش کنید یا از "فراموشی رمز" استفاده کنید.',
  };

  String get genericAuthError => switch (language) {
    AppLanguage.en => 'Something went wrong. Please try again.',
    AppLanguage.fr => 'Une erreur est survenue. Veuillez réessayer.',
    AppLanguage.fa => 'مشکلی پیش آمده است. لطفاً دوباره تلاش کنید.',
  };

  String get emailRegistered => switch (language) {
    AppLanguage.en =>
      'This email is already registered!\n\nTry logging in or use "Forgot Password" to reset your password.',
    AppLanguage.fr =>
      'Cet email est déjà enregistré !\n\nEssayez de vous connecter ou utilisez "Mot de passe oublié" pour réinitialiser votre mot de passe.',
    AppLanguage.fa =>
      'این ایمیل قبلاً ثبت‌نام شده است!\n\nوارد شوید یا از "فراموشی رمز" استفاده کنید.',
  };

  String get usernameTaken => switch (language) {
    AppLanguage.en =>
      'This username is already taken!\n\nPlease choose a different username.',
    AppLanguage.fr =>
      'Ce nom d\'utilisateur est déjà pris !\n\nVeuillez choisir un nom d\'utilisateur différent.',
    AppLanguage.fa =>
      'این نام کاربری قبلاً انتخاب شده است!\n\nلطفاً نام دیگری انتخاب کنید.',
  };

  String get accountCreated => switch (language) {
    AppLanguage.en => 'Account created! Please verify your email.',
    AppLanguage.fr => 'Compte créé ! Veuillez vérifier votre email.',
    AppLanguage.fa => 'حساب ایجاد شد! لطفاً ایمیل خود را تأیید کنید.',
  };

  String get emailVerified => switch (language) {
    AppLanguage.en => 'Email verified successfully!',
    AppLanguage.fr => 'Email vérifié avec succès !',
    AppLanguage.fa => 'ایمیل با موفقیت تأیید شد!',
  };

  String get invalidCode => switch (language) {
    AppLanguage.en => 'Invalid verification code',
    AppLanguage.fr => 'Code de vérification invalide',
    AppLanguage.fa => 'کد تأیید نامعتبر است',
  };

  // ─── VALIDATION MESSAGES ───

  String get enterEmailUsername => switch (language) {
    AppLanguage.en => 'Please enter your email or username',
    AppLanguage.fr => 'Veuillez entrer votre email ou nom d\'utilisateur',
    AppLanguage.fa => 'لطفاً ایمیل یا نام کاربری خود را وارد کنید',
  };

  String get validEmailUsername => switch (language) {
    AppLanguage.en => 'Please enter a valid email or username',
    AppLanguage.fr => 'Veuillez entrer un email ou nom d\'utilisateur valide',
    AppLanguage.fa => 'لطفاً یک ایمیل یا نام کاربری معتبر وارد کنید',
  };

  String get enterPassword => switch (language) {
    AppLanguage.en => 'Please enter your password',
    AppLanguage.fr => 'Veuillez entrer votre mot de passe',
    AppLanguage.fa => 'لطفاً رمز عبور خود را وارد کنید',
  };

  String get enterUsername => switch (language) {
    AppLanguage.en => 'Please enter a username',
    AppLanguage.fr => 'Veuillez entrer un nom d\'utilisateur',
    AppLanguage.fa => 'لطفاً نام کاربری وارد کنید',
  };

  String get usernameMinLength => switch (language) {
    AppLanguage.en => 'Username must be at least 3 characters',
    AppLanguage.fr =>
      'Le nom d\'utilisateur doit contenir au moins 3 caractères',
    AppLanguage.fa => 'نام کاربری باید حداقل ۳ کاراکتر باشد',
  };

  String get enterEmail => switch (language) {
    AppLanguage.en => 'Please enter an email',
    AppLanguage.fr => 'Veuillez entrer un email',
    AppLanguage.fa => 'لطفاً ایمیل وارد کنید',
  };

  String get validEmail => switch (language) {
    AppLanguage.en => 'Please enter a valid email address',
    AppLanguage.fr => 'Veuillez entrer une adresse email valide',
    AppLanguage.fa => 'لطفاً یک آدرس ایمیل معتبر وارد کنید',
  };

  String get passwordMinLength => switch (language) {
    AppLanguage.en => 'Password must be at least 6 characters',
    AppLanguage.fr => 'Le mot de passe doit contenir au moins 6 caractères',
    AppLanguage.fa => 'رمز عبور باید حداقل ۶ کاراکتر باشد',
  };

  String get completeCode => switch (language) {
    AppLanguage.en => 'Please enter the complete code',
    AppLanguage.fr => 'Veuillez entrer le code complet à 6 chiffres',
    AppLanguage.fa => 'لطفاً کد ارسالی را کامل وارد کنید',
  };

  String get codeResent => switch (language) {
    AppLanguage.en => 'Verification code resent!',
    AppLanguage.fr => 'Code de vérification renvoyé !',
    AppLanguage.fa => 'کد تأیید مجدداً ارسال شد!',
  };

  String get emailNotVerifiedTitle => switch (language) {
    AppLanguage.en => 'Email Not Verified',
    AppLanguage.fr => 'Email non vérifié',
    AppLanguage.fa => 'ایمیل تأیید نشده است',
  };

  String get emailNotVerifiedMessage => switch (language) {
    AppLanguage.en =>
      'Your account is created, but your email is not verified yet. Please verify to continue.',
    AppLanguage.fr =>
      'Votre compte est créé, mais votre email n\'est pas encore vérifié.',
    AppLanguage.fa =>
      'حساب شما ساخته شده است، اما ایمیل شما هنوز تأیید نشده است.',
  };

  String get enterCode => switch (language) {
    AppLanguage.en => 'Enter Code',
    AppLanguage.fr => 'Entrer le code',
    AppLanguage.fa => 'ورود کد',
  };

  String get sendVerificationCode => switch (language) {
    // Add this key
    AppLanguage.en => 'Send Verification Code',
    AppLanguage.fr => 'Envoyer le code de vérification',
    AppLanguage.fa => 'ارسال کد تأیید',
  };

  String get forgotPasswordSubtitle => switch (language) {
    // Optional: specific subtitle
    AppLanguage.en =>
      'No worries! Enter your email and we\'ll send you a verification code to reset your password.',
    AppLanguage.fr =>
      'Pas de soucis ! Entrez votre email et nous vous enverrons un code de vérification pour réinitialiser votre mot de passe.',
    AppLanguage.fa =>
      'نگران نباشید! ایمیل خود را وارد کنید و ما یک کد تأیید برای بازنشانی رمز عبورتان ارسال می‌کنیم.',
  };

  String get emailAddress => switch (language) {
    // Optional: specific label
    AppLanguage.en => 'Email Address',
    AppLanguage.fr => 'Adresse Email',
    AppLanguage.fa => 'آدرس ایمیل',
  };

  String get enterEmailForReset => switch (language) {
    // Optional: specific validator
    AppLanguage.en => 'Please enter your email address',
    AppLanguage.fr => 'Veuillez entrer votre adresse email',
    AppLanguage.fa => 'لطفاً آدرس ایمیل خود را وارد کنید',
  };

  String get validEmailForReset => switch (language) {
    AppLanguage.en => 'Please enter a valid email address',
    AppLanguage.fr => 'Veuillez entrer une adresse email valide',
    AppLanguage.fa => 'لطفاً یک آدرس ایمیل معتبر وارد کنید',
  };

  // ─── RESET PASSWORD TRANSLATIONS ───

  String get resetYourPassword => switch (language) {
    AppLanguage.en => 'Reset Your Password',
    AppLanguage.fr => 'Réinitialisez votre mot de passe',
    AppLanguage.fa => 'رمز عبور خود را بازنشانی کنید',
  };

  String get enterCodeSentTo => switch (language) {
    AppLanguage.en => 'Enter the code sent to your email ',
    AppLanguage.fr => 'Entrez le code envoyé à :',
    AppLanguage.fa => 'کد ارسال شده به ایمیلتان را وارد کنید:',
  };

  String get resendInSeconds => switch (language) {
    AppLanguage.en => 'Resend in ${_resendTimerValue}s',
    AppLanguage.fr => 'Renvoyer dans ${_resendTimerValue}s',
    AppLanguage.fa => 'ارسال مجدد در ${_resendTimerValue} ثانیه',
  };

  int _resendTimerValue = 60;

  void setResendTimer(int seconds) {
    _resendTimerValue = seconds;
  }

  String get newPassword => switch (language) {
    AppLanguage.en => 'New Password',
    AppLanguage.fr => 'Nouveau mot de passe',
    AppLanguage.fa => 'رمز عبور جدید',
  };

  String get enterNewPassword => switch (language) {
    AppLanguage.en => 'Please enter a new password',
    AppLanguage.fr => 'Veuillez entrer un nouveau mot de passe',
    AppLanguage.fa => 'لطفاً رمز عبور جدید را وارد کنید',
  };

  String get confirmNewPassword => switch (language) {
    AppLanguage.en => 'Confirm New Password',
    AppLanguage.fr => 'Confirmer le nouveau mot de passe',
    AppLanguage.fa => 'تأیید رمز عبور جدید',
  };

  String get pleaseConfirmPassword => switch (language) {
    AppLanguage.en => 'Please confirm your password',
    AppLanguage.fr => 'Veuillez confirmer votre mot de passe',
    AppLanguage.fa => 'لطفاً رمز عبور خود را تأیید کنید',
  };

  String get passwordsDoNotMatch => switch (language) {
    AppLanguage.en => 'Passwords do not match',
    AppLanguage.fr => 'Les mots de passe ne correspondent pas',
    AppLanguage.fa => 'رمزهای عبور مطابقت ندارند',
  };

  String get resetPassword => switch (language) {
    AppLanguage.en => 'Reset Password',
    AppLanguage.fr => 'Réinitialiser le mot de passe',
    AppLanguage.fa => 'بازنشانی رمز عبور',
  };

  String get passwordResetSuccess => switch (language) {
    AppLanguage.en =>
      'Password reset successfully! Please login with your new password.',
    AppLanguage.fr =>
      'Mot de passe réinitialisé avec succès ! Veuillez vous connecter avec votre nouveau mot de passe.',
    AppLanguage.fa =>
      'رمز عبور با موفقیت بازنشانی شد! لطفاً با رمز عبور جدید خود وارد شوید.',
  };

  String get verificationCodeResent => switch (language) {
    AppLanguage.en => 'Verification code resent!',
    AppLanguage.fr => 'Code de vérification renvoyé !',
    AppLanguage.fa => 'کد تأیید مجدداً ارسال شد!',
  };

  // Add these getters to AppLocalizations class

  String get messages => switch (language) {
    AppLanguage.en => 'Messages',
    AppLanguage.fr => 'Messages',
    AppLanguage.fa => 'پیام‌ها',
  };

  String get noMessages => switch (language) {
    AppLanguage.en => 'No messages yet',
    AppLanguage.fr => 'Aucun message pour le moment',
    AppLanguage.fa => 'هنوز پیامی ندارید',
  };

  String get noMessagesSubtitle => switch (language) {
    AppLanguage.en => 'When you receive messages, they will appear here',
    AppLanguage.fr =>
      'Lorsque vous recevrez des messages, ils apparaîtront ici',
    AppLanguage.fa => 'وقتی پیامی دریافت کنید، اینجا نمایش داده می‌شود',
  };

  String get markAsRead => switch (language) {
    AppLanguage.en => 'Mark as read',
    AppLanguage.fr => 'Marquer comme lu',
    AppLanguage.fa => 'علامت‌گذاری به عنوان خوانده شده',
  };

  String get unreadMessages => switch (language) {
    AppLanguage.en => 'Unread messages',
    AppLanguage.fr => 'Messages non lus',
    AppLanguage.fa => 'پیام‌های خوانده نشده',
  };

  String memberSinceDate(DateTime? date) {
    if (date == null) {
      return switch (language) {
        AppLanguage.en => 'Member since recently',
        AppLanguage.fr => 'Membre depuis récemment',
        AppLanguage.fa => 'عضو از اخیراً',
      };
    }

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final dateStr = '${date.day} ${months[date.month - 1]} ${date.year}';

    // 💡 Bidi isolate (U+2068 … U+2069): keeps the date as ONE solid LTR
    // chunk so the Farsi sentence can't scramble "20" away from "September 2026"
    return switch (language) {
      AppLanguage.en => 'Member since \u2068$dateStr\u2069',
      AppLanguage.fr => 'Membre depuis le \u2068$dateStr\u2069',
      AppLanguage.fa => 'عضو از \u2068$dateStr\u2069',
    };
  }

  String get exitAppTitle => switch (language) {
    AppLanguage.en => 'Exit app?',
    AppLanguage.fr => 'Quitter l\'application ?',
    AppLanguage.fa => 'خروج از برنامه؟',
  };

  String get exitAppMessage => switch (language) {
    AppLanguage.en => 'Do you want to exit the app?',
    AppLanguage.fr => 'Voulez-vous quitter l\'application?',
    AppLanguage.fa => 'آیا می‌خواهید از برنامه خارج شوید؟',
  };

  String get exit => switch (language) {
    AppLanguage.en => 'Exit',
    AppLanguage.fr => 'Quitter',
    AppLanguage.fa => 'خروج',
  };

  String get score => switch (language) {
    AppLanguage.en => 'Score',
    AppLanguage.fr => 'Score',
    AppLanguage.fa => 'امتیاز',
  };

  String get selectLanguage => switch (language) {
    AppLanguage.en => 'Select Language',
    AppLanguage.fr => 'Choisir la langue',
    AppLanguage.fa => 'انتخاب زبان',
  };

  String get settings => switch (language) {
    AppLanguage.en => 'Settings',
    AppLanguage.fr => 'Paramètres',
    AppLanguage.fa => 'تنظیمات',
  };

  String get changeLanguage => switch (language) {
    AppLanguage.en => 'Change Language',
    AppLanguage.fr => 'Changer de langue',
    AppLanguage.fa => 'تغییر زبان',
  };
  String get editProfile => switch (language) {
    AppLanguage.en => 'Edit Profile',
    AppLanguage.fr => 'Modifier le profil',
    AppLanguage.fa => 'ویرایش پروفایل',
  };

  // Membership Page
  String get becomeProducer => switch (language) {
    AppLanguage.en => 'Become a Producer',
    AppLanguage.fr => 'Devenir Producteur',
    AppLanguage.fa => 'تبدیل به تهیه‌کننده شوید',
  };

  String get becomeDeveloper => switch (language) {
    AppLanguage.en => 'Become a Developer',
    AppLanguage.fr => 'Devenir Développeur',
    AppLanguage.fa => 'تبدیل به توسعه‌دهنده شوید',
  };

  String get unlockExclusiveBenefits => switch (language) {
    AppLanguage.en => 'Unlock Exclusive Benefits!',
    AppLanguage.fr => 'Débloquez des avantages exclusifs !',
    AppLanguage.fa => 'مزایای انحصاری را باز کنید!',
  };

  String get request => switch (language) {
    AppLanguage.en => 'Request',
    AppLanguage.fr => 'Demande',
    AppLanguage.fa => 'درخواست',
  };

  // change profile info
  String get editProfileTitle => switch (language) {
    AppLanguage.en => 'Edit Profile',
    AppLanguage.fr => 'Modifier le profil',
    AppLanguage.fa => 'ویرایش پروفایل',
  };

  String get changePhoto => switch (language) {
    AppLanguage.en => 'Change Photo',
    AppLanguage.fr => 'Changer la photo',
    AppLanguage.fa => 'تغییر عکس',
  };

  String get viewPhoto => switch (language) {
    AppLanguage.en => 'View Photo',
    AppLanguage.fr => 'Voir la photo',
    AppLanguage.fa => 'نمایش عکس',
  };

  String get tapToChangeAvatar => switch (language) {
    AppLanguage.en => 'Tap to change avatar',
    AppLanguage.fr => 'Appuyez pour changer l\'avatar',
    AppLanguage.fa => 'برای تغییر آواتار ضربه بزنید',
  };

  String get pleaseEnterUsername => switch (language) {
    AppLanguage.en => 'Please enter username',
    AppLanguage.fr => 'Veuillez entrer un nom d\'utilisateur',
    AppLanguage.fa => 'لطفاً نام کاربری را وارد کنید',
  };

  String get pleaseEnterEmail => switch (language) {
    AppLanguage.en => 'Please enter email',
    AppLanguage.fr => 'Veuillez entrer l\'email',
    AppLanguage.fa => 'لطفاً ایمیل را وارد کنید',
  };

  String get pleaseEnterValidEmail => switch (language) {
    AppLanguage.en => 'Please enter valid email',
    AppLanguage.fr => 'Veuillez entrer un email valide',
    AppLanguage.fa => 'لطفاً یک ایمیل معتبر وارد کنید',
  };

  String get saveChanges => switch (language) {
    AppLanguage.en => 'Save Changes',
    AppLanguage.fr => 'Enregistrer les modifications',
    AppLanguage.fa => 'ذخیره تغییرات',
  };

  String get profileUpdatedSuccessfully => switch (language) {
    AppLanguage.en => 'Profile updated successfully!',
    AppLanguage.fr => 'Profil mis à jour avec succès !',
    AppLanguage.fa => 'پروفایل با موفقیت به‌روزرسانی شد!',
  };

  String get requestSubmittedMessage => switch (language) {
    AppLanguage.en =>
      'Your request has been submitted successfully. We will review your application and contact you soon.',
    AppLanguage.fr =>
      'Votre demande a été soumise avec succès. Nous examinerons votre candidature et vous contacterons bientôt.',
    AppLanguage.fa =>
      'درخواست شما با موفقیت ثبت شد. ما درخواست شما را بررسی کرده و به زودی با شما تماس خواهیم گرفت.',
  };

  String get asAProducer => switch (language) {
    AppLanguage.en => 'As a Producer, you\'ll enjoy:',
    AppLanguage.fr => 'En tant que Producteur, vous profiterez de :',
    AppLanguage.fa => 'به عنوان تولیدکننده، از این مزایا بهره‌مند می‌شوید:',
  };

  String get asADeveloper => switch (language) {
    AppLanguage.en => 'As a Developer, you\'ll enjoy:',
    AppLanguage.fr => 'En tant que Développeur, vous profiterez de :',
    AppLanguage.fa => 'به عنوان توسعه‌دهنده، از این مزایا بهره‌مند می‌شوید:',
  };

  String get bonusPointsBenefit => switch (language) {
    AppLanguage.en =>
      'At least 10% bonus points added to your score (depending on the impact of your contribution)',
    AppLanguage.fr =>
      'Au moins 10% de points bonus ajoutés à votre score (selon l\'impact de votre contribution)',
    AppLanguage.fa =>
      'حداقل ۱۰٪ امتیاز اضافی به نمره شما اضافه می‌شود (بسته به تأثیر مشارکت شما)',
  };

  String get extraChancesBenefit => switch (language) {
    AppLanguage.en =>
      'Extra chances in the prize draws (the more meaningful your input, the higher your chances)',
    AppLanguage.fr =>
      'Plus de chances dans les tirages au sort (plus votre contribution est significative, plus vos chances sont élevées)',
    AppLanguage.fa => 'شانس اضافی در قرعه‌کشی‌ها',
  };

  String get requestToBecome => switch (language) {
    AppLanguage.en => 'Request to Become',
    AppLanguage.fr => 'Demander à devenir',
    AppLanguage.fa => 'درخواست تبدیل شدن',
  };

  String get requestSubmitted => switch (language) {
    AppLanguage.en => 'Request submitted successfully!',
    AppLanguage.fr => 'Demande soumise avec succès !',
    AppLanguage.fa => 'درخواست با موفقیت ارسال شد!',
  };

  String get producerDescription => switch (language) {
    AppLanguage.en =>
      'Producers create meaningful content and drive cultural impact',
    AppLanguage.fr =>
      'Les producteurs créent un contenu significatif et ont un impact culturel',
    AppLanguage.fa =>
      'تولیدکنندگان محتوای معنادار ایجاد می‌کنند و تأثیر فرهنگی دارند',
  };

  String get developerDescription => switch (language) {
    AppLanguage.en =>
      'Developers build innovative features and shape the platform',
    AppLanguage.fr =>
      'Les développeurs créent des fonctionnalités innovantes et façonnent la plateforme',
    AppLanguage.fa =>
      'توسعه‌دهندگان ویژگی‌های نوآورانه می‌سازند و پلتفرم را شکل می‌دهند',
  };

  // ─── INCOMES PAGE TRANSLATIONS ───

  String get incomesSubtitle => switch (language) {
    AppLanguage.en =>
      'Get ready—because your points are about to become something much more powerful!',
    AppLanguage.fr =>
      'Préparez-vous\u2009— car vos points sont sur le point de devenir quelque chose de bien plus puissant\u2009!',
    AppLanguage.fa =>
      'آماده باشید — زیرا امتیازات شما قرار است به چیزی بسیار قدرتمندتر تبدیل شوند!',
  };

  String get incomesTitle => switch (language) {
    AppLanguage.en => '\uD83D\uDCB8 HUCI Game Revenue Model',
    AppLanguage.fr => '\uD83D\uDCB8 Modèle de revenu du HUCI Game',
    AppLanguage.fa => '\uD83D\uDCB8 مدل درآمدی بازی HUCI',
  };

  String get incomesIntroText => switch (language) {
    AppLanguage.en =>
      'HUCI leverages its interactive structure and culturally diverse user community to pursue multiple revenue streams:',
    AppLanguage.fr =>
      'HUCI exploite sa structure interactive et sa communauté d\'utilisateurs culturellement diversifiée pour pursuing plusieurs flux de revenus\u2009:',
    AppLanguage.fa =>
      'HUCI از ساختار تعاملی و جامعه کاربران متنوع فرهنگی خود برای دنبال کردن چندین جریان درآمدی بهره می\u200Cبرد:',
  };

  String get incomesConclusion => switch (language) {
    AppLanguage.en =>
      'In essence, HUCI is more than a game\u2014it\'s a platform for generating cultural, social, and economic value.',
    AppLanguage.fr =>
      'En essence, HUCI est plus qu\'un jeu\u2009— c\'est une plateforme pour générer de la valeur culturelle, sociale et économique.',
    AppLanguage.fa =>
      'در اصل، HUCI فراتر از یک بازی است — این یک پلتفرم برای ایجاد ارزش فرهنگی، اجتماعی و اقتصادی است.',
  };

  String get incomesCallToAction => switch (language) {
    AppLanguage.en =>
      'Are you ready to turn your points into powerful tokens and unlock real earning potential? The future is yours\u2014grab it!',
    AppLanguage.fr =>
      'Êtes-vous prêt à transformer vos points en jetons puissants et à libérer un potentiel de gain réel\u2009? L\'avenir est à vous\u2009— saisissez-le\u2009!',
    AppLanguage.fa =>
      'آیا آماده هستید امتیازات خود را به توکن\u200Cهای قدرتمند تبدیل کنید و پتانسیل درآمد واقعی را آزاد کنید؟ آینده از آن شماست — آن را در دست بگیرید!',
  };

  List<IncomeStream> get incomeStreams => switch (language) {
    AppLanguage.en => _englishIncomeStreams,
    AppLanguage.fr => _frenchIncomeStreams,
    AppLanguage.fa => _persianIncomeStreams,
  };
  String alreadyMember(String role) => switch (language) {
    AppLanguage.en => 'You are already a $role!',
    AppLanguage.fr => 'Vous êtes déjà $role !',
    AppLanguage.fa => 'شما در حال حاضر $role هستید!',
  };

  // ─── INFO SCREEN TRANSLATIONS ───
  String get informationHub => switch (language) {
    AppLanguage.en => 'Help Center',
    AppLanguage.fr => 'Centre d\'information',
    AppLanguage.fa => ' راهنما ',
  };

  String get exploreWorldOfHuci => switch (language) {
    AppLanguage.en => 'Explore The World of HUCI',
    AppLanguage.fr => 'Explorez le monde de HUCI',
    AppLanguage.fa => 'دنیای HUCI را کاوش کنید',
  };

  // ─── GAME GUIDE TRANSLATIONS ───
  String get joinHeartOfGame => switch (language) {
    AppLanguage.en => 'Join the Heart of the Game!',
    AppLanguage.fr => 'Rejoignez le cœur du jeu !',
    AppLanguage.fa => 'به قلب بازی بپیوندید!',
  };

  String get gameGuides => switch (language) {
    AppLanguage.en => 'Game Guides',
    AppLanguage.fr => 'Guides du jeu',
    AppLanguage.fa => 'راهنمای بازی',
  };

  String get game => switch (language) {
    AppLanguage.en => 'Game',
    AppLanguage.fr => 'Jeu',
    AppLanguage.fa => 'بازی',
  };

  String get play => switch (language) {
    AppLanguage.en => 'Play',
    AppLanguage.fr => 'Jouer',
    AppLanguage.fa => 'بازی اصلی',
  };

  String get miniGame => switch (language) {
    AppLanguage.en => 'MiniGame',
    AppLanguage.fr => 'Mini Jeu',
    AppLanguage.fa => 'مینی گیم',
  };

  String get mediaLabel => switch (language) {
    AppLanguage.en => 'Videos',
    AppLanguage.fr => 'Vidéos',
    AppLanguage.fa => 'ویدئوها',
  };

  String get gameDividedIntoThree => switch (language) {
    AppLanguage.en =>
      'This game is generally divided into three main sections:',
    AppLanguage.fr =>
      'Ce jeu est généralement divisé en trois sections principales :',
    AppLanguage.fa => 'این بازی به طور کلی به سه بخش اصلی تقسیم می‌شود:',
  };

  String get gameAndPlay => switch (language) {
    AppLanguage.en => 'Game & Play',
    AppLanguage.fr => 'Jeu & Jouer',
    AppLanguage.fa => 'بازی و بازی کردن',
  };

  String get storyRelayVoting => switch (language) {
    AppLanguage.en => 'Story Relay & Voting System',
    AppLanguage.fr => 'Relais d\'histoire et système de vote',
    AppLanguage.fa => 'امداد داستان و سیستم رأی‌گیری',
  };

  String get miniGamesLabel => switch (language) {
    AppLanguage.en => 'Mini Games',
    AppLanguage.fr => 'Mini Jeux',
    AppLanguage.fa => 'مینی گیم‌ها',
  };

  String get chanceFlipTitle => switch (language) {
    AppLanguage.en => 'Chance Flip',
    AppLanguage.fr => 'Chance Flip',
    AppLanguage.fa => 'چنس فلیپ',
  };

  String get watchTutorialYoutube => switch (language) {
    AppLanguage.en => 'Watch Tutorial on YouTube',
    AppLanguage.fr => 'Regarder le tutoriel sur YouTube',
    AppLanguage.fa => 'تماشای آموزش در یوتیوب',
  };

  String get chanceFlipTestLuck => switch (language) {
    AppLanguage.en => 'Chance Flip - Test Your Luck',
    AppLanguage.fr => 'Pile ou Face - Testez votre chance',
    AppLanguage.fa => 'شیر یا خط - شانس خود را تست کنید',
  };

  String get playChanceFlip => switch (language) {
    AppLanguage.en => 'Play Chance Flip',
    AppLanguage.fr => 'Jouer à Pile ou Face',
    AppLanguage.fa => 'Chance Flip',
  };

  String get sentenceSubmitted => switch (language) {
    AppLanguage.en => 'Sentence submitted!',
    AppLanguage.fr => 'Phrase soumise !',
    AppLanguage.fa => 'جمله ثبت شد!',
  };

  String get points => switch (language) {
    AppLanguage.en => 'points',
    AppLanguage.fr => 'points',
    AppLanguage.fa => 'امتیاز',
  };

  String get pointsEarned => switch (language) {
    AppLanguage.en => 'Points earned',
    AppLanguage.fr => 'Points gagnés',
    AppLanguage.fa => 'امتیاز کسب‌شده',
  };

  String get gameUnavailable => switch (language) {
    AppLanguage.en => 'Game Unavailable',
    AppLanguage.fr => 'Jeu indisponible',
    AppLanguage.fa => 'بازی در دسترس نیست',
  };

  String get gameReadyStatus => switch (language) {
    AppLanguage.en => 'Game is ready to play!',
    AppLanguage.fr => 'Le jeu est prêt à jouer !',
    AppLanguage.fa => 'بازی آماده‌ی انجام است!',
  };

  String get gameCheckingStatus => switch (language) {
    AppLanguage.en => 'Game will be available soon. Checking...',
    AppLanguage.fr => 'Le jeu sera bientôt disponible. Vérification...',
    AppLanguage.fa => 'بازی به زودی در دسترس خواهد بود. در حال بررسی...',
  };

  String get viewVideoIn => switch (language) {
    AppLanguage.en => 'View Video in:',
    AppLanguage.fr => 'Voir la vidéo dans :',
    AppLanguage.fa => 'مشاهده ویدیو در:',
  };

  String get watchTutorialOnYouTube => switch (language) {
    AppLanguage.en => 'Watch Tutorial on YouTube',
    AppLanguage.fr => 'Regarder le tutoriel sur YouTube',
    AppLanguage.fa => 'تماشای آموزش در یوتیوب',
  };

  String get openingYouTubeTutorial => switch (language) {
    AppLanguage.en => 'Opening YouTube tutorial...',
    AppLanguage.fr => 'Ouverture du tutoriel YouTube...',
    AppLanguage.fa => 'در حال باز کردن آموزش یوتیوب...',
  };

  String get launchingChanceFlipGame => switch (language) {
    AppLanguage.en => 'Launching Chance Flip Game...',
    AppLanguage.fr => 'Lancement du jeu Chance Flip...',
    AppLanguage.fa => 'در حال راه‌اندازی بازی ...',
  };

  String get zodiacEmotionVoting => switch (language) {
    AppLanguage.en => 'Zodiac Emotion Voting',
    AppLanguage.fr => 'Vote d\'émotion du Zodiaque',
    AppLanguage.fa => 'رأی‌گیری احساسات زودیاک',
  };

  String get importantNote => switch (language) {
    AppLanguage.en => 'Important Note',
    AppLanguage.fr => 'Note importante',
    AppLanguage.fa => 'نکته مهم',
  };

  String get watchVideo => switch (language) {
    AppLanguage.en => 'Watch Video',
    AppLanguage.fr => 'Regarder la vidéo',
    AppLanguage.fa => 'تماشای ویدیو',
  };

  String get watchTutorialVideo => switch (language) {
    AppLanguage.en => 'Watch Tutorial Video',
    AppLanguage.fr => 'Regarder le tutoriel vidéo',
    AppLanguage.fa => 'تماشای ویدیوی آموزشی',
  };

  String get close => switch (language) {
    AppLanguage.en => 'Close',
    AppLanguage.fr => 'Fermer',
    AppLanguage.fa => 'بستن',
  };

  String get level => switch (language) {
    AppLanguage.en => 'Level',
    AppLanguage.fr => 'Niveau',
    AppLanguage.fa => 'مرحله',
  };

  String get isRemainderZero => switch (language) {
    AppLanguage.en => 'Is the remainder zero?',
    AppLanguage.fr => 'Le reste est-il zéro ?',
    AppLanguage.fa => 'آیا باقیمانده صفر است؟',
  };

  String get question => switch (language) {
    AppLanguage.en => 'Question',
    AppLanguage.fr => 'Question',
    AppLanguage.fa => 'سوال',
  };

  String get trueBtn => switch (language) {
    AppLanguage.en => 'True',
    AppLanguage.fr => 'Vrai',
    AppLanguage.fa => 'درست',
  };

  String get falseBtn => switch (language) {
    AppLanguage.en => 'False',
    AppLanguage.fr => 'Faux',
    AppLanguage.fa => 'غلط',
  };

  String get gameWon => switch (language) {
    AppLanguage.en => 'You Won!',
    AppLanguage.fr => 'Vous avez gagné !',
    AppLanguage.fa => 'شما برنده شدید!',
  };

  String get gameOver => switch (language) {
    AppLanguage.en => 'Game Over',
    AppLanguage.fr => 'Fin du jeu',
    AppLanguage.fa => 'بازی تمام شد',
  };

  String get noScoreEarned => switch (language) {
    AppLanguage.en => 'No score was earned.',
    AppLanguage.fr => 'Aucun score n\'a été obtenu.',
    AppLanguage.fa => 'هیچ امتیازی کسب نشد.',
  };

  String scoreEarned(int score) => switch (language) {
    AppLanguage.en => 'You earned $score points!',
    AppLanguage.fr => 'Vous avez gagné $score points !',
    AppLanguage.fa => 'شما $score امتیاز کسب کردید!',
  };

  String get backToLobby => switch (language) {
    AppLanguage.en => 'Back to Lobby',
    AppLanguage.fr => 'Retour au hall',
    AppLanguage.fa => 'بازگشت به لابی',
  };

  String waitingTimeMessage(int hours, int minutes) {
    if (hours > 0 && minutes > 0) {
      return switch (language) {
        AppLanguage.en => 'You must wait $hours hours and $minutes minutes',
        AppLanguage.fr =>
          'Vous devez attendre $hours heures et $minutes minutes',
        AppLanguage.fa => 'باید $hours ساعت و $minutes دقیقه منتظر بمانید',
      };
    } else if (hours > 0) {
      return switch (language) {
        AppLanguage.en => 'You must wait $hours hours',
        AppLanguage.fr => 'Vous devez attendre $hours heures',
        AppLanguage.fa => 'باید $hours ساعت منتظر بمانید',
      };
    } else if (minutes > 0) {
      return switch (language) {
        AppLanguage.en => 'You must wait $minutes minutes',
        AppLanguage.fr => 'Vous devez attendre $minutes minutes',
        AppLanguage.fa => 'باید $minutes دقیقه منتظر بمانید',
      };
    } else {
      return switch (language) {
        AppLanguage.en => 'Game will be available soon',
        AppLanguage.fr => 'Le jeu sera bientôt disponible',
        AppLanguage.fa => 'بازی به زودی در دسترس خواهد بود',
      };
    }
  }

  // ---- Edit profile -----------------
  String get editProfilePicture => switch (language) {
    AppLanguage.en => 'Edit Profile',
    AppLanguage.fr => 'Modifier le profil',
    AppLanguage.fa => 'ویرایش پروفایل',
  };

  String get done => switch (language) {
    AppLanguage.en => 'Done',
    AppLanguage.fr => 'Terminé',
    AppLanguage.fa => 'انجام شد',
  };

  String get pinchToZoomAndDrag => switch (language) {
    AppLanguage.en => 'Pinch to zoom • Drag to move',
    AppLanguage.fr => 'Pincez pour zoomer • Faites glisser pour déplacer',
    AppLanguage.fa => 'برای زوم کردن دو انگشت بزنید • برای جابه‌جایی بکشید',
  };

  String cropErrorMessage(String error) => switch (language) {
    AppLanguage.en => 'Error cropping image: $error',
    AppLanguage.fr => 'Erreur lors du recadrage de l\'image : $error',
    AppLanguage.fa => 'خطا در برش تصویر: $error',
  };

  // ─── BASIC PRINCIPLES TRANSLATIONS ───
  String get basicPrinciples => switch (language) {
    AppLanguage.en => 'Basic Principles',
    AppLanguage.fr => 'Principes de base',
    AppLanguage.fa => 'اصول اولیه',
  };

  // ─── MESSAGES SCREEN TRANSLATIONS ───
  String get errorLoadingMessages => switch (language) {
    AppLanguage.en => 'Error loading messages',
    AppLanguage.fr => 'Erreur lors du chargement des messages',
    AppLanguage.fa => 'خطا در بارگذاری پیام‌ها',
  };

  String get retry => switch (language) {
    AppLanguage.en => 'Retry',
    AppLanguage.fr => 'Réessayer',
    AppLanguage.fa => 'تلاش مجدد',
  };

  String get messageRead => switch (language) {
    AppLanguage.en => 'Read',
    AppLanguage.fr => 'Lu',
    AppLanguage.fa => 'خوانده شده',
  };

  String get messageUnread => switch (language) {
    AppLanguage.en => 'Unread',
    AppLanguage.fr => 'Non lu',
    AppLanguage.fa => 'خوانده نشده',
  };

  String messageId(int id) => switch (language) {
    AppLanguage.en => 'Message ID: #$id',
    AppLanguage.fr => 'ID du message : #$id',
    AppLanguage.fa => 'شناسه پیام: #$id',
  };

  String get justNow => switch (language) {
    AppLanguage.en => 'Just now',
    AppLanguage.fr => 'À l\'instant',
    AppLanguage.fa => 'همین الان',
  };

  String minutesAgo(int minutes) => switch (language) {
    AppLanguage.en => '${minutes}m ago',
    AppLanguage.fr => 'il y a ${minutes}min',
    AppLanguage.fa => '$minutes دقیقه پیش',
  };

  String hoursAgo(int hours) => switch (language) {
    AppLanguage.en => '${hours}h ago',
    AppLanguage.fr => 'il y a ${hours}h',
    AppLanguage.fa => '$hours ساعت پیش',
  };

  String daysAgo(int days) => switch (language) {
    AppLanguage.en => '${days}d ago',
    AppLanguage.fr => 'il y a ${days}j',
    AppLanguage.fa => '$days روز پیش',
  };

  // Stories pages
  String get storiesTitle => switch (language) {
    AppLanguage.en => 'Stories',
    AppLanguage.fr => 'Histoires',
    AppLanguage.fa => 'داستان‌ها',
  };

  String get noStoriesAvailable => switch (language) {
    AppLanguage.en => 'No stories available yet',
    AppLanguage.fr => 'Aucune histoire disponible pour le moment',
    AppLanguage.fa => 'هنوز داستانی موجود نیست',
  };

  String get failedToLoadStories => switch (language) {
    AppLanguage.en => 'Failed to load stories',
    AppLanguage.fr => 'Échec du chargement des histoires',
    AppLanguage.fa => 'خطا در دریافت داستان‌ها',
  };

  String get failedToLoadSentences => switch (language) {
    AppLanguage.en => 'Failed to load sentences',
    AppLanguage.fr => 'Échec du chargement des phrases',
    AppLanguage.fa => 'خطا در دریافت جملات داستان',
  };

  String get storiesRetry => switch (language) {
    AppLanguage.en => 'Retry',
    AppLanguage.fr => 'Réessayer',
    AppLanguage.fa => 'تلاش دوباره',
  };

  String get readStory => switch (language) {
    AppLanguage.en => 'Read story',
    AppLanguage.fr => 'Lire l\'histoire',
    AppLanguage.fa => 'خواندن داستان',
  };

  String get endOfStory => switch (language) {
    AppLanguage.en => 'The End',
    AppLanguage.fr => 'Fin',
    AppLanguage.fa => 'پایان داستان',
  };

  String get showMore => switch (language) {
    AppLanguage.en => 'Show more',
    AppLanguage.fr => 'Afficher plus',
    AppLanguage.fa => 'نمایش بیشتر',
  };

  String get showLess => switch (language) {
    AppLanguage.en => 'Show less',
    AppLanguage.fr => 'Afficher moins',
    AppLanguage.fa => 'نمایش کمتر',
  };

  String storiesCount(int count) => switch (language) {
    AppLanguage.en => '$count stories available',
    AppLanguage.fr => '$count histoires disponibles',
    AppLanguage.fa => '$count داستان موجود است',
  };

  String get reportTitle => switch (language) {
    AppLanguage.en => 'Report',
    AppLanguage.fr => 'Signaler',
    AppLanguage.fa => 'گزارش',
  };

  String get reportHint => switch (language) {
    AppLanguage.en => 'Why are you reporting this sentence?',
    AppLanguage.fr => 'Pourquoi signalez-vous cette phrase ?',
    AppLanguage.fa => 'چرا این جمله را گزارش می‌کنید؟',
  };

  String get submitReport => switch (language) {
    AppLanguage.en => 'Submit Report',
    AppLanguage.fr => 'Envoyer le signalement',
    AppLanguage.fa => 'ثبت گزارش',
  };

  String get reportSuccess => switch (language) {
    AppLanguage.en => 'Report submitted. Thank you!',
    AppLanguage.fr => 'Signalement envoyé. Merci !',
    AppLanguage.fa => 'گزارش شما ثبت شد. سپاس!',
  };

  String get reportError => switch (language) {
    AppLanguage.en => 'Failed to submit report',
    AppLanguage.fr => "Échec de l'envoi du signalement",
    AppLanguage.fa => 'خطا در ثبت گزارش',
  };
  String get reportCommentHint => switch (language) {
    AppLanguage.en => 'Add a comment (optional)',
    AppLanguage.fr => 'Ajouter un commentaire (facultatif)',
    AppLanguage.fa => 'افزودن توضیح (اختیاری)',
  };

  String get writeSentence => switch (language) {
    AppLanguage.en => 'Write',
    AppLanguage.fr => 'Écrire',
    AppLanguage.fa => 'نوشتن',
  };

  String get writeNewSentence => switch (language) {
    AppLanguage.en => 'Write a new sentence',
    AppLanguage.fr => 'Écrire une nouvelle phrase',
    AppLanguage.fa => 'نوشتن جمله جدید',
  };

  String get writeSentenceHint => switch (language) {
    AppLanguage.en => 'Continue the story...',
    AppLanguage.fr => "Continuez l'histoire...",
    AppLanguage.fa => 'داستان را ادامه دهید...',
  };

  String get submitSentence => switch (language) {
    AppLanguage.en => 'Submit Sentence',
    AppLanguage.fr => 'Envoyer la phrase',
    AppLanguage.fa => 'ثبت جمله',
  };

  String formatNumber(int number) {
    final value = number.toString();
    if (language != AppLanguage.fa) return value;

    const persianDigits = '۰۱۲۳۴۵۶۷۸۹';
    return value.replaceAllMapped(
      RegExp(r'\d'),
      (match) => persianDigits[int.parse(match.group(0)!)],
    );
  }

  String sentencesCount(int count) => switch (language) {
    AppLanguage.en =>
      '${formatNumber(count)} ${count == 1 ? 'sentence' : 'sentences'}',
    AppLanguage.fr =>
      '${formatNumber(count)} ${count == 1 ? 'phrase' : 'phrases'}',
    AppLanguage.fa => '${formatNumber(count)} جمله',
  };

  String get noWritePermission => switch (language) {
    AppLanguage.en => 'You have no permission to write.',
    AppLanguage.fr => "Vous n'avez pas la permission d'écrire.",
    AppLanguage.fa => 'شما اجازه نوشتن ندارید.',
  };

  String get alreadyWritten => switch (language) {
    AppLanguage.en => 'You have already written in this story.',
    AppLanguage.fr => 'Vous avez déjà écrit dans cette histoire.',
    AppLanguage.fa => 'شما قبلاً در این داستان نوشته‌اید.',
  };

  // Media Screen
  String get mediaTitle => switch (language) {
    AppLanguage.en => 'Videos',
    AppLanguage.fr => 'Vidéos',
    AppLanguage.fa => 'ویدئوها',
  };

  String get mediaDescription => switch (language) {
    AppLanguage.en =>
      'Watch videos to earn points (liking does not affect score).\nWe eagerly await your feelings and impressions of the videos.',
    AppLanguage.fr =>
      'Regardez des vidéos pour gagner des points (les likes n\'affectent pas le score).\nNous attendons avec impatience vos sentiments et impressions sur les vidéos.',
    AppLanguage.fa =>
      'در این قسمت با دیدن ویدئوها امتیاز می‌گیری (لایک ‌کردن روی امتیازت اثری نداره).\n\nاگه از ویدئوها خوشت اومد، لایک کن و حست رو باهامون به اشتراک بذار؛ منتظریم ببینیم چه برداشتی داری!',
  };

  String get leaderboardTitle => switch (language) {
    AppLanguage.en => 'Leaderboard',
    AppLanguage.fr => 'Classement',
    AppLanguage.fa => 'رتبه‌بندی',
  };

  String get myRankLabel => switch (language) {
    AppLanguage.en => 'My rank',
    AppLanguage.fr => 'Mon rang',
    AppLanguage.fa => 'رتبه من',
  };

  String get youChip => switch (language) {
    AppLanguage.en => 'YOU',
    AppLanguage.fr => 'VOUS',
    AppLanguage.fa => 'شما',
  };

  String get jumpToMe => switch (language) {
    AppLanguage.en => 'Jump to my rank',
    AppLanguage.fr => 'Aller à mon rang',
    AppLanguage.fa => 'برو به رتبه من',
  };

  String get leaderboardEmpty => switch (language) {
    AppLanguage.en => 'No players yet. Be the first!',
    AppLanguage.fr => 'Aucun joueur pour le moment. Soyez le premier !',
    AppLanguage.fa => 'هنوز بازیکنی نیست. اولین نفر باش!',
  };

  String get failedToLoadLeaderboard => switch (language) {
    AppLanguage.en => 'Failed to load the leaderboard.',
    AppLanguage.fr => 'Échec du chargement du classement.',
    AppLanguage.fa => 'بارگذاری رتبه‌بندی ناموفق بود.',
  };

  String get anonymousPlayer => switch (language) {
    AppLanguage.en => 'Anonymous',
    AppLanguage.fr => 'Anonyme',
    AppLanguage.fa => 'کاربر ناشناس',
  };

  String playersCount(int count) => switch (language) {
    AppLanguage.en => '$count players',
    AppLanguage.fr => '$count joueurs',
    AppLanguage.fa => '$count بازیکن',
  };

  String pointsToNextRank(int points, int rank) => switch (language) {
    AppLanguage.en => '$points pts to reach #$rank',
    AppLanguage.fr => '$points pts pour atteindre le rang $rank',
    AppLanguage.fa => '$points امتیاز تا رتبهٔ $rank',
  };

  String tiedAtRank(int rank) => switch (language) {
    AppLanguage.en => 'Tied with #$rank',
    AppLanguage.fr => 'Égalité avec le rang $rank',
    AppLanguage.fa => 'هم‌رتبه با $rank',
  };

  String get messagesDescription => switch (language) {
    AppLanguage.en =>
      'This is where public and private HUCI team announcements are posted.\n\nMessages include updates, news, and even competitions.\n\nDon’t miss reading new messages!',
    AppLanguage.fr =>
      'C’est ici que sont publiées les annonces publiques et privées de l’équipe HUCI.\n\nLes messages incluent des actualités et même des compétitions.\n\nNe manquez pas de lire les nouveaux messages !',
    AppLanguage.fa =>
      'اینجا محل اطلاع‌رسانی پیام‌های عمومی و یا اختصاصی تیم هوچی هست.\n\nپیام‌ها شامل اطلاعات جدید و حتی مسابقاته.\n\nخواندن پیام‌های جدید رو از دست نده!',
  };

  String get failedToLoadMedia => switch (language) {
    AppLanguage.en => 'Failed to load videos',
    AppLanguage.fr => 'Échec du chargement des vidéos',
    AppLanguage.fa => 'خطا در دریافت ویدئوها',
  };

  String get mediaEmpty => switch (language) {
    AppLanguage.en => 'No videos available yet',
    AppLanguage.fr => 'Aucune vidéo disponible pour le moment',
    AppLanguage.fa => 'هنوز ویدئویی موجود نیست',
  };

  String get watchToLike => switch (language) {
    AppLanguage.en => 'Watch the video first to unlock the like button',
    AppLanguage.fr => 'Regardez d\'abord la vidéo pour débloquer le like',
    AppLanguage.fa => 'اول ویدئو را تماشا کن تا دکمه لایک فعال شود',
  };

  String get likeUnlocksIn => switch (language) {
    AppLanguage.en => 'The like button will unlock after you finish watching',
    AppLanguage.fr => 'Le bouton like se débloquera après le visionnage',
    AppLanguage.fa => 'دکمه لایک پس از تماشای ویدئو فعال می‌شود',
  };
  String get finishCurrentVideo => switch (language) {
    AppLanguage.en => 'Finish watching the current video first',
    AppLanguage.fr => 'Terminez d\'abord de regarder la vidéo en cours',
    AppLanguage.fa => 'اول ویدئوی فعلی را تماشا کن',
  };

  // -------- app version ------------

  String updateAvailableMessage(
    String latest,
    String current,
  ) => switch (language) {
    AppLanguage.en =>
      'A new version ($latest) is available. Please download the new version, log out of the app, and log back in to use it.\n\nCurrent: $current',
    AppLanguage.fr =>
      'Une nouvelle version ($latest) est disponible. Veuillez télécharger la nouvelle version, vous déconnecter, puis vous reconnecter.\n\nActuelle: $current',
    AppLanguage.fa =>
      'نسخه جدید ($latest) در دسترس است. لطفاً نسخه جدید را دانلود کنید، از برنامه خارج شوید و دوباره وارد شوید.\n\nفعلی: $current',
  };

  String get appVersion => switch (language) {
    AppLanguage.en => 'App Version',
    AppLanguage.fr => 'Version de l\'application',
    AppLanguage.fa => 'نسخه برنامه',
  };

  String currentVersion(String version) => switch (language) {
    AppLanguage.en => 'Current: $version',
    AppLanguage.fr => 'Actuelle: $version',
    AppLanguage.fa => 'فعلی: $version',
  };

  String get latestVersion => switch (language) {
    AppLanguage.en => 'Latest version',
    AppLanguage.fr => 'Dernière version',
    AppLanguage.fa => 'آخرین نسخه',
  };

  String get updateAvailable => switch (language) {
    AppLanguage.en => 'Update available!',
    AppLanguage.fr => 'Mise à jour disponible!',
    AppLanguage.fa => 'به‌روزرسانی موجود است!',
  };

  String get upToDate => switch (language) {
    AppLanguage.en => 'You\'re up to date',
    AppLanguage.fr => 'Vous êtes à jour',
    AppLanguage.fa => 'شما به‌روز هستید',
  };

  String get checkForUpdates => switch (language) {
    AppLanguage.en => 'Check for updates',
    AppLanguage.fr => 'Vérifier les mises à jour',
    AppLanguage.fa => 'بررسی به‌روزرسانی',
  };

  String get updateAvailableTitle => switch (language) {
    AppLanguage.en => 'Update Available',
    AppLanguage.fr => 'Mise à jour disponible',
    AppLanguage.fa => 'به‌روزرسانی موجود است',
  };

  String get newVersionAvailable => switch (language) {
    AppLanguage.en => 'A new version is available!',
    AppLanguage.fr => 'Une nouvelle version est disponible !',
    AppLanguage.fa => 'نسخه جدیدی در دسترس است!',
  };

  String updateMessage(String message) => switch (language) {
    AppLanguage.en => message,
    AppLanguage.fr => message,
    AppLanguage.fa => message,
  };

  String get updateNow => switch (language) {
    AppLanguage.en => 'Update',
    AppLanguage.fr => 'Mettre à jour',
    AppLanguage.fa => 'به‌روزرسانی',
  };

  String get skip => switch (language) {
    AppLanguage.en => 'Skip',
    AppLanguage.fr => 'Ignorer',
    AppLanguage.fa => 'رد کردن',
  };

  String get later => switch (language) {
    AppLanguage.en => 'Later',
    AppLanguage.fr => 'Plus tard',
    AppLanguage.fa => 'بعداً',
  };

  String get forceUpdateMessage => switch (language) {
    AppLanguage.en =>
      'A new version is required. Please update to continue using the app.',
    AppLanguage.fr =>
      'Une nouvelle version est requise. Veuillez mettre à jour pour continuer à utiliser l\'application.',
    AppLanguage.fa =>
      'نسخه جدیدی لازم است. لطفاً برای ادامه استفاده از برنامه به‌روزرسانی کنید.',
  };

  String get whatsNew => switch (language) {
    AppLanguage.en => 'What\'s new',
    AppLanguage.fr => 'Nouveautés',
    AppLanguage.fa => 'چه چیزی جدید است',
  };

  String get dismiss => switch (language) {
    AppLanguage.en => 'Dismiss',
    AppLanguage.fr => 'Fermer',
    AppLanguage.fa => 'بستن',
  };

  String get pressBackAgainToExit => switch (language) {
    AppLanguage.en => 'Press back again to exit',
    AppLanguage.fr => 'Appuyez à nouveau pour quitter',
    AppLanguage.fa => 'برای خروج دوباره بازگشت را بزنید',
  };

  // ─── BOTTOM NAV TRANSLATIONS ───
  String get navHome => switch (language) {
    AppLanguage.en => 'Home',
    AppLanguage.fr => 'Accueil',
    AppLanguage.fa => 'خانه',
  };

  String get navPrinciples => switch (language) {
    AppLanguage.en => 'Principles',
    AppLanguage.fr => 'Principes',
    AppLanguage.fa => 'اصول',
  };

  String get navFriends => switch (language) {
    AppLanguage.en => 'Friends',
    AppLanguage.fr => 'Amis',
    AppLanguage.fa => 'دوستان',
  };

  String get navIncomes => switch (language) {
    AppLanguage.en => 'Incomes',
    AppLanguage.fr => 'Revenus',
    AppLanguage.fa => 'درآمدها',
  };

  String get navGuide => switch (language) {
    AppLanguage.en => 'Guide',
    AppLanguage.fr => 'Guide',
    AppLanguage.fa => 'راهنما',
  };

  String get navInfo => switch (language) {
    AppLanguage.en => 'Help',
    AppLanguage.fr => 'Info',
    AppLanguage.fa => 'راهنما',
  };

  // ─── SETTINGS TRANSLATIONS ───
  String get apply => switch (language) {
    AppLanguage.en => 'Apply',
    AppLanguage.fr => 'Appliquer',
    AppLanguage.fa => 'اعمال',
  };

  String get chanceFlipDescriptionTitle => switch (language) {
    AppLanguage.en => 'Description',
    AppLanguage.fr => 'Description',
    AppLanguage.fa => 'توضیحات',
  };

  String get chanceFlipDescription => switch (language) {
    AppLanguage.en =>
      'For now, there is a luck-based game called Chance Flip: a simple math question, but very little time to answer.\n'
          'You have no choice but to answer by luck — now let\'s see who is luckier!\n'
          'The correct answer is right in front of your eyes, but you don\'t have enough time...\n'
          'The game has 5 levels:\n'
          'Level 1: one question and one point\n'
          'Level 2: two questions and two points\n'
          'Level 3: three questions and three points\n'
          'Level 4: four questions and four points\n'
          'Level 5: seven questions and seven points\n'
          'The philosophy of this game is to remind us of this truth: every one of us humans, simply by being born, is lucky.',
    AppLanguage.fr =>
      'Pour l\'instant, il existe un jeu de chance appelé Chance Flip : une question de maths simple, mais très peu de temps pour répondre.\n'
          'Tu n\'as d\'autre choix que de répondre au hasard — voyons qui est le plus chanceux !\n'
          'La bonne réponse est sous tes yeux, mais tu n\'as pas assez de temps...\n'
          'Le jeu comporte 5 niveaux :\n'
          'Niveau 1 : une question et un point\n'
          'Niveau 2 : deux questions et deux points\n'
          'Niveau 3 : trois questions et trois points\n'
          'Niveau 4 : quatre questions et quatre points\n'
          'Niveau 5 : sept questions et sept points\n'
          'La philosophie de ce jeu est de nous rappeler cette vérité : chacun de nous, humains, simplement par le fait d\'être né, est chanceux.',
    AppLanguage.fa =>
      'در این قسمت یک بازی شانسی به اسم چنس فیلیپ هست که یه سؤال ریاضی ساده داره ولی فرصت برای پاسخ‌گویی کم هست\n'
          'و چاره‌ای جز پاسخ‌دهی شانسی نداری حالا ببینیم کی خوش‌شانس‌تره\n'
          'جواب درست جلو چشماته ولی زمان کافی نداری ...\n'
          'این بازی ۵ مرحله داره که در مرحله اول، یک سؤال هست و یک امتیاز\n'
          'مرحله دوم، دو سؤال هست و دو امتیاز\n'
          'مرحله سوم، سه سؤال هست و سه امتیاز\n'
          'مرحله چهارم، چهار سؤال هست و چهار امتیاز\n'
          'مرحله پنجم، هفت سؤال هست و پانزده امتیاز\n'
          'فلسفه این بازی، یادآوری این حقیقت هست که هر یک از ما انسان‌ها صرف اینکه بدنیا آمده‌ایم خوش‌شانس هستیم',
  };

  String get chanceFlipPoemIntro => switch (language) {
    AppLanguage.en => 'And now, the HUCI poem:',
    AppLanguage.fr => 'Et maintenant, le poème de HUCI :',
    AppLanguage.fa => 'و اما این شعر هوچی:',
  };
}

const _englishIncomeStreams = [
  IncomeStream(
    title: 'Direct Sales & Premium Subscriptions',
    description:
        'Players can purchase digital items or subscribe to premium plans that unlock exclusive storylines, advanced features, or special game levels.',
  ),
  IncomeStream(
    title: 'Targeted Advertising',
    description:
        'Given the wide cultural and age diversity of its players, HUCI offers a unique opportunity for creative, content-relevant advertising partnerships.',
  ),
  IncomeStream(
    title: 'Social Media Monetization',
    description:
        'By publishing humorous, scientific, and narrative-driven content in the form of short videos and episodic series, HUCI can attract audiences and generate income through platforms like YouTube and TikTok.',
  ),
  IncomeStream(
    title: 'Custom Artistic Collaborations',
    description:
        'Thanks to active user participation in storytelling, HUCI can collaborate with brands, artists, and cultural institutions to co-create bespoke artistic content.',
  ),
  IncomeStream(
    title: 'Sale of In-Game Cultural Creations',
    description:
        'Some user-generated stories, characters, and humorous narratives have the potential to be transformed into marketable cultural products.',
  ),
  IncomeStream(
    title: 'Real-Value Tokens',
    description:
        'Unlike many virtual tokens, HUCI\'s tokens are not limited to digital use—they can be exchanged in the real world. This enhances their value stability and reduces the risk of devaluation.',
  ),
];

const _frenchIncomeStreams = [
  IncomeStream(
    title: 'Ventes directes et abonnements premium',
    description:
        'Les joueurs peuvent acheter des objets numériques ou s\'abonner à des plans premium qui débloquent des scénarios exclusifs, des fonctionnalités avancées ou des niveaux de jeu spéciaux.',
  ),
  IncomeStream(
    title: 'Publicité ciblée',
    description:
        'Compte tenu de la grande diversité culturelle et de l\'âge de ses joueurs, HUCI offre une occasion unique de partenariats publicitaires créatifs et pertinents pour le contenu.',
  ),
  IncomeStream(
    title: 'Monétisation des réseaux sociaux',
    description:
        'En publiant du contenu humoristique, scientifique et narratif sous forme de vidéos courtes et de séries épisodiques, HUCI peut attirer des audiences et générer des revenus via des plateformes comme YouTube et TikTok.',
  ),
  IncomeStream(
    title: 'Collaborations artistiques personnalisées',
    description:
        'Grâce à la participation active des utilisateurs à la narration, HUCI peut collaborer avec des marques, des artistes et des institutions culturelles pour co-créer du contenu artistique sur mesure.',
  ),
  IncomeStream(
    title: 'Vente de créations culturelles in-game',
    description:
        'Certaines histoires, personnages et récits humoristiques générés par les utilisateurs ont le potentiel d\'être transformés en produits culturels commercialisables.',
  ),
  IncomeStream(
    title: 'Jetons à valeur réelle',
    description:
        'Contrairement à de nombreux jetons virtuels, les jetons de HUCI ne se limitent pas à un usage numérique\u2009— ils peuvent être échangés dans le monde réel. Cela renforce leur stabilité de valeur et réduit le risque de dépréciation.',
  ),
];

const _persianIncomeStreams = [
  IncomeStream(
    title: 'فروش مستقیم و اشتراک\u200Cهای پریمیوم',
    description:
        'بازیکنان می\u200Cتوانند اقلام دیجیتال خریداری کنند یا به طرح\u200Cهای پریمیوم مشترک شوند که داستان\u200Cهای انحصاری، ویژگی\u200Cهای پیشرفته یا سطوح ویژه بازی را باز می\u200Cکند.',
  ),
  IncomeStream(
    title: 'تبلیغات هدفمند',
    description:
        'با توجه به تنوع فرهنگی و سنی گسترده بازیکنان، HUCI فرصتی منحصربه\u200Cفرد برای مشارکت\u200Cهای تبلیغاتی خلاقانه و مرتبط با محتوا ارائه می\u200Cدهد.',
  ),
  IncomeStream(
    title: 'کسب درآمد از شبکه\u200Cهای اجتماعی',
    description:
        'با انتشار محتوای، علمی و روایت\u200Cمحور به صورت ویدیوهای کوتاه و مجموعه\u200Cهای اپیزودی، HUCI می\u200Cتواند مخاطب جذب کند و از طریق پلتفرم\u200Cهایی مانند YouTube و TikTok درآمد کسب کند.',
  ),
  IncomeStream(
    title: 'همکاری\u200Cهای هنری سفارشی',
    description:
        'به لطف مشارکت فعال کاربران در داستان\u200Cسرایی، HUCI می\u200Cتواند با برندها، هنرمندان و نهادهای فرهنگی برای همکاری در تولید محتوای هنری اختصاصی همکاری کند.',
  ),
  IncomeStream(
    title: 'فروش آفرینش\u200Cهای فرهنگی درون بازی',
    description:
        'برخی از داستان\u200Cها، شخصیت\u200Cها و روایت\u200Cهای تولید شده توسط کاربران پتانسیل تبدیل شدن به محصولات فرهنگی قابل فروش را دارند.',
  ),
  IncomeStream(
    title: 'توکن\u200Cهای ارزش واقعی',
    description:
        'برخلاف بسیاری از توکن\u200Cهای مجازی، توکن\u200Cهای HUCI محدود به استفاده دیجیتال نیستند — آن\u200Cها قابل مبادله در دنیای واقعی هستند. این امر ثبات ارزش آن\u200Cها را افزایش می\u200Cدهد و خطر کاهش ارزش را کاهش می\u200Cدهد.',
  ),
];

const _englishGuide =
    'Here, it\'s more than just playing:\n\n'
    'You earn points (that turn into tokens and eventually real money),\n'
    'and by joining the main part of the game, you also help create unique cultural and artistic works.\n\n'
    '✨ This is not just a game, it\'s a human-centered movement.\n\n'
    '🔹 Four ways to collect points:\n'
    '1. Invite friends\n'
    '2. Lucky (Mini Games)\n'
    '3. Vote and share opinions (Media)\n'
    '4. The main game (PLAY)\n\n'
    ' In the main section (Play), where you earn the most points, you and your team take part in creating a story or discussing a topic together.\n'
    'Each story begins with one sentence — then, like a relay race, the seven members of each team continue writing one after another…\n'
    'And the result? A story that\'s surprising, funny, imaginative, or even philosophical — one that no one can predict the ending of! 🎬✨\n\n'
    'The symbol of this game is ZODIAC\n\n'
    'In HUCI, the ZODIAC represents the power of human imagination.\n'
    'AI can scan the stars —\n'
    'but only humans can create meaning from them.\n'
    'ZODIAC is a reminder that storytelling, symbolism, and emotional truth still belong to us. 🌌\n\n'
    '️ For more details, check the Info section.';

const _frenchGuide =
    'Ici, ce n\'est pas seulement jouer :\n\n'
    'Vous gagnez des points (qui se transforment en tokens puis en argent réel),\n'
    'et en rejoignant la partie principale du jeu, vous aidez aussi à créer des œuvres culturelles et artistiques uniques.\n\n'
    '✨ Ce n\'est pas juste un jeu, c\'est un mouvement centré sur l\'humain.\n\n'
    '🔹 Quatre façons de collecter des points :\n'
    '1. Inviter des amis\n'
    '2. Chance (Mini Jeux)\n'
    '3. Voter et partager des opinions (Média)\n'
    '4. Le jeu principal (PLAY)\n\n'
    '📌 Dans la section principale (Play), où vous gagnez le plus de points, vous et votre équipe participez à la création d\'une histoire ou à la discussion d\'un sujet ensemble.\n'
    'Chaque histoire commence par une phrase — puis, comme une course de relais, les sept membres de chaque équipe continuent d\'écrire l\'un après l\'autre…\n'
    'Et le résultat ? Une histoire surprenante, drôle, imaginative, ou même philosophique — que personne ne peut prédire la fin ! ✨\n\n'
    'Le symbole de ce jeu est le ZODIAC\n\n'
    'Dans HUCI, le ZODIAC représente le pouvoir de l\'imagination humaine.\n'
    'L\'IA peut scanner les étoiles —\n'
    'mais seuls les humains peuvent créer du sens.\n'
    'ZODIAC est un rappel que la narration, le symbolisme et la vérité émotionnelle nous appartiennent encore. 🌌\n\n'
    'ℹ️ Pour plus de détails, consultez la section Info.';

const _persianGuide = '''به HUCI خوش اومدی!

اینجا فقط بازی نمی‌کنی؛
هم امتیاز می‌گیری (که تبدیل به توکن و در نهایت پول میشه)،
و هم با مشارکت در بخش اصلی بازی، توی خلق آثار فرهنگی و هنری ناب نقش داری.

✨ این فقط یک بازی نیست، یک جنبش انسان‌محوره.

🔹 سه راه برای جمع‌آوری امتیاز داری:
۱. دعوت از دوستان
۲. بازی‌های شانسی (بازی‌های کوچک)
۳. بخش اصلی بازی (بازی)

📌 در بخش اصلی (Play)، جایی که بیشترین امتیاز رو می‌گیری، تو به همراه گروهت در ساخت یک داستان یا موضوع مشارکت می‌کنی.
هر داستان با یک جمله آغاز میشه، بعد اعضای گروه مثل دومیدانی امدادی، ادامه جمله‌ها رو می‌نویسید…
و نتیجه؟ یک داستان شگفت‌انگیز، خنده‌دار، تخیلی یا حتی فلسفی که هیچ‌کس پایانش رو نمی‌تونه حدس بزنه!

نماد این بازی: زودیاک (صورت فلکی)
در بازی HUCI، زودیاک نماد قدرت تخیل انسان است.
هوش مصنوعی می‌تواند ستارگان را اسکن کند،
اما تنها انسان است که از میان آن‌ها معنا می‌آفریند.
زودیاک یادآور این حقیقت است که داستان‌گویی، نمادپردازی و احساسات واقعی، هنوز به ما تعلق دارند. 🌌

ℹ️ برای راهنما بیشتر، به بخش اطلاعات سر بزن''';
