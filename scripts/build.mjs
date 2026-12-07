import fs from 'node:fs';
fs.rmSync('dist',{recursive:true,force:true});fs.mkdirSync('dist/client',{recursive:true});fs.cpSync('public','dist/client',{recursive:true});console.log('Built standalone frontend for Vercel; backend is in api/handler.js.');
