module.exports=function(env){
const {performance,window,self,globalThis,global,document,navigator,location,localStorage,AudioContext,webkitAudioContext,fetch,Response,Request,URL,WebAssembly,ResizeObserver,OffscreenCanvas,TextEncoder,TextDecoder,Window,HTMLDocument,HTMLElement,HTMLCanvasElement,CanvasRenderingContext2D,OffscreenCanvasRenderingContext2D,WebGLRenderingContext,WebGL2RenderingContext,Node,HTMLInputElement,HTMLTextAreaElement,HTMLButtonElement,HTMLAnchorElement,HTMLFormElement,ShadowRoot,Gamepad,GamepadButton}=env;
function copyToAudioBufferInterleaved(audioBuffer, interleavedData) {
    const numSamples = audioBuffer.length;
    const leftBuffer = audioBuffer.getChannelData(0);
    const rightBuffer = audioBuffer.getChannelData(1);
    let i = 0;
    let sample = 0;
    while (sample < numSamples) {
        leftBuffer[sample] = interleavedData[i];
        rightBuffer[sample] = interleavedData[i + 1];
        sample++;
        i += 2;
    }
}

const callExternalInterface=env.callExternalInterface;
