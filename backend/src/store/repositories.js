'use strict';

/**
 * Repository layer — the ONLY place that knows whether we're on MongoDB or memory.
 * Controllers depend on these methods, not on Mongoose.
 */

const mem = require('./memoryStore');
const { useMemory } = require('../config/db');

// Lazily require models so memory-mode demos don't need a live connection.
function models() {
  return require('../models');
}

const scanRepo = {
  async create(doc) {
    if (useMemory()) return mem.create('scans', doc);
    return (await models().Scan.create(doc)).toObject();
  },
  async listByDevice(deviceId, limit = 20) {
    if (useMemory()) {
      return mem.find('scans', (d) => d.deviceId === deviceId)
        .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt))
        .slice(0, limit);
    }
    return models().Scan.find({ deviceId }).sort({ createdAt: -1 }).limit(limit).lean();
  },
  async count(deviceId, extra = {}) {
    if (useMemory()) {
      return mem.count('scans', (d) =>
        d.deviceId === deviceId && Object.entries(extra).every(([k, v]) => d[k] === v));
    }
    return models().Scan.countDocuments({ deviceId, ...extra });
  },
  async lastAt(deviceId) {
    const [latest] = await this.listByDevice(deviceId, 1);
    return latest ? latest.createdAt : null;
  },
};

const appRepo = {
  async create(doc) {
    if (useMemory()) return mem.create('appanalyses', doc);
    return (await models().AppAnalysis.create(doc)).toObject();
  },
  async count(deviceId, extra = {}) {
    if (useMemory()) {
      return mem.count('appanalyses', (d) =>
        d.deviceId === deviceId && Object.entries(extra).every(([k, v]) => d[k] === v));
    }
    return models().AppAnalysis.countDocuments({ deviceId, ...extra });
  },
};

const threatRepo = {
  async create(doc) {
    if (useMemory()) return mem.create('threats', doc);
    return (await models().Threat.create(doc)).toObject();
  },
  async list(deviceId, { limit = 20, channel, acknowledged } = {}) {
    if (useMemory()) {
      return mem.find('threats', (d) =>
        d.deviceId === deviceId &&
        (channel === undefined || d.channel === channel) &&
        (acknowledged === undefined || d.acknowledged === acknowledged))
        .sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt))
        .slice(0, limit);
    }
    const q = { deviceId };
    if (channel !== undefined) q.channel = channel;
    if (acknowledged !== undefined) q.acknowledged = acknowledged;
    return models().Threat.find(q).sort({ createdAt: -1 }).limit(limit).lean();
  },
  async countActive(deviceId) {
    if (useMemory()) {
      return mem.count('threats', (d) => d.deviceId === deviceId && !d.acknowledged);
    }
    return models().Threat.countDocuments({ deviceId, acknowledged: false });
  },
  async acknowledge(id, acknowledged = true) {
    if (useMemory()) return mem.updateById('threats', id, { acknowledged });
    return models().Threat.findByIdAndUpdate(id, { acknowledged }, { new: true }).lean();
  },
};

const articleRepo = {
  async list(category) {
    if (useMemory()) {
      return mem.find('articles', (d) => !category || d.category === category)
        .sort((a, b) => (a.order || 0) - (b.order || 0));
    }
    const q = category ? { category } : {};
    return models().Article.find(q).sort({ order: 1 }).lean();
  },
  async upsert(article) {
    if (useMemory()) return mem.upsertBySlug('articles', article);
    return models().Article.findOneAndUpdate({ slug: article.slug }, article,
      { upsert: true, new: true, setDefaultsOnInsert: true }).lean();
  },
  async count() {
    if (useMemory()) return mem.count('articles');
    return models().Article.countDocuments();
  },
};

module.exports = { scanRepo, appRepo, threatRepo, articleRepo };
