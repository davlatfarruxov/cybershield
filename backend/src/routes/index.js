'use strict';

const express = require('express');
const { asyncH, scanLimiter } = require('../middleware');
const scanController = require('../controllers/scanController');
const appController = require('../controllers/appController');
const dashboard = require('../controllers/dashboardController');

const router = express.Router();

router.get('/health', (_req, res) => res.json({ ok: true, data: { status: 'up' } }));

router.post('/scan-link', scanLimiter, asyncH(scanController.scanLink));
router.post('/analyze-app', scanLimiter, asyncH(appController.analyze));

router.get('/security-score', asyncH(dashboard.securityScore));

router.get('/threats', asyncH(dashboard.listThreats));
router.patch('/threats/:id', asyncH(dashboard.acknowledgeThreat));

router.get('/articles', asyncH(dashboard.listArticles));

module.exports = router;
