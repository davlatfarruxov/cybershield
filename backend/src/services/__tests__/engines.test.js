'use strict';

const test = require('node:test');
const assert = require('node:assert');

const { scanUrl } = require('../linkScanner');
const { analyzeApp } = require('../appAnalyzer');

test('scanUrl flags an obvious phishing URL as dangerous', () => {
  const r = scanUrl('http://paypal-secure.account-verify.tk/login');
  assert.strictEqual(r.verdict, 'dangerous');
  assert.ok(r.score >= 60);
  assert.ok(r.reasons.length > 0);
});

test('scanUrl marks a clean HTTPS site as safe', () => {
  const r = scanUrl('https://www.google.com');
  assert.strictEqual(r.verdict, 'safe');
});

test('scanUrl flags an IP-address login as risky', () => {
  const r = scanUrl('http://192.168.0.1/login');
  assert.ok(['warning', 'dangerous'].includes(r.verdict));
});

test('scanUrl throws on empty input', () => {
  assert.throws(() => scanUrl(''));
});

test('analyzeApp rates an SMS-reading flashlight as high risk', () => {
  const r = analyzeApp({
    appName: 'Flashlight',
    isKnownDeveloper: false,
    permissions: [
      'android.permission.READ_SMS',
      'android.permission.READ_CONTACTS',
      'android.permission.CAMERA',
    ],
  });
  assert.strictEqual(r.riskLevel, 'high');
  assert.ok(r.dangerousCount >= 2);
});

test('analyzeApp rates a minimal app as low risk', () => {
  const r = analyzeApp({
    appName: 'Notes',
    isKnownDeveloper: true,
    permissions: ['android.permission.INTERNET'],
  });
  assert.strictEqual(r.riskLevel, 'low');
});
