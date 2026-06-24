'use strict';

const { analyzeApp } = require('../services/appAnalyzer');
const { appRepo, threatRepo } = require('../store/repositories');

const ok = (res, data, status = 200) => res.status(status).json({ ok: true, data });

async function analyze(req, res) {
  const body = req.body || {};
  if (!Array.isArray(body.permissions)) {
    const e = new Error('permissions array is required');
    e.status = 400;
    throw e;
  }

  const result = analyzeApp(body);

  const record = await appRepo.create({
    deviceId: req.deviceId,
    appName: result.appName,
    packageName: result.packageName,
    developer: result.developer,
    isKnownDeveloper: result.isKnownDeveloper,
    permissions: result.permissions,
    riskLevel: result.riskLevel,
    score: result.score,
    findings: result.findings,
  });

  if (result.riskLevel === 'high') {
    await threatRepo.create({
      deviceId: req.deviceId,
      channel: 'app',
      title: `High-risk app: ${result.appName}`,
      description: result.summary,
      severity: 'high',
      refId: record._id,
    });
  }

  return ok(res, { id: record._id, ...result }, 201);
}

module.exports = { analyze };
