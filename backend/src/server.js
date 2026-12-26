import { createApp } from './app.js';

const port = Number(process.env.PORT ?? 3000);

createApp().listen(port, () => {
  console.log(`Brewline website on http://localhost:${port} · owner panel on /owner`);
});
