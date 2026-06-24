'use strict';

const mongoose = require('mongoose');
const { Schema } = mongoose;

const ScanSchema = new Schema({
  deviceId: { type: String, index: true },
  url: String,
  normalizedUrl: String,
  domain: { type: String, index: true },
  verdict: { type: String, enum: ['safe', 'warning', 'dangerous'] },
  score: Number,
  reasons: [String],
  signals: [{ key: String, label: String, weight: Number }],
  source: { type: String, enum: ['manual', 'share'], default: 'manual' },
}, { timestamps: true });
ScanSchema.index({ deviceId: 1, createdAt: -1 });

const AppAnalysisSchema = new Schema({
  deviceId: { type: String, index: true },
  appName: String,
  packageName: String,
  developer: String,
  isKnownDeveloper: Boolean,
  permissions: [String],
  riskLevel: { type: String, enum: ['low', 'medium', 'high'] },
  score: Number,
  findings: [{ permission: String, category: String, weight: Number, reason: String }],
}, { timestamps: true });

const ThreatSchema = new Schema({
  deviceId: { type: String, index: true },
  channel: { type: String, enum: ['link', 'app', 'sms', 'call', 'wifi'], default: 'link' },
  title: String,
  description: String,
  severity: { type: String, enum: ['low', 'medium', 'high'], default: 'high' },
  refId: { type: Schema.Types.ObjectId },
  acknowledged: { type: Boolean, default: false },
}, { timestamps: true });

const ArticleSchema = new Schema({
  slug: { type: String, unique: true },
  title: String,
  category: { type: String, enum: ['phishing', 'scams', 'social-engineering', 'passwords', '2fa'] },
  icon: String,
  summary: String,
  body: String,
  readMinutes: Number,
  order: Number,
}, { timestamps: true });

module.exports = {
  Scan: mongoose.model('Scan', ScanSchema),
  AppAnalysis: mongoose.model('AppAnalysis', AppAnalysisSchema),
  Threat: mongoose.model('Threat', ThreatSchema),
  Article: mongoose.model('Article', ArticleSchema),
};
