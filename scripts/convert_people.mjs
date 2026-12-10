import {NodeIO} from '@gltf-transform/core';
import {ALL_EXTENSIONS} from '@gltf-transform/extensions';
import {dequantize} from '@gltf-transform/functions';
import {MeshoptDecoder} from 'meshoptimizer';
import fs from 'node:fs/promises';
import path from 'node:path';
await MeshoptDecoder.ready;
const io = new NodeIO().registerExtensions(ALL_EXTENSIONS).registerDependencies({'meshopt.decoder':MeshoptDecoder});
const dir=process.argv[2];
for(const file of await fs.readdir(dir)){
 if(!file.endsWith('.glb')) continue;
 const p=path.join(dir,file);
 try {
   const doc=await io.read(p);
   for(const ext of doc.getRoot().listExtensionsUsed()) if(ext.extensionName==='EXT_meshopt_compression') ext.dispose();
   await doc.transform(dequantize());
   const buffer=await io.writeBinary(doc);
   const jsonLen=new DataView(buffer.buffer,buffer.byteOffset,buffer.byteLength).getUint32(12,true);
   const json=JSON.parse(new TextDecoder().decode(buffer.slice(20,20+jsonLen)));
   const unsupported=(json.extensionsRequired||[]).filter(n=>['EXT_meshopt_compression','KHR_mesh_quantization','KHR_draco_mesh_compression','EXT_texture_webp','KHR_texture_basisu'].includes(n));
   if(unsupported.length) throw new Error('unsupported extensions '+unsupported);
   await fs.writeFile(p,buffer);
   console.log('CHARACTER_CONVERTED',file,buffer.byteLength,json.animations?.map(a=>a.name));
 }catch(e){console.log('CHARACTER_REJECTED',file,String(e)); await fs.unlink(p);}
}
