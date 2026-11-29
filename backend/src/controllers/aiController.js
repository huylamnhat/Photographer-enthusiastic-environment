const {
  DEFAULT_SUGGESTIONS,
  getRuntimeGeminiConfig,
  generatePhotographyAnswer,
} = require('../services/geminiService');

exports.getAiStatus = (req, res) => {
  res.set('Cache-Control', 'no-store');
  const { apiKey, model } = getRuntimeGeminiConfig();
  return res.json({
    success: true,
    configured: Boolean(apiKey),
    provider: 'Google Gemini',
    model,
    suggested_questions: DEFAULT_SUGGESTIONS,
  });
};

exports.chatWithAssistant = async (req, res) => {
  res.set('Cache-Control', 'no-store');
  const { message, history } = req.body || {};
  const cleanMessage = String(message || '').trim();

  if (!cleanMessage) {
    return res.status(400).json({
      success: false,
      message: 'Vui lòng nhập câu hỏi cho Trợ lý AI.',
    });
  }

  if (cleanMessage.length > 2000) {
    return res.status(400).json({
      success: false,
      message: 'Câu hỏi quá dài (tối đa 2000 ký tự).',
    });
  }

  try {
    const result = await generatePhotographyAnswer({
      message: cleanMessage,
      history: Array.isArray(history) ? history : [],
      user: req.user || {},
    });

    return res.json({
      success: true,
      data: result,
    });
  } catch (err) {
    console.error('[AI Chat Error]:', err);
    return res.status(500).json({
      success: false,
      message: 'Trợ lý AI đang bận, vui lòng thử lại sau.',
    });
  }
};
