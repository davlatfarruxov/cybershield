'use strict';

const rateLimit = require('express-rate-limit');

// Resolve an anonymous device id from header (no PII). Falls back to IP.
function deviceId(req, _res, next) {
  req.deviceId = req.get('X-Device-Id') || `ip:${req.ip}`;
  next();
}

const scanLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: Number(process.env.RATE_LIMIT_MAX || 100),
  standardHeaders: true,
  legacyHeaders: false,
  message: { ok: false, error: { code: 'RATE_LIMITED', message: 'Too many requests, slow down.' } },
});

function notFound(_req, res) {
  res.status(404).json({ ok: false, error: { code: 'NOT_FOUND', message: 'Resource not found' } });
}

// eslint-disable-next-line no-unused-vars
function errorHandler(err, _req, res, _next) {
  const status = err.status || (err.message && /required|invalid/i.test(err.message) ? 400 : 500);
  const code = status === 400 ? 'BAD_REQUEST' : 'SERVER_ERROR';
  if (status >= 500) console.error(err);
  res.status(status).json({ ok: false, error: { code, message: err.message || 'Server error' } });
}

// Wrap async handlers so thrown errors hit errorHandler.
const asyncH = (fn) => (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next);

module.exports = { deviceId, scanLimiter, notFound, errorHandler, asyncH };
