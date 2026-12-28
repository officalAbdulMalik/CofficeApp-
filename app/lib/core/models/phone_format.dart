/// "+92 300 1234567", from the country code and the digits after it.
String displayPhone(String countryCode, String digits) => digits.length <= 3
    ? '$countryCode $digits'
    : '$countryCode ${digits.substring(0, 3)} ${digits.substring(3)}';

/// The same spacing for a full number such as "+923001234567". One from
/// another country is shown as it is.
String displayFullPhone(String countryCode, String phone) {
  final digits = phone.replaceAll(' ', '');
  return digits.startsWith(countryCode)
      ? displayPhone(countryCode, digits.substring(countryCode.length))
      : phone;
}
