// ---- Lock on: a small toggle by the attack button; a plain tap attack turns to the nearest enemy in reach (aimed attacks stay manual)
var LOCK={on:false};try{LOCK.on=localStorage.getItem('ev_lock')==='1'}catch(e){}
function bLk(){return lp('lock',{x:W-50,y:H-140,r:19})}
function lockFoes(){let L=[];try{L=allyFoes()}catch(e){}
 if(MAP==='reaper'&&RK.on&&RK.hp>0&&RK.st!=='gone')L.push(RK);
 if(MAP==='cave'&&typeof WZ!=='undefined'&&WZ.hp>0&&!L.includes(WZ))L.push(WZ);return L}
function lockTgt(){const R=GEAR.weapon==='twand'?400:RNGW()?430:175;let best=null,bd=R;
 for(const o of lockFoes()){const d=Math.hypot(o.x-P.x,(o.y-P.y)/TILT);if(d<bd){bd=d;best=o}}return best}
function lockFace(){if(!LOCK.on||P.hp<=0)return;const T=lockTgt();if(!T)return;const dx=T.x-P.x,dy=(T.y-P.y)/TILT,l=Math.hypot(dx,dy)||1;P.fx=dx/l;P.fy=dy/l;if(Math.abs(P.fx)>.2)P.fs=P.fx>0?1:-1}
function lockDown(x,y){if(LED.on)return false;const b=bLk();if(Math.hypot(x-b.x,y-b.y)>b.r*b.k+6)return false;LOCK.on=!LOCK.on;try{localStorage.setItem('ev_lock',LOCK.on?'1':'0')}catch(e){}SND.play('click');return true}
function drawLockBtn(){if(SCR!=='play')return;const b=bLk(),r=b.r*b.k,on=LOCK.on;g.save();g.translate(b.x,b.y);
 g.fillStyle=INK;g.beginPath();g.arc(0,0,r+3,0,7);g.fill();g.fillStyle=on?'#e8b23a':'rgba(243,232,198,.9)';g.beginPath();g.arc(0,0,r,0,7);g.fill();
 g.strokeStyle=INK;g.lineWidth=2.4;g.beginPath();g.arc(0,0,r*.5,0,7);g.stroke();
 for(let k=0;k<4;k++){const a=k*Math.PI/2;g.beginPath();g.moveTo(Math.cos(a)*r*.28,Math.sin(a)*r*.28);g.lineTo(Math.cos(a)*r*.78,Math.sin(a)*r*.78);g.stroke()}
 g.fillStyle=INK;g.beginPath();g.arc(0,0,2.2,0,7);g.fill();g.restore()}
// marker on the enemy that a tap would hit
function lockList(all){if(!LOCK.on||P.hp<=0)return;const T=lockTgt();if(!T)return;all.push({y:T.y-.5,f:()=>{const t=performance.now()/1000,rr=(T.boss||T===RK||T===B?44:26)*(1+.06*Math.sin(t*6));g.save();g.translate(T.x,T.y);g.scale(1,TILT*.62);g.strokeStyle='rgba(232,178,58,.95)';g.lineWidth=3;g.setLineDash([8,6]);g.lineDashOffset=-t*30;g.beginPath();g.arc(0,0,rr,0,7);g.stroke();g.setLineDash([]);g.restore()}})}
// the talk / sleep / use button sits right above whatever it talks to (NPC, campfire, bed, chest, rock...) instead of on the button column
function talkBtnPos(){try{if(P.hp<=0)return null;let o=null,h=80;
 if(nearGate()){o=GATE;h=70}
 else if(MAP==='home'&&nearCR()){o=TB;h=95}else if(MAP==='home'&&typeof nearET==='function'&&nearET()){o=ET;h=88}else if(MAP==='home'&&nearCH()){o=CH;h=70}else if(MAP==='home'&&nearBed()){o=HOMEF.bed;h=60}
 else if(nearR()){o=nearPush();h=20+o.r*1.6}else if(nearGR()){o=GR;h=95}
 else{const f=nearFire();if(f&&!nearX()&&!nearD()&&!nearB()){o=f;h=78}
  else if(nearX()){o=BN;h=105}
  else if(nearD()||nearB()){const db=Math.hypot(P.x-NPC.x,(P.y-NPC.y)/TILT),dd=Math.hypot(P.x-DR.x,(P.y-DR.y)/TILT);if(nearD()&&(!nearB()||dd<db)){o=DR;h=110}else{o=NPC;h=150}}}
 if(!o)return null;return{x:Math.max(40,Math.min(W-40,(o.x-cam.x)*S)),y:Math.max(40,Math.min(H-40,(o.y-cam.y-h)*S)),r:26}}catch(e){return null}}
