import { loadBrand } from './brand.js';
import { currencyDigits } from './domain/money.js';
import { createJobs } from './jobs.js';
import { createRealtime } from './realtime.js';
import { messengerFromEnv, otpSenderFromEnv } from './services/messaging.js';
import { applySettings } from './services/settings.js';

/** Everything services need, built once at start and faked in tests. */
export async function createContext({ db, brand = loadBrand(), clock = () => new Date(), env = process.env, messenger, otpSender } = {}) {
  const port = Number(env.PORT ?? 3000);
  const ctx = {
    db,
    brand: { ...brand },
    currencyDigits: currencyDigits(brand.currency),
    // MySQL DATETIME keeps whole seconds; rounding up would put rows in the future.
    now: () => new Date(Math.floor(clock().getTime() / 1000) * 1000),
    realtime: createRealtime(),
    messenger: messenger ?? messengerFromEnv(env),
    config: {
      publicUrl: (env.PUBLIC_URL ?? `http://localhost:${port}`).replace(/\/$/, ''),
      countryCode: brand.countryCode,
      timezone: env.CAFE_TIMEZONE ?? 'Asia/Karachi',
      isProduction: env.NODE_ENV === 'production',
    },
  };
  ctx.otpSender = otpSender ?? otpSenderFromEnv(ctx.messenger, brand.name, env);
  ctx.jobs = createJobs(ctx);
  await applySettings(ctx);
  return ctx;
}
