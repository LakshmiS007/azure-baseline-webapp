const express = require('express');

const app = express();

// Home page
app.get('/', (req, res) => {
  res.json({
    message: 'Hello from Azure Baseline Web App',
    version: process.env.APP_VERSION || 'local'
  });
});

// Health check - used by App Service and App Gateway to know the app is alive
app.get('/health', (req, res) => {
  res.status(200).json({ status: 'healthy' });
});

module.exports = app;
