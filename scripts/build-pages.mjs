import fs from 'node:fs';
fs.rmSync('pages',{recursive:true,force:true});
fs.mkdirSync('pages',{recursive:true});
for(const name of fs.readdirSync('public')){
 let content=fs.readFileSync('public/'+name,'utf8');
 if(name.endsWith('.html')||name.endsWith('.js')){
 content=content.replaceAll('"/','"/chargeway-ev/').replaceAll("'/","'/chargeway-ev/").replaceAll('`/','`/chargeway-ev/');
 content=content.replaceAll('/chargeway-ev/kWh','/kWh');
 }
 if(name.endsWith('.html')) content=content.replaceAll('experience.js','experience.js?v='+Date.now()).replaceAll('experience.css','experience.css?v='+Date.now());
 fs.writeFileSync('pages/'+name,content);
}
fs.copyFileSync('pages/index.html','pages/404.html');
fs.writeFileSync('pages/.nojekyll','');
