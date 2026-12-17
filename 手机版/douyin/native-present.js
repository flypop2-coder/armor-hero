'use strict';

// Douyin Android can expose an empty WebGL canvas to Canvas2D.drawImage even
// when readPixels sees a complete frame. Copy only newly rendered pixels into
// the persistent onscreen 2D canvas. Reuse storage to avoid per-frame garbage.
function createNativePresenter(gl, source, screen, context) {
  let changed=false, pixels=null, image=null;
  for(const name of ['blitFramebuffer','drawArrays','drawElements','drawArraysInstanced','drawElementsInstanced','clear']) {
    if(typeof gl[name]!=='function')continue;
    const original=gl[name].bind(gl);
    gl[name]=function(...args) {
      const screenDraw=gl.getParameter(gl.DRAW_FRAMEBUFFER_BINDING)===null;
      if(screenDraw)changed=true;
      const result=original(...args);
      // Scene changes may submit work outside requestAnimationFrame. Capture
      // the final screen blit before the native runtime discards its buffer.
      if(screenDraw && name==='blitFramebuffer')present();
      return result;
    };
  }
  function present(){
      if(!changed)return;
      const width=source.width,height=source.height;
      if(!width||!height)return;
      if(!image||image.width!==width||image.height!==height) {
        screen.width=width;screen.height=height;
        image=context.createImageData(width,height);
        pixels=new Uint8Array(width*height*4);
      }
      const read=gl.getParameter(gl.READ_FRAMEBUFFER_BINDING);
      const pack=gl.getParameter(gl.PIXEL_PACK_BUFFER_BINDING);
      const packOptions=[gl.PACK_ALIGNMENT,gl.PACK_ROW_LENGTH,gl.PACK_SKIP_PIXELS,gl.PACK_SKIP_ROWS];
      const packValues=packOptions.map(option=>gl.getParameter(option));
      gl.bindFramebuffer(gl.READ_FRAMEBUFFER,null);
      gl.bindBuffer(gl.PIXEL_PACK_BUFFER,null);
      // BitmapData readback can leave a padded row layout in WebGL state.
      // Our transfer array is tightly packed, so reset it and restore it later.
      packOptions.forEach((option,index)=>gl.pixelStorei(option,index===0?4:0));
      try {gl.readPixels(0,0,width,height,gl.RGBA,gl.UNSIGNED_BYTE,pixels);}
      finally {
        packOptions.forEach((option,index)=>gl.pixelStorei(option,packValues[index]));
        gl.bindBuffer(gl.PIXEL_PACK_BUFFER,pack);
        gl.bindFramebuffer(gl.READ_FRAMEBUFFER,read);
      }
      const stride=width*4;
      for(let row=0;row<height;row++) {
        image.data.set(pixels.subarray(row*stride,(row+1)*stride),(height-row-1)*stride);
      }
      context.putImageData(image,0,0);
      changed=false;
  }
  return {present};
}
module.exports={createNativePresenter};
