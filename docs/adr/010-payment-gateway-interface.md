# ADR-010: Payment gateway interface

Keep payment providers behind a `PaymentGateway` interface. Business code must not call a provider SDK directly.

