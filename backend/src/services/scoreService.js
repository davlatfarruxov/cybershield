'use strict';

const { scanRepo, appRepo, threatRepo } = require('../store/repositories');

function ratingFor(score) {
  if (score >= 80) return 'Excellent';
  if (score >= 60) return 'Good';
  if (score >= 40) return 'Fair';
  return 'At risk';
}

/**
 * Derive the dashboard snapshot for a device from persisted history.
 * The Security Score is always computed, never hand-maintained.
 */
async function getDashboard(deviceId) {
  const [linksScanned, dangerousLinks, appsAnalyzed, highRiskApps, activeThreats, lastScanAt] =
    await Promise.all([
      scanRepo.count(deviceId),
      scanRepo.count(deviceId, { verdict: 'dangerous' }),
      appRepo.count(deviceId),
      appRepo.count(deviceId, { riskLevel: 'high' }),
      threatRepo.countActive(deviceId),
      scanRepo.lastAt(deviceId),
    ]);

  // Start at 100, subtract capped penalties for risky history.
  let score = 100;
  score -= Math.min(40, dangerousLinks * 8);
  score -= Math.min(30, highRiskApps * 6);
  score -= Math.min(25, activeThreats * 5);

  // Reward a clean history (scanned things, found nothing dangerous).
  const cleanScans = linksScanned - dangerousLinks;
  if (linksScanned > 0 && dangerousLinks === 0) {
    score += Math.min(10, cleanScans);
  }

  score = Math.max(0, Math.min(100, Math.round(score)));

  return {
    securityScore: score,
    rating: ratingFor(score),
    linksScanned,
    dangerousLinks,
    appsAnalyzed,
    activeThreats,
    lastScanAt,
  };
}

module.exports = { getDashboard, ratingFor };
