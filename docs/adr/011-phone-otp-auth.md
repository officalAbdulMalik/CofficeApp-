# ADR-011: Phone and OTP authentication

Use phone plus OTP with Laravel Sanctum for customers. Keep OTP delivery behind an `OtpSender` interface; staff use a registered-tablet PIN and owners use web credentials.

