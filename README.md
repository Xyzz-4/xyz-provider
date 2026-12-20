# xyz-provider

OpenCode-backed API gateway. OpenAI + Anthropic format dono support hai, Claude Code me direct use hota hai.

## One-command setup (new server)

```bash
git clone https://github.com/Xyzz-4/xyz-provider.git
cd xyz-provider
bash install.sh freexyz free.example.com
```

- Pehla argument: API key (apni marzi ki rakho)
- Dusra argument: domain (DNS A record pehle server IP par lagao, HTTPS auto banega)
- Domain nahi diya to API sirf `http://127.0.0.1:3210/v1` par chalegi

## Use

- OpenAI format: Base URL `https://your.domain/v1`, key jo set ki
- Claude Code:
  ```
  ANTHROPIC_BASE_URL=https://your.domain
  ANTHROPIC_API_KEY=freexyz
  ANTHROPIC_MODEL=claude-sonnet-4-5-xyz
  ```
- Models: sonnet/opus/haiku XYZ + saare free models `claude-<model>-xyz`
- Thinking level (low/medium/high) model ke apne variant me pass hota hai
- Tool calls support hai (file read/write Claude Code se)
- Free limit aaye to baaki models try hote hain, phir 429 with retry time
- RAM load zyada ho to ye service pehle band hogi, dusri services safe rahengi
