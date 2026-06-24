'use strict';

const { scanUrl } = require('../services/linkScanner');
const { scanRepo, threatRepo } = require('../store/repositories');

const ok = (res, data, status = 200) => res.status(status).json({ ok: true, data });

async function scanLink(req, res) {
  const { url, source } = req.body || {};
  if (!url) {
    const e = new Error('url is required');
    e.status = 400;
    throw e;
  }

  const result = scanUrl(url); // may throw "Invalid URL" -> 400 via errorHandler

  const scan = await scanRepo.create({
    deviceId: req.deviceId,
    url: result.url,
    normalizedUrl: result.normalizedUrl,
    domain: result.domain,
    verdict: result.verdict,
    score: result.score,
    reasons: result.reasons,
    signals: result.signals,
    source: source === 'share' ? 'share' : 'manual',
  });

  // A dangerous verdict raises a threat alert for the dashboard.
  if (result.verdict === 'dangerous') {
    await threatRepo.create({
      deviceId: req.deviceId,
      channel: 'link',
      title: 'Dangerous link blocked',
      description: 'This link appears suspicious and may be unsafe.',
      severity: 'high',
      refId: scan._id,
    });
  }

  return ok(res, { id: scan._id, ...result }, 201);
}

module.exports = { scanLink };
