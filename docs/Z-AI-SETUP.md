# Z.AI GLM 4.7 Setup Guide

This guide explains how to configure LibreChatty to use Z.AI's GLM 4.7 model instead of or in addition to OpenAI.

## Prerequisites

- Z.AI subscription ($3/month, $7/month, or $15/month plan)
- Z.AI API key from https://z.ai

## Configuration Steps

### Step 1: Get Your Z.AI API Key

1. Visit https://z.ai and sign in to your account
2. Navigate to the API/Developer section
3. Generate a new API key or copy your existing key
4. Save this key securely - you'll need it in the next step

### Step 2: Configure Environment Variables

1. Create or edit the `.env` file in the LibreChatty root directory:
   ```bash
   cp .env.example .env
   ```

2. Add your Z.AI API key to the `.env` file:
   ```env
   # Add this to the "Known Endpoints" section
   Z_AI_API_KEY=your_actual_api_key_here
   ```

   Replace `your_actual_api_key_here` with the API key from Step 1.

### Step 3: Create librechat.yaml Configuration

Create a `librechat.yaml` file in the LibreChatty root directory with the following content:

```yaml
# LibreChat Configuration File
version: 1.1.8

endpoints:
  custom:
    # Z.AI GLM 4.7 Configuration
    - name: 'Z.AI'
      apiKey: '${Z_AI_API_KEY}'
      baseURL: 'https://api.z.ai/api/paas/v4/'

      models:
        default:
          - 'glm-4.7'
          - 'glm-4.7-flash'
        fetch: false

      titleConvo: true
      titleModel: 'glm-4.7-flash'
      modelDisplayLabel: 'Z.AI GLM'
```

### Step 4: Restart LibreChatty

Restart your LibreChatty instance to load the new configuration:

```bash
# If using Docker Compose
docker compose down && docker compose up -d

# If running locally
npm run backend  # Restart the backend server
```

### Step 5: Verify Configuration

1. Open LibreChatty in your browser
2. Look for "Z.AI GLM" in the model selector dropdown
3. Select either `glm-4.7` or `glm-4.7-flash`
4. Start a conversation to test the connection

## Available Models

- **glm-4.7**: Full reasoning model with 200K context window
- **glm-4.7-flash**: Faster variant optimized for speed

## Subscription Tiers

Z.AI offers three subscription tiers:

- **$3/month**: Basic tier with 3× usage
- **$7/month**: Middle tier with additional features
- **$15/month**: Premium tier with maximum usage

All tiers include access to GLM 4.7 models and integration with coding tools like Claude Code.

## Troubleshooting

### Model Not Appearing

- Check that `.env` file contains `Z_AI_API_KEY`
- Verify `librechat.yaml` exists and has correct syntax
- Restart the LibreChatty server
- Check server logs for configuration errors

### API Connection Errors

- Verify your Z.AI API key is valid and active
- Check your Z.AI subscription status at https://z.ai/subscribe
- Ensure the base URL is correct: `https://api.z.ai/api/paas/v4/`

### Rate Limiting

- Z.AI enforces rate limits based on your subscription tier
- Consider upgrading your plan if you hit limits frequently

## Additional Configuration Options

You can customize the Z.AI endpoint with these optional settings:

```yaml
- name: 'Z.AI'
  apiKey: '${Z_AI_API_KEY}'
  baseURL: 'https://api.z.ai/api/paas/v4/'
  models:
    default:
      - 'glm-4.7'
      - 'glm-4.7-flash'

  # Optional: Custom icon
  iconURL: 'https://z.ai/favicon.ico'

  # Optional: Enable conversation summarization
  summarize: true
  summaryModel: 'glm-4.7-flash'

  # Optional: Custom headers
  headers:
    X-Custom-Header: 'value'

  # Optional: Add custom parameters to API requests
  addParams:
    temperature: 0.7
    max_tokens: 4096
```

## Resources

- [Z.AI Documentation](https://docs.z.ai/guides/llm/glm-4.7)
- [GLM 4.7 Blog Post](https://z.ai/blog/glm-4.7)
- [Z.AI Subscription Plans](https://z.ai/subscribe)
- [LibreChat Custom Endpoints Documentation](https://www.librechat.ai/docs/configuration/librechat_yaml/ai_endpoints)

## Support

For Z.AI-specific issues, contact Z.AI support at their developer portal.
For LibreChatty configuration help, see the official documentation or GitHub issues.
