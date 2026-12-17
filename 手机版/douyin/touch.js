'use strict';
// One finger owns one control; releasing it never releases another finger's key.
function createTouch(call, fallback) {
  const touches=new Map(),counts=new Map(),captured=new Set();let controls=[];
  // Exit requires a completed tap; cancellation and focus loss only release keys.
  const key=(code,down)=>code===-2?null:call('armorMobileInput',code,down);
  function acquire(id,code){touches.set(id,code);counts.set(code,(counts.get(code)||0)+1);if(counts.get(code)===1)key(code,true);}
  function release(id){if(!touches.has(id))return;const code=touches.get(id);touches.delete(id);const n=(counts.get(code)||1)-1;if(n)counts.set(code,n);else{counts.delete(code);key(code,false);}}
  function hit(t){const x=t.clientX??t.x,y=t.clientY??t.y;return controls.find(c=>x>=c.x&&x<=c.x+c.width&&y>=c.y&&y<=c.y+c.height);}
  return {
    update(state){controls=state?.controls||[];if(!controls.length&&touches.size)this.clear();},
    start(event){for(const t of event.changedTouches){const c=hit(t);if(c){captured.add(t.identifier);acquire(t.identifier,c.key);}else fallback('pointerdown',t);}},
    move(event){for(const t of event.changedTouches){if(captured.has(t.identifier)){const old=touches.get(t.identifier),c=hit(t);if(!c||c.key!==old){release(t.identifier);if(c)acquire(t.identifier,c.key);}}else fallback('pointermove',t);}},
    end(event){for(const t of event.changedTouches){if(captured.has(t.identifier)){const exit=touches.get(t.identifier)===-2&&hit(t)?.key===-2;release(t.identifier);captured.delete(t.identifier);if(exit)call('armorMobileInput',-2,true);}else fallback('pointerup',t);}},
    cancel(event){for(const t of event.changedTouches){release(t.identifier);captured.delete(t.identifier);fallback('pointercancel',t);}},
    clear(){for(const id of [...touches.keys()])release(id);captured.clear();call('armorMobileRelease');},
    snapshot(){return {touches:[...touches],keys:[...counts.keys()]};}
  };
}
module.exports={createTouch};
