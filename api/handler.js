import { handle } from '../server/handler.js';

function requestBody(request) {
  if (['GET', 'HEAD'].includes(request.method)) return undefined;
  if (typeof request.body === 'string') return request.body;
  if (Buffer.isBuffer(request.body)) return request.body.toString('utf8');

  const contentType = request.headers['content-type'] || '';
  if (contentType.includes('application/x-www-form-urlencoded')) {
    return new URLSearchParams(request.body || {}).toString();
  }
  return JSON.stringify(request.body || {});
}

export default async function handler(request, response) {
  try {
    const origin = process.env.APP_URL;
    if (!origin) {
      response.status(503).json({ error: 'Deployment configuration is incomplete.' });
      return;
    }

    const url = new URL(request.url, origin);
    const route = url.searchParams.get('route');
    if (route) {
      url.pathname = '/api/' + route;
      url.searchParams.delete('route');
    }

    const headers = new Headers();
    for (const [key, value] of Object.entries(request.headers)) {
      if (value !== undefined && !key.startsWith('oai-')) {
        headers.set(key, Array.isArray(value) ? value.join(', ') : value);
      }
    }
    headers.delete('content-length');

    const result = await handle(new Request(url, {
      method: request.method,
      headers,
      body: requestBody(request),
    }));
    response.statusCode = result.status;
    result.headers.forEach((value, key) => {
      if (key !== 'set-cookie') response.setHeader(key, value);
    });
    const cookies = result.headers.getSetCookie();
    if (cookies.length) response.setHeader('Set-Cookie', cookies);
    response.end(Buffer.from(await result.arrayBuffer()));
  } catch {
    response.status(500).json({ error: 'Unable to process the request.' });
  }
}
