import express from 'express';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { loadBrand } from './brand.js';
import { formatMoney, formatPercentBp } from './domain/money.js';
import { websiteRouter } from './routes/website.js';
import { ownerRouter } from './routes/owner.js';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');

export function createApp({ brand = loadBrand() } = {}) {
  const app = express();
  app.disable('x-powered-by');
  app.set('view engine', 'ejs');
  app.set('views', path.join(root, 'views'));

  app.locals.brand = brand;
  app.locals.money = (minor) => formatMoney(minor, brand.currency);
  app.locals.pct = formatPercentBp;
  app.locals.signedPct = (bp) => `${bp >= 0 ? '+' : '−'}${Math.abs(bp / 100).toFixed(1)}%`;

  app.use(express.static(path.join(root, 'public'), { maxAge: '1h' }));
  app.use(express.urlencoded({ extended: false }));

  app.use('/', websiteRouter());
  app.use('/owner', ownerRouter());

  app.use((req, res) => {
    res.status(404).render('website/not-found', { title: 'Page not found' });
  });

  return app;
}
