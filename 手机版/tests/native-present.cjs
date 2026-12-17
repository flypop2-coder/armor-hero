const assert=require('node:assert/strict');
const {createNativePresenter}=require('../douyin/native-present');
const packing=new Map([[8,8],[9,1280],[10,2],[11,3]]);
let read={name:'read'},draw=null,pack={name:'pack'},reads=0,creates=0,shown=[];
const gl={
 DRAW_FRAMEBUFFER_BINDING:1,READ_FRAMEBUFFER_BINDING:2,PIXEL_PACK_BUFFER_BINDING:3,
 READ_FRAMEBUFFER:4,PIXEL_PACK_BUFFER:5,RGBA:6,UNSIGNED_BYTE:7,
 PACK_ALIGNMENT:8,PACK_ROW_LENGTH:9,PACK_SKIP_PIXELS:10,PACK_SKIP_ROWS:11,
 pixelStorei(option,value){packing.set(option,value);},
 getParameter(name){return name>=8?packing.get(name):name===1?draw:name===2?read:pack;},
 bindFramebuffer(target,value){assert.equal(target,4);read=value;},
 bindBuffer(target,value){assert.equal(target,5);pack=value;},
 blitFramebuffer(){},
 readPixels(x,y,w,h,format,type,destination){
  assert.equal(read,null);assert.equal(pack,null);assert.deepEqual([...packing.values()],[4,0,0,0]);reads++;
  destination.set(Array.from({length:w*h*4},(_,i)=>i));
 }
};
const source={width:2,height:2},screen={width:0,height:0};
const context={createImageData(w,h){creates++;return {width:w,height:h,data:new Uint8ClampedArray(w*h*4)};},putImageData(image){shown.push([...image.data]);}};
const oldRead=read,oldPack=pack,p=createNativePresenter(gl,source,screen,context);
p.present();assert.equal(reads,0);
gl.blitFramebuffer();p.present();
assert.deepEqual(shown[0],[8,9,10,11,12,13,14,15,0,1,2,3,4,5,6,7]);
assert.equal(read,oldRead);assert.equal(pack,oldPack);assert.deepEqual(screen,source);
p.present();assert.equal(shown.length,1,'An unchanged frame must not erase the screen');
draw={};gl.blitFramebuffer();p.present();assert.equal(reads,1,'Offscreen rendering must not replace the display');
draw=null;gl.blitFramebuffer();p.present();assert.equal(creates,1,'Reuse transfer memory');
source.width=1;gl.blitFramebuffer();p.present();assert.equal(creates,2);assert.equal(screen.width,1);
assert.deepEqual([...packing.values()],[8,1280,2,3]);
console.log('native-present: frame retention, pixel orientation, GL state and resize passed');
