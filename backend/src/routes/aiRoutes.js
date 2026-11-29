const express = require('express');
const router = express.Router();
const aiController = require('../controllers/aiController');
const { authenticate } = require('../middleware/auth');

router.get('/status', authenticate, aiController.getAiStatus);
router.post('/chat', authenticate, aiController.chatWithAssistant);

module.exports = router;
