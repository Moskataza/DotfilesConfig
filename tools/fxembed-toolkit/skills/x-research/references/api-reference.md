# FxEmbed v2 API Reference (Local Service)

Local endpoint: `http://127.0.0.1:8787` with header `Host: api.fxtwitter.com`.

## Endpoints Covered by `fxembed-ctl.mjs`

| Command | Endpoint | Key Options |
| --- | --- | --- |
| `post <id-or-url>` | `GET /2/status/:id` | Accepts numeric ID or `x.com/.../status/...` URL |
| `thread <id-or-url>` | `GET /2/thread/:id` | Returns unrolled author thread chain |
| `replies <id-or-url>` | `GET /2/conversation/:id` | `--rank likes\|recency`, `--cursor` |
| `profile <handle>` | `GET /2/profile/:handle` | Handle without `@`, or `id:<numeric_id>` |
| `timeline <handle>` | `GET /2/profile/:handle/statuses` | `--count 1..100`, `--replies`, `--cursor` |
| `trends` | `GET /2/trends` | `--type trending\|news\|sports\|entertainment`, `--count 1..50` |

## Direct Curl Fallback (Debugging Only)

Always bypass the HTTP proxy for loopback and pass the API Host header and User-Agent:

```bash
curl --noproxy '*' -sS -H "Host: api.fxtwitter.com" -H "User-Agent: fxembed-toolkit/1.0" \
  'http://127.0.0.1:8787/2/status/20'
```
