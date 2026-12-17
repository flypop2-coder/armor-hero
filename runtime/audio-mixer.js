/* Final peak control also covers sounds embedded in original Flash timelines. */
(() => {
  if (typeof AudioNode === 'undefined' || typeof AudioDestinationNode === 'undefined') return;
  const connect = AudioNode.prototype.connect, disconnect = AudioNode.prototype.disconnect;
  const buses = new WeakMap();
  function inputFor(context) {
    let input = buses.get(context);
    if (input) return input;
    input = context.createGain(); input.gain.value = .5;
    const limiter = context.createWaveShaper(), curve = new Float32Array(16385);
    for (let i = 0; i < curve.length; i++) {
      const x = (i / (curve.length - 1) * 2 - 1) * 2, a = Math.abs(x);
      curve[i] = Math.sign(x) * (a <= .7 ? a : .7 + .22 * Math.tanh((a - .7) / .22));
    }
    limiter.curve = curve; limiter.oversample = '2x';
    buses.set(context, input);
    connect.call(input, limiter); connect.call(limiter, context.destination);
    return input;
  }
  AudioNode.prototype.connect = function(destination, ...args) {
    if (destination instanceof AudioDestinationNode) {
      connect.call(this, inputFor(this.context), ...args);
      return destination;
    }
    return connect.call(this, destination, ...args);
  };
  AudioNode.prototype.disconnect = function(destination, ...args) {
    if (destination instanceof AudioDestinationNode && buses.has(this.context))
      return disconnect.call(this, buses.get(this.context), ...args);
    return disconnect.apply(this, arguments);
  };
})();
