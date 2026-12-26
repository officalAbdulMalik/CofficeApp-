import express from 'express';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { formatMoney, formatPercentBp } from './domain/money.js';
import { AppError } from './errors.js';
import { apiRouter } from './routes/api.js';
import { ownerRouter } from './routes/owner.js';
import { websiteRouter } from './routes/website.js';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');

const CSP = [
  "default-src 'self'", "script-src 'self'", "style-src 'self' 'unsafe-inline'", "img-src 'self' data:", "connect-src 'self' ws: wss:",
  "object-src 'none'", "base-uri 'self'", "frame-ancestors 'none'", "form-action 'self' https://wa.me https://api.whatsapp.com",
].join('; ');

export function createApp(ctx) {
  const app = express();
  app.disable('x-powered-by');
  // Behind a proxy (Nginx, a hosting platform) TRUST_PROXY=1 gives the visitor's real address.
  if (process.env.TRUST_PROXY) app.set('trust proxy', Number(process.env.TRUST_PROXY) || process.env.TRUST_PROXY);
  app.set('view engine', 'ejs');
  app.set('views', path.join(root, 'views'));
  app.set('view cache', ctx.config.isProduction);

  app.locals.brand = ctx.brand; // settings change this object in place
  app.locals.money = (minor) => formatMoney(minor, ctx.brand.currency);
  app.locals.moneyInput = (minor) => (minor / 10 ** ctx.currencyDigits).toFixed(ctx.currencyDigits);
  app.locals.currencyDigits = ctx.currencyDigits;
  app.locals.pct = formatPercentBp;
  app.locals.signedPct = (bp) => `${bp >= 0 ? '+' : '−'}${Math.abs(bp / 100).toFixed(1)}%`;

  app.use((req, res, next) => {
    res.set({ 'Content-Security-Policy': CSP, 'X-Content-Type-Options': 'nosniff', 'Referrer-Policy': 'strict-origin-when-cross-origin' });
    if (ctx.config.publicUrl.startsWith('https://')) res.set('Strict-Transport-Security', 'max-age=31536000');
    next();
  });
  app.use(express.static(path.join(root, 'public'), { maxAge: ctx.config.isProduction ? '1h' : 0 }));
  app.use('/api/v1', apiRouter(ctx));
  app.use('/owner', ownerRouter(ctx));
  app.use('/', websiteRouter(ctx));

  app.use((req, res) => {
    res.status(404).render('website/message', { title: 'Page not found', heading: 'We couldn’t find that page', body: 'It may have moved. Head back to the menu.' });
  });
  app.use((error, req, res, _next) => {
    const status = error instanceof AppError ? error.status : 500;
    if (status === 500) console.error(`${req.method} ${req.path} failed:`, error);
    res.status(status).render('website/message', {
      title: status === 404 ? 'Page not found' : 'Something went wrong',
      heading: status === 404 ? 'We couldn’t find that page' : 'Something went wrong',
      body: status === 500 ? 'Please try again in a moment.' : error.message,
    });
  });
  return app;
}
