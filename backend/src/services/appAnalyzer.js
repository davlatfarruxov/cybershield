'use strict';

/**
 * AppAnalyzer — maps Android permissions to a risk score + findings.
 * Designed so an APK-manifest parser (on device or server) can feed the same engine.
 */

// Curated permission risk table. weight contributes to the 0-100 score.
const PERMISSION_TABLE = {
  'android.permission.READ_SMS':            { category: 'dangerous', weight: 25, reason: 'Can read your text messages' },
  'android.permission.SEND_SMS':            { category: 'dangerous', weight: 25, reason: 'Can send text messages (premium SMS fraud risk)' },
  'android.permission.RECEIVE_SMS':         { category: 'dangerous', weight: 20, reason: 'Can intercept incoming SMS (2FA theft risk)' },
  'android.permission.READ_CONTACTS':       { category: 'dangerous', weight: 20, reason: 'Can read your contacts' },
  'android.permission.WRITE_CONTACTS':      { category: 'dangerous', weight: 15, reason: 'Can modify your contacts' },
  'android.permission.READ_CALL_LOG':       { category: 'dangerous', weight: 20, reason: 'Can read your call history' },
  'android.permission.PROCESS_OUTGOING_CALLS': { category: 'dangerous', weight: 18, reason: 'Can monitor outgoing calls' },
  'android.permission.CALL_PHONE':          { category: 'dangerous', weight: 15, reason: 'Can place phone calls (toll fraud risk)' },
  'android.permission.RECORD_AUDIO':        { category: 'dangerous', weight: 22, reason: 'Can record audio with the microphone' },
  'android.permission.CAMERA':              { category: 'dangerous', weight: 15, reason: 'Can access the camera' },
  'android.permission.ACCESS_FINE_LOCATION':{ category: 'tracking',  weight: 18, reason: 'Can track your precise location' },
  'android.permission.ACCESS_BACKGROUND_LOCATION': { category: 'tracking', weight: 22, reason: 'Can track location in the background' },
  'android.permission.READ_EXTERNAL_STORAGE': { category: 'dangerous', weight: 12, reason: 'Can read files on your storage' },
  'android.permission.WRITE_EXTERNAL_STORAGE':{ category: 'dangerous', weight: 12, reason: 'Can modify files on your storage' },
  'android.permission.SYSTEM_ALERT_WINDOW': { category: 'dangerous', weight: 20, reason: 'Can draw over other apps (overlay/tapjacking risk)' },
  'android.permission.REQUEST_INSTALL_PACKAGES': { category: 'dangerous', weight: 22, reason: 'Can install other apps (malware delivery risk)' },
  'android.permission.BIND_ACCESSIBILITY_SERVICE': { category: 'dangerous', weight: 28, reason: 'Can use accessibility services (full device control risk)' },
  'android.permission.READ_PHONE_STATE':    { category: 'tracking',  weight: 10, reason: 'Can read device identifiers' },
  'android.permission.GET_ACCOUNTS':        { category: 'tracking',  weight: 10, reason: 'Can list accounts on the device' },
  'android.permission.QUERY_ALL_PACKAGES':  { category: 'tracking',  weight: 12, reason: 'Can see all installed apps (profiling)' },
  'android.permission.ACCESS_COARSE_LOCATION': { category: 'tracking', weight: 10, reason: 'Can track your approximate location' },
  'android.permission.INTERNET':            { category: 'normal',    weight: 0,  reason: 'Can access the internet (very common)' },
  'android.permission.ACCESS_NETWORK_STATE':{ category: 'normal',    weight: 0,  reason: 'Can view network status (common)' },
  'android.permission.VIBRATE':             { category: 'normal',    weight: 0,  reason: 'Can control vibration (harmless)' },
  'android.permission.WAKE_LOCK':           { category: 'normal',    weight: 0,  reason: 'Can keep the device awake (common)' },
};

function describePermission(perm) {
  if (PERMISSION_TABLE[perm]) return { permission: perm, ...PERMISSION_TABLE[perm] };
  // Unknown permission — small default penalty, treated as tracking-ish.
  return { permission: perm, category: 'unknown', weight: 5, reason: 'Requests an uncommon permission' };
}

function riskLevelFor(value) {
  if (value >= 60) return 'high';
  if (value >= 30) return 'medium';
  return 'low';
}

const SUMMARIES = {
  high: 'This app requests dangerous permissions that are unusual and could put your data at risk.',
  medium: 'This app requests some sensitive permissions. Review them before trusting it.',
  low: 'This app requests mostly standard permissions and appears low risk.',
};

/**
 * Analyze an app permission set.
 * @param {{appName, packageName, developer, isKnownDeveloper, permissions[]}} input
 */
function analyzeApp(input) {
  const permissions = Array.isArray(input.permissions) ? input.permissions : [];
  const findings = permissions.map(describePermission);

  let value = findings.reduce((sum, f) => sum + f.weight, 0);

  const dangerousCount = findings.filter((f) => f.category === 'dangerous').length;
  const trackingCount = findings.filter((f) => f.category === 'tracking').length;

  // Unknown-developer penalty.
  if (input.isKnownDeveloper === false) {
    value += 12;
    findings.push({
      permission: '(meta)', category: 'meta', weight: 12,
      reason: 'Developer is unknown or unverified',
    });
  }

  // Excessive permission count penalty.
  if (permissions.length >= 8) {
    value += 8;
    findings.push({
      permission: '(meta)', category: 'meta', weight: 8,
      reason: `Requests an excessive number of permissions (${permissions.length})`,
    });
  }

  value = Math.max(0, Math.min(100, value));
  const riskLevel = riskLevelFor(value);

  return {
    appName: input.appName || 'Unknown app',
    packageName: input.packageName || '',
    developer: input.developer || 'Unknown',
    isKnownDeveloper: input.isKnownDeveloper !== false,
    permissions,
    riskLevel,
    score: value,
    summary: SUMMARIES[riskLevel],
    findings: findings.sort((a, b) => b.weight - a.weight),
    dangerousCount,
    trackingCount,
  };
}

module.exports = { analyzeApp, riskLevelFor, PERMISSION_TABLE };
