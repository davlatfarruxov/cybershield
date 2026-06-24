'use strict';

const { getDashboard } = require('../services/scoreService');
const { threatRepo, articleRepo } = require('../store/repositories');

const ok = (res, data) => res.json({ ok: true, data });

async function securityScore(req, res) {
  return ok(res, await getDashboard(req.deviceId));
}

async function listThreats(req, res) {
  const { limit, channel, acknowledged } = req.query;
  const threats = await threatRepo.list(req.deviceId, {
    limit: limit ? Number(limit) : 20,
    channel,
    acknowledged: acknowledged === undefined ? undefined : acknowledged === 'true',
  });
  return ok(res, threats.map(shapeThreat));
}

async function acknowledgeThreat(req, res) {
  const updated = await threatRepo.acknowledge(req.params.id, req.body?.acknowledged !== false);
  if (!updated) {
    const e = new Error('Threat not found');
    e.status = 404;
    throw e;
  }
  return ok(res, shapeThreat(updated));
}

async function listArticles(req, res) {
  const articles = await articleRepo.list(req.query.category);
  return ok(res, articles.map(({ _id, __v, createdAt, updatedAt, ...rest }) => rest));
}

function shapeThreat(t) {
  return {
    id: t._id,
    channel: t.channel,
    title: t.title,
    description: t.description,
    severity: t.severity,
    acknowledged: t.acknowledged,
    createdAt: t.createdAt,
  };
}

module.exports = { securityScore, listThreats, acknowledgeThreat, listArticles };
