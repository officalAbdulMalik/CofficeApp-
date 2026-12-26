// OTP codes and campaign texts go through one messenger (ADR-011). Twilio is
// used when its keys are set; without it, development logs the message.

/** Twilio's Messages API, for SMS and WhatsApp. */
export class TwilioMessenger {
  constructor({ accountSid, authToken, smsFrom, whatsappFrom, fetcher = fetch }) {
    Object.assign(this, { accountSid, authToken, smsFrom, whatsappFrom, fetcher });
  }

  supports(channel) {
    return Boolean({ sms: this.smsFrom, whatsapp: this.whatsappFrom }[channel]);
  }

  async send(channel, phone, text) {
    if (!this.supports(channel)) throw new Error(`${channel} is not set up`);
    const prefix = channel === 'whatsapp' ? 'whatsapp:' : '';
    const response = await this.fetcher(`https://api.twilio.com/2010-04-01/Accounts/${this.accountSid}/Messages.json`, {
      method: 'POST',
      headers: {
        Authorization: `Basic ${Buffer.from(`${this.accountSid}:${this.authToken}`).toString('base64')}`,
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: new URLSearchParams({ To: prefix + phone, From: prefix + (channel === 'whatsapp' ? this.whatsappFrom : this.smsFrom), Body: text }),
      signal: AbortSignal.timeout(15000),
    });
    if (!response.ok) throw new Error(`Message provider answered ${response.status}`);
  }
}

/** No provider: campaigns by SMS and WhatsApp are off. */
export class NoMessenger {
  supports() {
    return false;
  }

  async send(channel) {
    throw new Error(`${channel} is not set up`);
  }
}

/** Development sign-in: the code is always 1234 and nothing is sent. */
export class LogOtpSender {
  fixedCode = '1234';

  async send() {
    console.log('Sign-in code requested (development mode, use 1234)');
  }
}

export class MessengerOtpSender {
  constructor(messenger, brandName) {
    this.messenger = messenger;
    this.brandName = brandName;
  }

  async send(phone, code) {
    await this.messenger.send(this.messenger.supports('sms') ? 'sms' : 'whatsapp', phone, `${code} is your ${this.brandName} sign-in code. It works for 10 minutes.`);
  }
}

export function messengerFromEnv(env = process.env) {
  if (!env.TWILIO_ACCOUNT_SID || !env.TWILIO_AUTH_TOKEN) return new NoMessenger();
  return new TwilioMessenger({
    accountSid: env.TWILIO_ACCOUNT_SID,
    authToken: env.TWILIO_AUTH_TOKEN,
    smsFrom: env.TWILIO_SMS_FROM,
    whatsappFrom: env.TWILIO_WHATSAPP_FROM,
  });
}

/**
 * The fixed 1234 code would let anyone into any account, so production only
 * starts with a real provider unless OTP_MODE=log is set on purpose for a demo.
 */
export function otpSenderFromEnv(messenger, brandName, env = process.env) {
  if (messenger.supports('sms') || messenger.supports('whatsapp')) return new MessengerOtpSender(messenger, brandName);
  if (env.NODE_ENV === 'production' && env.OTP_MODE !== 'log') {
    throw new Error('Set the TWILIO_* variables so customers get real sign-in codes, or OTP_MODE=log for a private demo (every code is 1234).');
  }
  return new LogOtpSender();
}
