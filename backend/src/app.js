'use strict';

const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');

const routes = require('./routes');
const { deviceId, notFound, errorHandler } = require('./middleware');

function createApp() {
  const app = express();

  app.use(helmet());
  app.use(cors({ origin: process.env.CORS_ORIGIN || '*' }));
  app.use(express.json({ limit: '256kb' }));
  if (process.env.NODE_ENV !== 'test') app.use(morgan('dev'));

  app.use(deviceId);

  app.get('/', (_req, res) =>
    res.json({ ok: true, data: { name: 'CyberShield API', version: '1.0.0' } }));

  app.use('/api', routes);

  app.use(notFound);
  app.use(errorHandler);

  return app;
}

module.exports = { createApp };
