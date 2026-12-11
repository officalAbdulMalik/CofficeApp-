# ADR-011: Phone and OTP authentication

Use phone plus OTP with bearer tokens issued by the Node.js backend for customers. Keep OTP delivery behind an `OtpSender` interface; staff use a registered-tablet PIN and owners use web credentials.

