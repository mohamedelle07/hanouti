import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Ouvre les applications du téléphone : appel, SMS, WhatsApp, e-mail,
/// Google Maps (package url_launcher) et la feuille de partage (share_plus).
///
/// Chaque méthode renvoie `true` si l'application a pu être ouverte.
class ContactService {
  ContactService._();

  static Future<bool> _open(Uri uri) async {
    try {
      // On appelle launchUrl directement, sans canLaunchUrl : la documentation
      // du package indique que canLaunchUrl peut renvoyer false à tort.
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  /// Garde uniquement les chiffres et le « + » : « +216 74 000 101 » -> « +21674000101 ».
  static String _cleanPhone(String phone) => phone.replaceAll(RegExp(r'[^0-9+]'), '');

  /// Encode les paramètres avec %20 pour les espaces (et non « + »),
  /// sinon certains téléphones affichent des « + » dans le message.
  static String _encodeQuery(Map<String, String> params) => params.entries
      .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
      .join('&');

  static Future<bool> callPhone(String phone) =>
      _open(Uri(scheme: 'tel', path: _cleanPhone(phone)));

  static Future<bool> sendSms(String phone, String message) => _open(
        Uri(scheme: 'sms', path: _cleanPhone(phone), query: _encodeQuery({'body': message})),
      );

  static Future<bool> sendWhatsApp(String phone, String message) {
    final number = _cleanPhone(phone).replaceAll('+', '');
    return _open(Uri.parse('https://wa.me/$number?${_encodeQuery({'text': message})}'));
  }

  static Future<bool> sendEmail(String to, {String subject = '', String body = ''}) => _open(
        Uri(scheme: 'mailto', path: to, query: _encodeQuery({'subject': subject, 'body': body})),
      );

  /// Ouvre Google Maps (application ou site) sur les coordonnées données.
  static Future<bool> openMap(double latitude, double longitude) => _open(
        Uri.parse('https://www.google.com/maps/search/?api=1&query=$latitude,$longitude'),
      );

  /// Ouvre la feuille de partage du système (WhatsApp, Messenger, Gmail...).
  static Future<bool> shareText(String text, {String? subject}) async {
    try {
      final result = await SharePlus.instance.share(
        ShareParams(text: text, subject: subject),
      );
      return result.status != ShareResultStatus.unavailable;
    } catch (_) {
      return false;
    }
  }
}
