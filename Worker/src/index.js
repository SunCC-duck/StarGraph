/**
 * 星格图谱 - DeepSeek API 代理 (Cloudflare Worker)
 *
 * 职责:
 *   1. 校验 App Secret —— 防止 DeepSeek API Key 泄露
 *   2. 设备级速率限制 —— 防止滥用 (MVP 阶段用内存计数, 生产环境切 KV)
 *   3. 转发请求到 DeepSeek API —— 支持流式/非流式
 */

// ── 配置 ──
// 生产环境通过 wrangler secret put 设置, 这里仅作本地调试 fallback
const DEEPSEEK_API_URL = 'https://api.deepseek.com/v1/chat/completions';
const DEEPSEEK_API_KEY = env => env.DEEPSEEK_API_KEY;

// 免费用户: 每小时最多 N 次 (可调整)
const RATE_LIMIT_PER_HOUR = 5;
const RATE_LIMIT_WINDOW_MS = 60 * 60 * 1000; // 1 小时

// ── 内存速率限制器 ──
// 注意: Worker 冷启动会清空, 仅适合 MVP。生产请切到 KV / Durable Object。
const rateStore = new Map();

function checkRateLimit(deviceId) {
  const now = Date.now();
  const key = `rate:${deviceId}`;
  const entry = rateStore.get(key);

  if (!entry || now - entry.windowStart > RATE_LIMIT_WINDOW_MS) {
    // 新窗口
    rateStore.set(key, { windowStart: now, count: 1 });
    return { allowed: true, remaining: RATE_LIMIT_PER_HOUR - 1 };
  }

  if (entry.count >= RATE_LIMIT_PER_HOUR) {
    const resetIn = Math.ceil((entry.windowStart + RATE_LIMIT_WINDOW_MS - now) / 1000 / 60);
    return {
      allowed: false,
      remaining: 0,
      resetInMinutes: resetIn,
    };
  }

  entry.count++;
  return { allowed: true, remaining: RATE_LIMIT_PER_HOUR - entry.count };
}

// ── 构建 DeepSeek 请求体 ──
function buildDeepSeekBody(body, env) {
  const { messages, stream = false, max_tokens = 800, temperature = 0.7 } = body;

  return {
    model: 'deepseek-chat',
    messages,
    stream,
    max_tokens,
    temperature,
  };
}

// ── 流式转发 ──
// 逐块透传 DeepSeek 的 SSE 响应给客户端
async function streamResponse(deepseekBody, deepseekKey) {
  const response = await fetch(DEEPSEEK_API_URL, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${deepseekKey}`,
    },
    body: JSON.stringify(deepseekBody),
  });

  if (!response.ok) {
    const errorBody = await response.text();
    return new Response(errorBody, {
      status: response.status,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  // 透传 SSE 流
  return new Response(response.body, {
    status: 200,
    headers: {
      'Content-Type': 'text/event-stream',
      'Cache-Control': 'no-cache',
      Connection: 'keep-alive',
    },
  });
}

// ── 非流式转发 ──
async function jsonResponse(deepseekBody, deepseekKey) {
  const response = await fetch(DEEPSEEK_API_URL, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${deepseekKey}`,
    },
    body: JSON.stringify(deepseekBody),
  });

  const data = await response.json();

  return new Response(JSON.stringify(data), {
    status: response.status,
    headers: { 'Content-Type': 'application/json' },
  });
}

// ── 主入口 ──
export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);

    // ── 健康检查 ──
    if (url.pathname === '/health') {
      return new Response(JSON.stringify({ status: 'ok', timestamp: Date.now() }), {
        headers: { 'Content-Type': 'application/json' },
      });
    }

    // ── 仅接受 POST /api/chat ──
    if (url.pathname !== '/api/chat' || request.method !== 'POST') {
      return new Response(JSON.stringify({ error: 'Not found' }), {
        status: 404,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    // ── 1. 校验 App Secret ──
    const appSecret = request.headers.get('X-App-Secret');
    if (appSecret !== env.APP_SECRET) {
      return new Response(JSON.stringify({ error: 'Unauthorized' }), {
        status: 401,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    // ── 2. 速率限制 ──
    const deviceId = request.headers.get('X-Device-Id') || 'unknown';
    const rateResult = checkRateLimit(deviceId);

    if (!rateResult.allowed) {
      return new Response(
        JSON.stringify({
          error: 'Rate limit exceeded',
          retryAfterMinutes: rateResult.resetInMinutes,
        }),
        {
          status: 429,
          headers: {
            'Content-Type': 'application/json',
            'Retry-After': String(rateResult.resetInMinutes * 60),
          },
        }
      );
    }

    // ── 3. 解析请求体 ──
    let body;
    try {
      body = await request.json();
    } catch {
      return new Response(JSON.stringify({ error: 'Invalid JSON' }), {
        status: 400,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    if (!body.messages || !Array.isArray(body.messages)) {
      return new Response(JSON.stringify({ error: 'Invalid request: messages required' }), {
        status: 400,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    // ── 4. 转发到 DeepSeek ──
    const deepseekKey = DEEPSEEK_API_KEY(env);
    const deepseekBody = buildDeepSeekBody(body, env);

    try {
      if (body.stream) {
        return await streamResponse(deepseekBody, deepseekKey);
      }
      const response = await jsonResponse(deepseekBody, deepseekKey);

      // 附加速率限制信息到响应头
      const newResponse = new Response(response.body, response);
      newResponse.headers.set('X-RateLimit-Remaining', String(rateResult.remaining));
      newResponse.headers.set('X-RateLimit-Limit', String(RATE_LIMIT_PER_HOUR));

      return newResponse;
    } catch (err) {
      console.error('DeepSeek API error:', err);
      return new Response(
        JSON.stringify({ error: 'AI service temporarily unavailable, please retry later' }),
        {
          status: 502,
          headers: { 'Content-Type': 'application/json' },
        }
      );
    }
  },
};
