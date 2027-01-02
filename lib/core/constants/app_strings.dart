//Swedish strings

class AppStrings {
  //AdminDashboard
  static const String adminTitle = 'ADMIN - Hantera pass';
  static const String createNewClass = 'Ladda upp nytt pass';
  static const String bookedSpots = 'bokade';
  static const String showMoreClasses = 'Visa fler pass';
  static const String deleteClass = 'Ta bort pass';
  static const String confirmDelete =
      'Är du säker på att du vill ta bort detta pass? Bokade deltagare får ett mejl om att passet är inställt.';
  static const String deleteBtn = 'Ta bort';
  static const String deleteConfirmation = 'Passet har tagits bort';
  static const String allClasses = 'Alla';
  static const String upcoming = 'Kommande';
  static const String passed = 'Utförda';
  static const String total = 'Totalt';

  //UploadClass
  static const String amount = '25';
  static const String stenbyLocation = 'POP Studios, K7 Stenby';
  static const String stenbyAddress = 'Kraftlinjegatan 4, Västerås';
  static const String descZumba =
      '60 minuter glädjefylld dansträningspass med rytmer från hela världen. Här utlovas svett, kondition, koordination, styrka och energi!\n\nInga förkunskaper krävs, du kör efter egen förmåga. Första gången alltid gratis prova på.';
  static const String startTime = 'Välj starttid';
  static const String endTime = 'Välj sluttid';
  static const String errorDate =
      'Ogiltigt datum – skriv t.ex. "11 mars" eller "Ons 11 mars"';
  static const String saveClass = 'Pass sparat!';
  static const String errorSave = 'Fel vid sparande:';
  static const String spotsBelowBooked =
      'Antal platser kan inte vara färre än antal bokade';
  static const String editClass = 'Redigera pass';
  static const String nameClass = 'Namn på pass';
  static const String pickTime = 'Välj tid';
  static const String pickDate = 'Välj datum';
  static const String spotsAmount = 'Totalt antal platser';
  static const String uploadClass = 'Ladda upp pass';
  static const String saveChanges = 'Spara ändringar';
  static const String repeatClass = 'Upprepa pass';
  static const String roomNr = 'Sal ';
  static const String room = '2';
  static const String weeksAhead4 = '4 veckor fram';
  static const String weeksAhead6 = '6 veckor fram';
  static const String weeksAhead8 = '8 veckor fram';

  //Bookingspage
  static const String loginRequired = 'Du måste vara inloggad';
  static const String noBookings =
      'Här ekar det tomt,\n boka ditt nästa pass på startsidan så ses vi på dansgolvet!';
  static const String yourBookings = 'DINA BOKNINGAR';
  static const String errorBooking = 'Ogiltig bokning';
  static const String removedBooking = 'Passet borttaget';
  static const String cancelBooking = 'AVBOKA';
  static const String accomplished = 'UTFÖRD';
  static const String confirmCancel = 'Pass avbokat!';
  static const String accomplishedTitle = 'UTFÖRDA PASS';
  static const String allBookedTitle = 'BOKADE PASS';

  //ConfirmationDialog
  static const String confirmCancelBooking = 'Avboka pass?';
  static const String bookingSuccess = 'Bokning lyckades!';
  static const String confirmCancelBelow =
      'Vänligen bekräfta din avbokning nedan';
  static const String seeYou = 'Vi ses på dansgolvet🕺';
  static const String yourBooking = 'Mina bokningar';

  //HomePage
  static const String welcomeDots = 'VÄLKOMMEN...';
  static const String welcome = 'VÄLKOMMEN';
  static const String bookClassText = 'Boka ditt nästa pass🕺';

  //ProfilePage
  static const String profileTitle = 'PROFIL';
  static const String logoutBtn = 'Logga ut';
  static const String statistics = 'STATISTIK';
  static const String weeksUnit = 'veckor';
  static const String monthsUnit = 'månader';
  static const String completedClasses = 'Utförda pass';
  static const String noProfileData = 'Kunde inte hämta profilinformation ';
  static const String pwReq = 'Lösenord krävs';
  static const String googleSignInCancel = 'Google inloggning avbröts';
  static const String failedToDelete = 'Kunde inte radera konto:';
  static const String clients = 'Bokade besök';

  //EditProfileDialog
  static const String editProfileTitle = 'ÄNDRA PROFILINFO';
  static const String save = 'SPARA';
  static const String editPrices = 'Redigera priser';
  static const String priceSingleLabel = 'Pris per pass (kr)';
  static const String priceTenCardLabel = 'Pris för 10-kort (kr)';
  static const String priceMembershipLabel = 'Medlemskap per mån (kr)';
  static const String membershipTermsLabel = 'Villkor för medlemskap';
  static const String invalidPrice = 'Ange priserna i hela kronor';
  static const String pricesSaved = 'Priserna är sparade';
  static const String saving = 'Sparar...';
  static const String profileUpdated = 'Uppdateringar sparade!';
  static const String emailVerificationSent =
      'Uppdateringar sparade! Klicka på länken vi skickat till din nya epost och logga sedan in igen.';
  static const String emailManagedByGoogle =
      'Eposten hör till ditt Google-konto och kan inte ändras här';
  static const String reloginToChangeEmail =
      'Logga ut och in igen för att kunna byta epost';
  static const String deleteAccount = 'Radera konto';
  static const String deleteInfo =
      'Detta tar bort ditt konto & dina bokningar permanent. '
      'Åtgärden går inte att ångra.\n'
      'Du kommer att behöva logga in igen för att slutföra raderingen.';
  static const String confirmPW = 'Bekräfta lösenord';
  static const String submitPW = 'Ange lösenord';
  static const String deleteAccountCaps = 'RADERA KONTO';
  static const String delete = 'Radera';

  //Register/LoginPage
  static const String email = 'Epost';
  static const String submitEmail = 'Ange epost';
  static const String errorEmail = 'Ogiltig epost';
  static const String name = 'Namn';
  static const String submitName = 'Ange namn';
  static const String phone = 'Telefonnummer';
  static const String submitPhone = 'Ange telefonnummer';
  static const String errorPhone = 'Ogiltigt telefonnummer';
  static const String password = 'Lösenord';
  static const String repeatPassword = 'Upprepa lösenord';
  static const String minimunPW = 'Minst 8 tecken';
  static const String noMatchPW = 'Lösenorden matchar inte';
  static const String registerLoad = 'Registrerar...';
  static const String register = 'REGISTRERA';
  static const String accountCheck = 'Har du redan ett konto?';
  static const String signIn = 'Logga in!';
  static const String loginBtn = 'LOGGA IN';
  static const String loginLoad = 'Loggar in...';
  static const String forgotPW = 'Glömt lösenord?';
  static const String emailSent = 'Epost skickat!';
  static const String newUser = 'Ny här?';
  static const String createAccount = 'Skapa konto!';
  static const String or = 'eller';
  static const String signInGoogle = 'Logga in med Google';
  static const String registerFail = 'Registreringen misslyckades:';
  static const String signinFail = 'Inloggningen misslyckades:';
  static const String registerFailGoogle =
      'Det gick inte att logga in med Google:';
  static const String checkEmail =
      'Kontrollera din inkorg (och skräppost) för återställningslänk';
  static const String submitEmailLink =
      'Ange din epost så skickas en återställningslänk till din inkorg';
  static const String sendingAgainLoad = 'Skickar igen...';
  static const String sendAgain = 'Skicka igen';
  static const String sendingLoad = 'Skickar...';
  static const String sendLink = 'Skicka länk';
  static const String errorSubmitEmail = 'Ange en giltig epost';
  static const String exception = 'Exception: ';
  static const String needPhoneNr = 'Telefonnummer krävs för inloggning';
  static const String phoneReq = 'Telefonnummer krävs';

  //Phonevalidator
  static const String phoneLength =
      'Ange ett giltigt mobilnummer (tex 0701234567)';

  //Auth
  static const String emailInUse = 'Eposten används redan';
  static const String weakPW = 'Lösenordet är för svagt (minst 8 tecken)';
  static const String unknownError = 'Okänt fel:';
  static const String noUser = 'Ingen användare med denna epost';
  static const String wrongPW = 'Fel lösenord';
  static const String accountClosed = 'Kontot är avstängt. Kontakta företaget';
  static const String failResetLink = 'Kunde inte skicka återställningslänk:';

  //BookingDialog
  static const String wednesdays = 'Onsdagar';
  static const String sundays = 'Söndagar';
  static const String weeksAhead2 = '2 veckor fram';
  static const String weeksAhead3 = '3 veckor fram';
  static const String weeksAhead5 = '5 veckor fram';
  static const String bookingLoad = 'Bokar...';
  static const String book = 'BOKA';
  static const String booked = 'BOKAD';
  static const String repeatBooking = 'Upprepa bokning';
  static const String bookingConfirmation = 'Bokningsbekräftelse';
  static const String perClass = '/Pass';
  static const String perTenCard = '/10-kort';
  static const String membershipPrefix = 'Z Squad medlem';
  static const String eventClass = 'Eventpass';
  static const String eventBadge = 'EVENT';
  static const String eventPriceLabel = 'Pris för eventet (kr)';
  static const String available = 'lediga';
  static const String bookClass = 'BOKA PASS';
  static const String bookingFailed = 'Bokningen misslyckades:';
  static const String classFull =
      'Passet är fullbokat, mejla oss för att kontrollera tillgänglighet.';
  static const String classRemoved = 'Passet finns inte längre';
  static const String alreadyBooked = 'Du är redan bokad på detta pass';
  static const String repeatSkippedFull =
      'av de upprepade passen var fullbokade och bokades inte';
  static const String cancelFailed = 'Avbokningen misslyckades:';
  static const String noAvailableRepeatDays =
      'Inga tillgängliga dagar för upprepning hittades';

  //EmailLauncher
  static const String mailTo = 'mailto';
  static const String zSquadMail = 'info.zsquadfitness@gmail.com';
  static const String subject = 'subject';
  static const String zSquadApp = 'ZSquadAppen';
  static const String cantOpenEmail =
      'Kunde inte öppna mejlappen. Skriv manuellt till info.zsquadfitness@gmail.com';
  static const String errorOpeningEmail = 'Fel vid öppning av epost:';
  static const String errorOpeningEmailMessage =
      'Kunde inte öppna epost. Kontrollera din mejlapp';
  //Privacy policy
  static const String privacyPolicy = 'integritetspolicy';
  static const String privacyPolicyPrefix =
      'Genom att skapa ett konto godkänner du vår';
  static const String privacyPolicyRead = 'Läs vår';
  static const String privacyPolicyUrl =
      'https://zsquadfitness.se/integritetspolicy.html';
  static const String cantOpenLink = 'Kunde inte öppna länken';
  static const String websiteUrl = 'https://zsquadfitness.se';
  static const String backToWebsite = 'Till zsquadfitness.se';
  static const String navWebsite = 'Hemsidan';
  static const String noEmailsToSendTo = 'Inga giltiga eposter att mejla till';

  //ClassInfoPage
  static const String classInfoTitle = 'Pass Info';
  static const String couldntLoadBookings =
      'Kunde inte ladda bokningar. Kontrollera Firestore.';
  static const String noOneBooked = 'Ingen inbokad på passet ännu';
  static const String bookedInClass = 'BOKADE';
  static const String emailAllBooked = 'Alla';

  //All
  static const String zumba = 'Zumba';
  static const String noPlace = 'Plats saknas';
  static const String noTime = 'Tid saknas';
  static const String noDate = 'Datum saknas';
  static const String cantFindDate = 'Okänt datum';
  static const String cancel = 'AVBRYT';
  static const String req = 'Obligatoriskt';
  static const String date = 'Datum';
  static const String time = 'Tid';
  static const String location = 'Plats';
  static const String noLocation = 'Plats saknas';
  static const String address = 'Adress';
  static const String noAddress = 'Adress saknas';
  static const String desc = 'Beskrivning';
  static const String noDesc = 'Beskrivning saknas';
  static const String zsquader = 'ZSquader';
  static const String noClasses = 'Inga pass upplagda ännu';
  static const String spotsLeft = ' platser kvar';
  static const String contactUs = 'Kontakta oss';
  static const String navHome = 'Hem';
  static const String navBookings = 'Mina bokningar';
  static const String navAdmin = 'Admin';
  static const String navProfile = 'Profil';
  static const String navPractice = 'Koreografier';
  static const String practiceTitle = 'KOREOGRAFIER';
  static const String practiceIntro = 'Klipp från Z Squad att dansa med hemma';
  static const String noVideos = 'Inga klipp än – titta in snart!';
  static const String moreVideos = 'Fler klipp på YouTube';
  static const String youtubeChannelUrl =
      'https://www.youtube.com/channel/UCweD67qN7scRpHdF4uLXA8w';
  static const String upcomingClasses = 'KOMMANDE PASS';
  static const String unknown = 'Okänd';

  //Passes
  static const String myCard = 'Mitt Z Squad-kort';
  static const String clipsLeft = 'klipp kvar';
  static const String memberUntil = 'Medlem t.o.m.';
  static const String noMembership = 'Inget medlemskap';
  static const String cardInfo =
      'Köp 10-kort eller medlemskap på plats, så fyller vi på här. Ett klipp dras när du har deltagit på ett pass. Eventpass betalas separat, men ingår i medlemskapet.';
  static const String paysWithClip = 'Ett klipp dras när du deltagit';
  static const String paysWithClipRepeat =
      'Ett klipp per pass dras när du deltagit';
  static const String paysWithMembership = 'Ingår i ditt medlemskap';
  static const String paysOnSite = 'Betala med Swish på plats';
  static const String paysEventOnSite =
      'Eventpass – betala med Swish på plats, klipp gäller inte';
  static const String paidMembership = 'Medlem';
  static const String paidClip = 'Klipp';
  static const String paidEvent = 'Event';
  static const String paidOnSite = 'Swish på plats';
  static const String customers = 'Kunder & kort';
  static const String customersTitle = 'KUNDER';
  static const String searchCustomer = 'Sök namn eller e-post';
  static const String noCustomers = 'Inga kunder hittades';
  static const String clips = 'Klipp';
  static const String addTenCard = '+ 10-kort';
  static const String membership = 'Medlemskap';
  static const String extendMembership = '+ 1 månad';
  static const String endMembership = 'Avsluta';
  static const String close = 'STÄNG';
  static const String passUpdateFailed = 'Kunde inte spara:';
  static const String tenCardLabel = '10-\nKORT';
  static const String cardFull = 'Kortet är fullt – köp ett nytt på plats';
  static const String moreClipsPrefix = '+';
  static const String moreClipsSuffix = 'klipp på nästa kort';
  static const String attended = 'Deltagit';
  static const String markAllAttended = 'Alla deltagit';
}
