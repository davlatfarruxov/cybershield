'use strict';

require('dotenv').config();

const { createApp } = require('./app');
const { connectDb } = require('./config/db');

async function start() {
  await connectDb();

  // Ensure awareness content exists (auto-seed on empty / memory mode).
  const { articleRepo } = require('./store/repositories');
  if ((await articleRepo.count()) === 0) {
    const articles = require('./data/articles');
    for (const a of articles) await articleRepo.upsert(a);
    console.log(`🌱 Auto-seeded ${articles.length} awareness articles.`);
  }

  const app = createApp();
  const port = process.env.PORT || 4000;
  app.listen(port, () => {
    console.log(`🛡️  CyberShield API listening on http://localhost:${port}`);
    console.log(`    Try: curl http://localhost:${port}/api/health`);
  });
}

start().catch((err) => {
  console.error('Failed to start server:', err);
  process.exit(1);
});
