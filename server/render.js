import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { handle } from './handler.js';
const root = path.resolve('dist/client');
http.createServer(async (req,res) => {
 try {
  const origin = process.env.APP_URL || 'http://localhost:' + (process.env.PORT || 3000);
  const url = new URL(req.url,origin);
  if(url.pathname.startsWith('/api/')) {
   let body = ''; for await(const chunk of req) { body += chunk; if(body.length > 65536) { res.writeHead(413); res.end('Request too large'); return; } }
   const headers = new Headers();
   for(const [key,value] of Object.entries(req.headers)) if(value !== undefined && !key.startsWith('oai-')) headers.set(key,Array.isArray(value)?value.join(', '):value);
   const result = await handle(new Request(url,{method:req.method,headers,body:['GET','HEAD'].includes(req.method)?undefined:body}));
   res.statusCode=result.status;
   result.headers.forEach((value,key)=>{if(key!=='set-cookie')res.setHeader(key,value)});
   const cookies=result.headers.getSetCookie(); if(cookies.length)res.setHeader('Set-Cookie',cookies);
   res.end(Buffer.from(await result.arrayBuffer())); return;
  }
  const name=url.pathname==='/directory'?'explore.html':url.pathname.includes('.')?url.pathname.slice(1):'index.html';
  const file=path.resolve(root,name);
  if(!file.startsWith(root+path.sep)||!fs.existsSync(file)){res.writeHead(404);res.end('Not found');return;}
  res.setHeader('Content-Type',file.endsWith('.js')?'text/javascript':file.endsWith('.css')?'text/css':'text/html');
  res.setHeader('X-Content-Type-Options','nosniff');res.setHeader('Cache-Control','no-cache');
  res.end(fs.readFileSync(file));
 } catch {res.writeHead(500);res.end('Unable to process request');}
}).listen(Number(process.env.PORT)||3000,'0.0.0.0');
