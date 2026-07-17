import 'app_language.dart';
export 'app_language.dart';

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
    AppLanguage.en =>
      'assets/Pages/Game Guides/Game Guide English/Game Guide English.jpeg',
    AppLanguage.fr =>
      'assets/Pages/Game Guides/Game Guide French/Game Guide French.jpeg',
    AppLanguage.fa =>
      'assets/Pages/Game Guides/Game Guide Persian/Game Guide Persian.jpeg',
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
    AppLanguage.fa => 'به Cipher بپیوندید',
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
    AppLanguage.en => 'We\'ve sent a 6-digit verification code to your email:',
    AppLanguage.fr =>
      'Nous avons envoyé un code de vérification à 6 chiffres à :',
    AppLanguage.fa => 'یک کد تأیید ۶ رقمی به ایمیلتان ارسال کردیم:',
  };

  String get verify => switch (language) {
    AppLanguage.en => 'Verify Email',
    AppLanguage.fr => 'Vérifier l\'email',
    AppLanguage.fa => 'تأیید ایمیل',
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
    AppLanguage.en => 'Please enter the complete 6-digit code',
    AppLanguage.fr => 'Veuillez entrer le code complet à 6 chiffres',
    AppLanguage.fa => 'لطفاً کد ۶ رقمی کامل را وارد کنید',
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
    AppLanguage.en => 'Enter the 6-digit code sent to:',
    AppLanguage.fr => 'Entrez le code à 6 chiffres envoyé à :',
    AppLanguage.fa => 'کد ۶ رقمی ارسال شده به را وارد کنید:',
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

    return switch (language) {
      AppLanguage.en => 'Member since $dateStr',
      AppLanguage.fr => 'Membre depuis le $dateStr',
      AppLanguage.fa => 'عضو از $dateStr',
    };
  }

  String get score => switch (language) {
    AppLanguage.en => 'Score',
    AppLanguage.fr => 'Score',
    AppLanguage.fa => 'امتیاز',
  };
}

// ─── EXISTING GUIDE TEXTS ───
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

const _persianGuide =
    'اینجا فقط بازی نیست:\n\n'
    'شما امتیاز کسب می‌کنید (که به توکن و در نهایت به پول واقعی تبدیل می‌شود)،\n'
    'و با پیوستن به بخش اصلی بازی، به خلق آثار فرهنگی و هنری منحصر به فرد کمک می‌کنید.\n\n'
    '✨ این فقط یک بازی نیست، یک حرکت انسان‌محور است.\n\n'
    '🔹 چهار راه برای جمع‌آوری امتیاز:\n'
    '۱. دعوت دوستان\n'
    '۲. شانس (بازی‌های کوچک)\n'
    '۳. رأی دادن و به اشتراک گذاشتن نظرات (رسانه)\n'
    '۴. بازی اصلی (بازی کن)\n\n'
    ' در بخش اصلی (بازی کن)، جایی که بیشترین امتیاز را کسب می‌کنید، شما و تیمتان در خلق یک داستان یا بحث درباره یک موضوع شرکت می‌کنید.\n'
    'هر داستان با یک جمله شروع می‌شود — سپس، مانند یک مسابقه امدادی، هفت عضو هر تیم یکی پس از دیگری ادامه می‌دهند…\n'
    'و نتیجه؟ داستانی غافلگیرکننده، خنده‌دار، خیال‌پردازانه یا حتی فلسفی — که هیچ‌کس نمی‌تواند پایان آن را پیش‌بینی کند! 🎬✨\n\n'
    'نماد این بازی زودیاک است\n\n'
    'در HUCI، زودیاک نمایانگر قدرت تخیل انسان است.\n'
    'هوش مصنوعی می‌تواند ستارگان را اسکن کند —\n'
    'اما فقط انسان‌ها می‌توانند معنا از آنها بسازند.\n'
    'زودیاک یادآوری است که داستان‌سرایی، نمادگرایی و حقیقت احساسی هنوز متعلق به ماست. 🌌\n\n'
    'ℹ️ برای جزئیات بیشتر، بخش اطلاعات را بررسی کنید.';
