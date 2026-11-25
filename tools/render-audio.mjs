import {writeFileSync} from 'node:fs';
const rate=22050, tau=Math.PI*2;
function track(seconds){return new Float32Array(Math.ceil(seconds*rate));}
function pluck(buffer,beat,midi,length,gain,soft=false){
  const hz=440*2**((midi-69)/12),offset=Math.round(beat*rate);
  for(let n=0;n<length*rate && n+offset<buffer.length;n++){
    const t=n/rate, phase=tau*hz*t;
    const attack=1-Math.exp(-t/(soft?.09:.012));
    const envelope=attack*Math.exp(-t/(length*.21))*Math.min(1,(length-t)*20);
    buffer[offset+n]+=gain*envelope*(Math.sin(phase)+.2*Math.sin(2*phase)*Math.exp(-t*4)+.10*Math.sin(3*phase+.07)*Math.exp(-t*7));
  }
}
function wav(name,samples){
  const data=Buffer.alloc(44+samples.length*2);
  data.write('RIFF');data.writeUInt32LE(data.length-8,4);data.write('WAVEfmt ',8);
  data.writeUInt32LE(16,16);data.writeUInt16LE(1,20);data.writeUInt16LE(1,22);
  data.writeUInt32LE(rate,24);data.writeUInt32LE(rate*2,28);data.writeUInt16LE(2,32);
  data.writeUInt16LE(16,34);data.write('data',36);data.writeUInt32LE(samples.length*2,40);
  for(let i=0;i<samples.length;i++)data.writeInt16LE(Math.round(Math.tanh(samples[i])*32767),44+i*2);
  writeFileSync(new URL('../assets/audio/'+name+'.wav',import.meta.url),data);
}
const music=track(38.4);
const chords=[[50,57,62,66],[47,54,59,62],[43,50,59,62],[45,52,61,64],[50,57,62,69],[47,54,62,66],[43,55,59,62],[45,52,57,64]];
chords.forEach((chord,bar)=>{
  [0,2,1,3,2].forEach((degree,i)=>pluck(music,bar*4.8+i*.8,chord[degree],1.5,.25));
  pluck(music,bar*4.8,chord[0]-12,3.6,.15,true);
});
wav('music',music);
for(const [name,notes] of Object.entries({pick:[67,74],match:[74,78,81],tap:[62],win:[62,66,69,74,78],reward:[69,76,81],lose:[62,57]})){
  const buf=track(notes.length*.1+.8);notes.forEach((note,i)=>pluck(buf,i*.10,note,name==='tap'?.19:.77,.46));wav(name,buf);
}
