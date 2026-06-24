'use strict';

const mongoose = require('mongoose');

let connected = false;

const useMemory = () => String(process.env.USE_MEMORY_DB).toLowerCase() === 'true';

async function connectDb() {
  if (useMemory()) {
    console.log('🧠 USE_MEMORY_DB=true — running with in-memory store (no MongoDB).');
    return { memory: true };
  }

  const uri = process.env.MONGODB_URI || 'mongodb://127.0.0.1:27017/cybershield';
  try {
    await mongoose.connect(uri, { serverSelectionTimeoutMS: 4000 });
    connected = true;
    console.log(`🍃 Connected to MongoDB at ${uri}`);
    return { memory: false };
  } catch (err) {
    console.warn('⚠️  Could not reach MongoDB — falling back to in-memory store.');
    console.warn(`    (${err.message})`);
    process.env.USE_MEMORY_DB = 'true';
    return { memory: true };
  }
}

module.exports = { connectDb, useMemory, isConnected: () => connected };
