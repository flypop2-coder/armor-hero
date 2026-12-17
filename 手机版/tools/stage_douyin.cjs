const path = require('node:path'), fs = require('node:fs');
const esbuild=require('esbuild'), babylon=require('babylon');
const source=path.resolve(__dirname,'../douyin');
if(!process.argv[2])throw Error('Usage: node stage_douyin.cjs <new-output-directory>');
const output=path.resolve(process.argv[2]);
if(fs.existsSync(output))throw Error('Use a new output directory to prevent stale files: '+output);
fs.cpSync(source, output, {recursive:true});
for (const entry of fs.readdirSync(source,{recursive:true}).filter(e => e.endsWith('.js'))) {
  const {code} = esbuild.transformSync(fs.readFileSync(path.join(source, entry),'utf8'),{target:'es2016',loader:'js',sourcefile:entry});
  babylon.parse(code,{sourceType:'script'});
  fs.writeFileSync(path.join(output,entry),code);
}
