import {createClient} from '@libsql/client';
let client;
export function connectDatabase(){if(!process.env.TURSO_DATABASE_URL)return null;client??=createClient({url:process.env.TURSO_DATABASE_URL,authToken:process.env.TURSO_AUTH_TOKEN});return adapt(client)}
export function adapt(client){return {prepare(sql){return {bind(...args){const query={sql,args};return {query,async first(){return (await client.execute(query)).rows[0]||null},async all(){return {results:(await client.execute(query)).rows}},async run(){const r=await client.execute(query);return {meta:{changes:r.rowsAffected}}}}}}},async batch(statements){const results=await client.batch(statements.map(s=>s.query),'write');return results.map(r=>({meta:{changes:r.rowsAffected}}))}}}
