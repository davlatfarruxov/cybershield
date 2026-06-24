'use strict';

require('dotenv').config();

const { connectDb, useMemory } = require('../config/db');
const articles = require('../data/articles');

async function seed() {
  await connectDb();
  const { articleRepo } = require('../store/repositories');

  for (const article of articles) {
    await articleRepo.upsert(article);
  }
  const count = await articleRepo.count();
  console.log(`🌱 Seeded ${articles.length} articles (collection now has ${count}).`);

  if (useMemory()) {
    console.log('   (memory mode — seed runs at startup, this script is a no-op for persistence)');
  }
  process.exit(0);
}

seed().catch((err) => {
  console.error('Seed failed:', err);
  process.exit(1);
});
