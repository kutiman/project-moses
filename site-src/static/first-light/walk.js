import {createWorld} from './world.js';
const $=s=>document.getElementById(s);
const canvas=$('world'),dialog=document.querySelector('dialog'),keys=new Set();
const clamp=(v,a,b)=>Math.min(b,Math.max(a,v)),damp=(v,w,n)=>v+(w-v)*n;
const coarse=matchMedia('(pointer:coarse)').matches;
const host = new URLSearchParams(location.search).has('walk') && window.frameElement?.closest('#giza');
if(host)document.body.classList.add('embedded');
let world,active=false,portrait=false,hasPlayed=false,time=0,last=0,notice,hide,drag,audio;
let azimuth,elevation,range,stick=[0,0],player={};
const err=e=>{
  const box=$('error');
  box.hidden=false;
  const fallback=document.createElement('a');
  fallback.href='assets/market.jpg';fallback.textContent='View the game still';
  fallback.target='_blank';fallback.rel='noopener';
  box.replaceChildren('The 3D walk could not start. Try a browser with WebGL 2 enabled. ',fallback);
  console.error(e);
};
window.addEventListener('error',e=>err(e.error||e.message));
window.addEventListener('unhandledrejection',e=>err(e.reason));
function reset(){
  Object.assign(player,{x:0,y:.27,heading:0,stride:0,pace:0,sprint:0});
  azimuth=0;elevation=.015;range=4.42;portrait=false;keys.clear();
}
reset();
function tip(message){
  clearTimeout(notice);$('tip').textContent=message;$('tip').style.opacity=1;
  notice=setTimeout(()=>$('tip').style.opacity=0,3200);
}
function show(){
  document.body.classList.remove('quiet');clearTimeout(hide);
  if(active)hide=setTimeout(()=>document.body.classList.add('quiet'),3300);
}
function play(v){
  active=v;keys.clear();stick=[0,0];show();
  document.body.classList.toggle('play',v);
  document.querySelector('main').inert=v;
  document.querySelector('.more').inert=v;
  document.querySelector('.logo').inert=v;
  if(v&&!hasPlayed)tip(coarse?'Drag to look around · Use the circle to walk':'W A S D  to walk   ·   Drag to look   ·   Shift to run   ·   Esc to '+(host?'return':'pause'));
  if(v)hasPlayed=true;
  $('caption').textContent=hasPlayed?'Resume':'Enter Giza';
  if(!v)$('tip').style.opacity=0;
}
function closeUp(){
  portrait=!portrait;if(!active)play(true);
  tip(portrait?(coarse?'Walk to return':'Press F or walk to return'):'Walking view');
}
function toggle(id,value){
  $(id).checked=value;
  world.common[({water:'mirrors',gi:'bounce',fog:'volume'})[id]].value=+value;
}
function lighting(){
  toggle('gi',!$('gi').checked);tip('Reflected light '+($('gi').checked?'on':'off'));
}
const moveKeys=['KeyW','KeyS','KeyA','KeyD','ArrowUp','ArrowDown','ArrowLeft','ArrowRight'];
function wire(){
  $('enter').disabled=false;$('caption').textContent='Enter Giza';
  $('enter').onclick=()=>play(true);$('back').onclick=()=>play(false);
  $('settings').onclick=()=>{keys.clear();dialog.showModal()};
  $('close').onclick=()=>dialog.close();
  $('portrait').onclick=()=>{dialog.close();closeUp()};
  $('reset').onclick=()=>{dialog.close();reset();play(true)};
  $('full').onclick=()=>document.fullscreenElement?document.exitFullscreen():document.documentElement.requestFullscreen();
  if(!document.fullscreenEnabled)$('full').hidden=true;
  for(const id of ['gi','fog','water'])$(id).onchange=()=>toggle(id,$(id).checked);
  $('water').checked=!!world.common.mirrors.value;
  $('ev').oninput=()=>world.common.exposure.value= .845*2**+$('ev').value;
  if(coarse)$('quality').selectedIndex=0;
  $('quality').onchange=()=>world.resize(+$('quality').value);
  window.onresize=$('quality').onchange;
  $('stats').onchange=()=>$('fps').hidden=!$('stats').checked;
  window.onblur=()=>{keys.clear();drag=null;stick=[0,0]};
  window.onkeydown=e=>{
    if(dialog.open||e.metaKey||e.ctrlKey||e.altKey)return;
    const k=e.code;
    if(moveKeys.includes(k)){
      e.preventDefault();if(!active)play(true);
      portrait=false;
    }
    keys.add(k);
    if(e.repeat)return;
    if(k==='Escape'){if(host)host.close();else play(!active)}
    if(k==='KeyR'){reset();play(true);tip('At the market')}
    if(k==='KeyF')closeUp();
    if(k==='KeyG')lighting();
    if(k==='Enter'&&!active&&document.activeElement.tagName!=='BUTTON')play(true);
  };
  window.onkeyup=e=>keys.delete(e.code);
  canvas.onpointerdown=e=>{
    if(!active)return;
    drag=[e.clientX,e.clientY];canvas.setPointerCapture(e.pointerId);
  };
  window.onpointermove=show;window.onfocusin=show;
  canvas.onpointermove=e=>{
    if(!drag)return;
    if(portrait)portrait=false;
    azimuth-=(e.clientX-drag[0])*.005;elevation=clamp(elevation-(e.clientY-drag[1])*.003,-.39,.36);
    drag=[e.clientX,e.clientY];
  };
  canvas.onlostpointercapture=()=>drag=null;
  canvas.onwheel=e=>{if(active)range=clamp(range+e.deltaY*.003,1.45,4.7)};
  const pad=$('pad');
  function joystick(e){
    const rect=pad.getBoundingClientRect();
    let x=e.clientX-rect.left-rect.width/2,y=e.clientY-rect.top-rect.height/2;
    let d=Math.max(36,Math.hypot(x,y));stick=[x/d,-y/d];
    pad.firstChild.style.transform='translate('+36*stick[0]+'px,'+-36*stick[1]+'px)';
    portrait=false;
  }
  pad.onpointerdown=e=>{pad.setPointerCapture(e.pointerId);joystick(e)};
  pad.onpointermove=e=>{if(pad.hasPointerCapture(e.pointerId))joystick(e)};
  pad.onlostpointercapture=()=>{stick=[0,0];pad.firstChild.style.transform=''};
  $('audio').onclick=async()=>{
    if(!audio)audio=soundscape();
    if($('audio').ariaPressed==='true'){await audio.context.suspend();$('audio').ariaPressed='false'}
    else{await audio.context.resume();$('audio').ariaPressed='true'}
  };
}
function soundscape(){
  const context=new AudioContext();
  const buffer=context.createBuffer(1,context.sampleRate*6,context.sampleRate);
  const data=buffer.getChannelData(0);
  for(let i=0;i<data.length;i++)data[i]=Math.random()*2-1;
  function layer(freq,level,decay=0){
    const src=context.createBufferSource(),filter=context.createBiquadFilter(),gain=context.createGain();
    src.buffer=buffer;filter.type='lowpass';filter.frequency.value=freq;
    src.connect(filter).connect(gain).connect(context.destination);gain.gain.value=level;
    src.loop=!decay;
    const t=context.currentTime;
    src.start(t,Math.random()*4);
    if(decay){gain.gain.exponentialRampToValueAtTime(.0001,t+decay);src.stop(t+decay)}
    else{
      const osc=context.createOscillator(),mod=context.createGain();
      osc.frequency.value=.14;mod.gain.value=freq*.49;osc.connect(mod).connect(filter.frequency);osc.start();
    }
  }
  layer(274,.103);layer(1380,.012);
  return {context,step(staff){
    if(context.state!=='running')return;
    layer(175,.46,.27);layer(2250,.084,.29);
    if(staff){layer(715,.31,.074);layer(300,.45,.12)}
  }};
}
function step(dt){
  const p=player;
  const key=(a,b)=>+(keys.has(a)||keys.has(b));
  let forward=key('KeyW','ArrowUp')-key('KeyS','ArrowDown')+stick[1];
  let side=key('KeyD','ArrowRight')-key('KeyA','ArrowLeft')+stick[0];
  if(!active||dialog.open||portrait){side=forward=0}
  const len=Math.hypot(side,forward),mag=Math.min(1,len),run=keys.has('ShiftLeft')||keys.has('ShiftRight');
  p.sprint=damp(p.sprint,run?1:0,1-Math.exp(-7*dt));
  const stride=1.3+1.18*p.sprint,speed=(1.3+p.sprint*2.7)*mag;
  const x=p.x,y=p.y;
  if(len>.04){
    const theta=azimuth-Math.atan2(side,forward);
    p.heading+=Math.atan2(Math.sin(theta-p.heading),Math.cos(theta-p.heading))*(1-Math.exp(-15*dt));
    p.x=clamp(x+Math.cos(theta)*dt*speed,-2.8,24.5);
    p.y=clamp(y+Math.sin(theta)*dt*speed,-1.46,1.46);
    if(x<24.5&&p.x===24.5)tip(coarse?'End of the walk · Restart in settings':'End of the walk · Press R to return to the market');
    if(x>-2.8&&p.x===-2.8)tip('Market entrance');
  }
  const ds=Math.hypot(x-p.x,y-p.y),cycle=p.stride+ds/stride;
  if(Math.floor(cycle*2)>Math.floor(p.stride*2))audio?.step(cycle>=1);
  p.stride=cycle%1;p.pace=damp(p.pace,ds>.00001?1:0,1-Math.exp(-12*dt));
  const cam=world.camera;
  world.common.portrait.value=+portrait;
  if(portrait){
    const angle=p.heading-.41;
    cam.position.set(p.x+Math.cos(angle)*1.02,p.y+Math.sin(angle)*1.02,1.69);
    cam.lookAt(p.x,p.y,1.575);cam.fov=37;
  }else{
    cam.fov=cam.aspect<.72?63:cam.aspect<1?56:45;
    const shoulder=cam.aspect<1?.27:.69;
    const dx=-Math.cos(azimuth)*range+Math.sin(azimuth)*shoulder;
    const dy=-Math.sin(azimuth)*range-Math.cos(azimuth)*shoulder;
    // Pull in smoothly around the edge of the stalls.
    const reach=Math.min(1,(2.09-Math.sign(dy)*p.y)/Math.max(.01,Math.abs(dy)));
    const pitch=elevation*(.28+.72*reach);
    const z=1.29+.19*(1.-reach)+Math.max(0,-pitch)*range*reach+.014*p.pace*Math.sin(p.stride*4*Math.PI);
    cam.position.set(p.x+dx*reach,p.y+dy*reach,z);
    cam.lookAt(cam.position.x+Math.cos(azimuth),cam.position.y+Math.sin(azimuth),z+pitch);
  }
  cam.updateProjectionMatrix();
}
async function init(){
  world=await createWorld(canvas,x=>$('caption').textContent='Loading '+Math.round(x*100)+'%');
  let t0=0,count=0;
  function tick(now){
    if(!active&&now-last<32){requestAnimationFrame(tick);return}
    const dt=Math.min(.065,(now-last)/1000);last=now;time+=dt;
    step(dt);world.draw(time,player);
    count++;
    if(now-t0>1000){
      $('fps').textContent=Math.round(count*1000/(now-t0))+' fps · '+canvas.width+' × '+canvas.height;
      t0=now;count=0;
    }
    requestAnimationFrame(tick);
  }
  const still=new URLSearchParams(location.search).get('still');
  if(still){
    document.body.classList.add('capture');
    if(still==='portrait')portrait=true;
    else player.x=clamp(Number(still)||0,0,24.5);
    world.resize(4000000);step(0);world.draw(1.32,player);
    return;
  }
  step(0);world.draw(0,player);document.body.classList.add('ready');wire();
  if(host){$('escape-action').textContent='Back to the Hub';play(true)}
  requestAnimationFrame(tick);
}
init().catch(err);
