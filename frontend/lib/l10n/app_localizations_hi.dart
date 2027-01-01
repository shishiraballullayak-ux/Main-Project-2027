// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get menuMyProfile => 'मेरी प्रोफ़ाइल';

  @override
  String get menuBookWorker => 'मज़दूर बुक करें';

  @override
  String get menuMyBooking => 'मेरी बुकिंग';

  @override
  String get menuBookingHistory => 'पुरानी बुकिंग';

  @override
  String get menuPayments => 'भुगतान और लेन-देन';

  @override
  String get menuSettings => 'सेटिंग्स';

  @override
  String get menuLogout => 'लॉग आउट';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get settingsHelp => 'मदद और सहायता';

  @override
  String get settingsTerms => 'नियम और शर्तें';

  @override
  String get settingsPrivacy => 'गोपनीयता नीति';

  @override
  String get settingsAbout => 'AgriHire के बारे में';

  @override
  String get comingSoon => 'यह सुविधा जल्द आ रही है।';

  @override
  String get openMenu => 'मेनू खोलें';

  @override
  String get customerProfileTooltip => 'ग्राहक प्रोफ़ाइल';

  @override
  String get hello => 'नमस्ते';

  @override
  String helloName(String name) {
    return 'नमस्ते, $name';
  }

  @override
  String get homeQuestion => 'आज आपको किस काम में मदद चाहिए?';

  @override
  String get yourAccount => 'आपका AGRIHIRE खाता';

  @override
  String get exploreServices => 'सेवाएँ देखें';

  @override
  String get serviceCoconut => 'नारियल तोड़ना';

  @override
  String get serviceGrass => 'घास काटना';

  @override
  String get serviceFarming => 'खेती का काम';

  @override
  String get serviceHarvesting => 'फ़सल कटाई';

  @override
  String get serviceWeeding => 'निराई और रोपाई';

  @override
  String get serviceOther => 'अन्य सेवाएँ';

  @override
  String get homeTagline =>
      'आपका खेत, आपकी सुविधा। ज़रूरत पड़ने पर भरोसेमंद स्थानीय मदद पाएँ।';

  @override
  String get welcome => 'AgriHire में आपका स्वागत है';

  @override
  String welcomeName(String name) {
    return '$name, AgriHire में आपका स्वागत है';
  }

  @override
  String get setupIntro =>
      'आइए आपकी ग्राहक प्रोफ़ाइल बनाएँ, ताकि स्थानीय मज़दूर आपसे जुड़ सकें।';

  @override
  String get getStarted => 'शुरू करें';

  @override
  String get myProfileTitle => 'मेरी प्रोफ़ाइल';

  @override
  String get personalDetails => 'निजी जानकारी';

  @override
  String get accountNumberLabel => 'AGRIHIRE खाता संख्या';

  @override
  String get editHint =>
      'यह आपकी सेव की हुई जानकारी है। कोई भी जानकारी बदलें और सेव करें पर टैप करें।';

  @override
  String get setupHint =>
      'अपना ग्राहक खाता पूरा करने के लिए संपर्क और पते की जानकारी भरें।';

  @override
  String get choosePhoto => 'प्रोफ़ाइल फ़ोटो चुनें';

  @override
  String get photoOptional => 'प्रोफ़ाइल फ़ोटो (वैकल्पिक)';

  @override
  String get removePhoto => 'फ़ोटो हटाएँ';

  @override
  String get photoWillBeDeleted =>
      'सेव करें पर टैप करते ही आपकी फ़ोटो हट जाएगी।';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get nameField => 'नाम';

  @override
  String get emailOptional => 'ईमेल पता (वैकल्पिक)';

  @override
  String get verifiedMobile => 'सत्यापित मोबाइल नंबर';

  @override
  String get verifiedUnavailable => 'सत्यापित नंबर उपलब्ध नहीं है';

  @override
  String get stateLabel => 'राज्य / केंद्र शासित प्रदेश';

  @override
  String get stateField => 'राज्य';

  @override
  String get districtLabel => 'ज़िला';

  @override
  String get localityLabel => 'शहर / कस्बा / गाँव';

  @override
  String get locationSource =>
      'स्थानों की सूची: भारत सरकार की लोकल गवर्नमेंट डायरेक्टरी (LGD), Jal Jeevan Mission और GeoNames (CC BY 4.0)।';

  @override
  String get addressLabel => 'पता (सही स्थान)';

  @override
  String get addressField => 'पता';

  @override
  String get pinCode => 'PIN कोड';

  @override
  String get save => 'सेव करें';

  @override
  String get saveAndContinue => 'सेव करके आगे बढ़ें';

  @override
  String get profileSaved => 'प्रोफ़ाइल सेव हो गई।';

  @override
  String requiredField(String field) {
    return '$field भरना ज़रूरी है।';
  }

  @override
  String maxLengthField(String field, int max) {
    return '$field: ज़्यादा से ज़्यादा $max अक्षर ही लिखें।';
  }

  @override
  String get invalidEmail => 'सही ईमेल पता लिखें।';

  @override
  String get invalidPin => 'PIN कोड में ठीक 6 अंक होने चाहिए।';

  @override
  String get completeRequired => 'आगे बढ़ने से पहले सभी ज़रूरी जानकारी भरें।';

  @override
  String get photoTypeError => 'JPG, PNG या WebP फ़ोटो चुनें।';

  @override
  String get photoTooLarge => 'यह फ़ोटो बहुत बड़ी है। कोई छोटी फ़ोटो चुनें।';

  @override
  String get photoAccessUnavailable =>
      'फ़ोटो तक पहुँच उपलब्ध नहीं है। आप बिना फ़ोटो के भी आगे बढ़ सकते हैं।';

  @override
  String get signInRefreshFailed =>
      'आपका साइन-इन नवीनीकृत नहीं हो सका। अपना इंटरनेट कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get locationLoadError =>
      'स्थानों की जानकारी लोड नहीं हो सकी। कृपया फिर कोशिश करें।';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get selectState => 'राज्य या केंद्र शासित प्रदेश चुनें';

  @override
  String get selectDistrict => 'ज़िला चुनें';

  @override
  String get selectLocality => 'शहर, कस्बा या गाँव चुनें';

  @override
  String get search => 'खोजें';

  @override
  String useTyped(String value) {
    return '\"$value\" का इस्तेमाल करें';
  }

  @override
  String get notInList => 'सूची में नहीं है? खुद लिखें।';

  @override
  String get noMatches => 'कुछ नहीं मिला।';

  @override
  String get cityTown => 'शहर / कस्बा';

  @override
  String get villagePanchayat => 'गाँव / पंचायत';

  @override
  String get hamletLocality => 'बस्ती / मोहल्ला';

  @override
  String get errorNetwork =>
      'AgriHire से संपर्क नहीं हो सका। अपना इंटरनेट कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get errorTimeout =>
      'सर्वर जवाब देने में बहुत समय ले रहा है। कृपया फिर कोशिश करें।';

  @override
  String get errorInvalidResponse =>
      'AgriHire से सही जवाब नहीं मिला। कृपया फिर कोशिश करें।';

  @override
  String get errorSessionExpired =>
      'आपका साइन-इन समाप्त हो गया है। कृपया फिर से साइन-इन करें।';

  @override
  String get errorSuspended => 'यह ग्राहक खाता निलंबित है।';

  @override
  String get errorStateUnavailable =>
      'AgriHire अभी इस राज्य में उपलब्ध नहीं है।';

  @override
  String get accountOnHold =>
      'आपका खाता होल्ड पर है। आप देख सकते हैं, पर बदलाव नहीं कर सकते। AgriHire सहायता से संपर्क करें।';

  @override
  String get errorInvalidDetails =>
      'कुछ जानकारी सही नहीं है। उसे जाँचें और फिर कोशिश करें।';

  @override
  String get errorGeneric => 'कुछ गड़बड़ हो गई। कृपया फिर कोशिश करें।';

  @override
  String get languageHint => 'आपकी चुनी हुई भाषा आपके खाते में सेव हो जाती है।';

  @override
  String get languageSaved => 'भाषा बदल दी गई है।';

  @override
  String get helpContactTitle => 'हमसे संपर्क करें';

  @override
  String get helpContactPending =>
      'सहायता के लिए संपर्क जानकारी जल्द जोड़ी जाएगी।';

  @override
  String get helpPhone => 'फ़ोन';

  @override
  String get helpEmail => 'ईमेल';

  @override
  String get helpHours => 'काम का समय';

  @override
  String get comingSoonShort => 'जल्द आ रहा है';

  @override
  String get helpFaqTitle => 'आम सवाल';

  @override
  String get faqProfileQuestion => 'मैं अपनी प्रोफ़ाइल कैसे बदलूँ?';

  @override
  String get faqProfileAnswer =>
      'मेनू खोलें, मेरी प्रोफ़ाइल पर टैप करें, अपनी जानकारी बदलें और सेव करें पर टैप करें।';

  @override
  String get faqLanguageQuestion => 'मैं भाषा कैसे बदलूँ?';

  @override
  String get faqLanguageAnswer =>
      'मेनू खोलें, सेटिंग्स पर टैप करें, फिर भाषा पर टैप करें और अपनी भाषा चुनें।';

  @override
  String get faqPhotoQuestion => 'मैं अपनी प्रोफ़ाइल फ़ोटो कैसे हटाऊँ?';

  @override
  String get faqPhotoAnswer =>
      'मेरी प्रोफ़ाइल खोलें, फ़ोटो हटाएँ पर टैप करें, फिर सेव करें पर टैप करें।';

  @override
  String get faqBookingQuestion => 'क्या मैं अभी मज़दूर बुक कर सकता हूँ?';

  @override
  String get faqBookingAnswer => 'बुकिंग अभी उपलब्ध नहीं है। यह जल्द आ रही है।';

  @override
  String get draftNotice =>
      'यह एक मसौदा है और इसमें बदलाव हो सकता है। अगर अनुवाद और अंग्रेज़ी पाठ में अंतर हो, तो अंग्रेज़ी पाठ मान्य होगा।';

  @override
  String get aboutIntro =>
      'AgriHire खेत और बाहर के कामों के लिए ग्राहकों को स्थानीय दिहाड़ी मज़दूरों से जोड़ता है।';

  @override
  String get aboutServices =>
      'सेवाओं में नारियल तोड़ना, घास काटना, खेती का काम, फ़सल कटाई, निराई और रोपाई शामिल हैं।';

  @override
  String get aboutStatus =>
      'आप आज ही अपनी प्रोफ़ाइल बना सकते हैं। मज़दूर बुकिंग और भुगतान की सुविधा जल्द आ रही है।';

  @override
  String get termsUseTitle => 'AgriHire का इस्तेमाल';

  @override
  String get termsUseBody =>
      'AgriHire का इस्तेमाल करके आप इन शर्तों से सहमत होते हैं। अगर आप सहमत नहीं हैं, तो कृपया ऐप का इस्तेमाल न करें।';

  @override
  String get termsAccountTitle => 'आपका खाता';

  @override
  String get termsAccountBody =>
      'आप अपने मोबाइल नंबर और एक बार इस्तेमाल होने वाले पासवर्ड (OTP) से साइन-इन करते हैं। सही जानकारी दें, अपना फ़ोन और OTP सुरक्षित रखें, और कोई दूसरा आपका खाता इस्तेमाल करे तो हमें बताएँ।';

  @override
  String get termsServicesTitle => 'सेवाएँ';

  @override
  String get termsServicesBody =>
      'AgriHire ग्राहकों को स्थानीय मज़दूर ढूँढने में मदद करता है। बुकिंग और भुगतान अभी उपलब्ध नहीं हैं। इनके शुरू होने से पहले इनकी शर्तें जोड़ी जाएँगी।';

  @override
  String get termsConductTitle => 'सही इस्तेमाल';

  @override
  String get termsConductBody =>
      'किसी भी गैरकानूनी, नुकसानदेह या बेईमानी वाले काम के लिए AgriHire का इस्तेमाल न करें। गलत जानकारी न दें और किसी दूसरे की जानकारी का गलत इस्तेमाल न करें।';

  @override
  String get termsSuspendTitle => 'खाता निलंबन';

  @override
  String get termsSuspendBody =>
      'जो खाता इन शर्तों को तोड़ता है या दूसरों को जोखिम में डालता है, उसे हम निलंबित कर सकते हैं।';

  @override
  String get termsChangesTitle => 'बदलाव और कानून';

  @override
  String get termsChangesBody =>
      'हम इन शर्तों में बदलाव कर सकते हैं और नया संस्करण ऐप में दिखाएँगे। इन शर्तों पर भारत के कानून लागू होते हैं।';

  @override
  String get privacyCollectTitle => 'हम कौन सी जानकारी लेते हैं';

  @override
  String get privacyCollectBody =>
      'आपका मोबाइल नंबर, नाम, पता, राज्य, ज़िला, शहर या गाँव, PIN कोड और भाषा की पसंद। ईमेल पता और प्रोफ़ाइल फ़ोटो देना वैकल्पिक है।';

  @override
  String get privacyUseTitle => 'हम इसका इस्तेमाल कैसे करते हैं';

  @override
  String get privacyUseBody =>
      'आपको साइन-इन कराने, आपकी प्रोफ़ाइल दिखाने, और बुकिंग शुरू होने पर आपको स्थानीय मज़दूरों से जोड़ने के लिए।';

  @override
  String get privacyShareTitle => 'जानकारी साझा करना और सेवा प्रदाता';

  @override
  String get privacyShareBody =>
      'हम आपकी निजी जानकारी नहीं बेचते। हम फ़ोन से साइन-इन के लिए Google Firebase, डेटा रखने के लिए MongoDB, और सेवा चलाने के लिए Render का इस्तेमाल करते हैं।';

  @override
  String get privacyControlTitle => 'आपके विकल्प';

  @override
  String get privacyControlBody =>
      'आप मेरी प्रोफ़ाइल में अपनी जानकारी बदल सकते हैं या अपनी फ़ोटो हटा सकते हैं। अपना खाता या डेटा मिटवाने के लिए AgriHire सहायता से संपर्क करें।';

  @override
  String get privacyChangesTitle => 'इस नीति में बदलाव';

  @override
  String get privacyChangesBody =>
      'हम इस नीति में बदलाव कर सकते हैं और नया संस्करण ऐप में दिखाएँगे।';

  @override
  String stateName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      's1': 'जम्मू और कश्मीर',
      's2': 'हिमाचल प्रदेश',
      's3': 'पंजाब',
      's4': 'चंडीगढ़',
      's5': 'उत्तराखंड',
      's6': 'हरियाणा',
      's7': 'दिल्ली',
      's8': 'राजस्थान',
      's9': 'उत्तर प्रदेश',
      's10': 'बिहार',
      's11': 'सिक्किम',
      's12': 'अरुणाचल प्रदेश',
      's13': 'नागालैंड',
      's14': 'मणिपुर',
      's15': 'मिज़ोरम',
      's16': 'त्रिपुरा',
      's17': 'मेघालय',
      's18': 'असम',
      's19': 'पश्चिम बंगाल',
      's20': 'झारखंड',
      's21': 'ओडिशा',
      's22': 'छत्तीसगढ़',
      's23': 'मध्य प्रदेश',
      's24': 'गुजरात',
      's27': 'महाराष्ट्र',
      's28': 'आंध्र प्रदेश',
      's29': 'कर्नाटक',
      's30': 'गोवा',
      's31': 'लक्षद्वीप',
      's32': 'केरल',
      's33': 'तमिलनाडु',
      's34': 'पुदुच्चेरी',
      's35': 'अंडमान और निकोबार द्वीपसमूह',
      's36': 'तेलंगाना',
      's37': 'लद्दाख',
      's38': 'दादरा और नगर हवेली तथा दमन और दीव',
      'other': '',
    });
    return '$_temp0';
  }
}
