import {createClient} from '@libsql/client';import fs from 'node:fs';
if(!process.env.TURSO_DATABASE_URL)throw Error('Set TURSO_DATABASE_URL and TURSO_AUTH_TOKEN first.');
const client=createClient({url:process.env.TURSO_DATABASE_URL,authToken:process.env.TURSO_AUTH_TOKEN});
const tables=await client.execute("SELECT name FROM sqlite_master WHERE type='table' AND name='users'");
if(tables.rows.length)throw Error('Database already has a schema. Do not replay initial migration; use a reviewed forward migration.');
await client.executeMultiple(fs.readFileSync('drizzle/0000_booking.sql','utf8'));console.log('Initial booking schema applied. No demo data inserted.');client.close();
