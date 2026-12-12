// ---- Athronos round 2: after the player killed him, escaped back to life and died again
var RK2=false;
function rk2Move(o,d,dx,dy,dt){o.ncd=(o.ncd??2.5)-dt;if(o.cd>0||o.ncd>0||Math.random()<.45)return false;
 let a;if(d<210)a=Math.random()<.6?'spw':'tpo';else if(d<620)a=Math.random()<.55?'rn':'tpo';else return false;
 o.ncd=3.5+Math.random()*2;o.st=a;o.fs=dx>0?1:-1;
 if(a==='spw'){o.t=.55;SND.play('ward',o.x,o.y)}else if(a==='tpo'){o.t=.38;SND.play('shade',o.x,o.y,true);purple(o.x,o.y,20,40)}else{o.t=.6;o.n=0;SND.play('ward',o.x,o.y)}return true}
function rk2St(o,S0,dt,dx,dy,d,sp){
 // spin: charge, then a full circle sweep of the trident that rings him with fire
 if(S0==='spw'){o.t-=dt;o.fs=Math.sin(o.t*30)>0?1:-1;if(Math.random()<dt*50)purple(o.x+(Math.random()-.5)*150,o.y+(Math.random()-.5)*60,1,20);
  if(o.t<=0){o.st='spn';o.t=.3;SND.play('ysw',o.x,o.y);SND.play('fire',o.x,o.y);SHK=Math.max(SHK,9);RKEX.push({x:o.x,y:o.y,R:175,life:.5});
   allT(()=>{const ex=P.x-o.x,ey=(P.y-o.y)/TILT,dd=Math.hypot(ex,ey);if(dd<175&&P.hp>0){const h0=P.hp;hurt(ex/(dd||1),ey/(dd||1),75,3.2);if(P.hp<h0)rkBurnP(3)}})
   for(let k=0;k<10;k++){const a=k/10*6.283,r=125+(k%2)*35;rkFire(o.x+Math.cos(a)*r,o.y+Math.sin(a)*r*TILT,26,3.8,true)}}return true}
 if(S0==='spn'){o.t-=dt;o.fs=Math.sin(o.t*40)>0?1:-1;if(o.t<=0){o.st='rec';o.t=.5*sp}return true}
 // shadow step: vanish in smoke and reappear behind the player, straight into a slash
 if(S0==='tpo'){o.t-=dt;if(Math.random()<dt*40)purple(o.x+(Math.random()-.5)*50,o.y,1,20+Math.random()*120);
  if(o.t<=0){const fl=Math.hypot(P.fx,P.fy)||1;let nx=P.x-P.fx/fl*120,ny=P.y-P.fy/fl*120*TILT;if(!rWalk(nx,ny,true)){nx=P.x+(o.x-P.x)/(d||1)*120;ny=P.y+(o.y-P.y)/(d||1)*120}
   if(rWalk(nx,ny,true)){purple(o.x,o.y,26,30);o.x=nx;o.y=ny;purple(o.x,o.y,26,30);SND.play('shade',o.x,o.y,true)}
   const ex=P.x-o.x,ey=(P.y-o.y)/TILT,el=Math.hypot(ex,ey)||1;o.ax=ex/el;o.ay=ey/el;o.fs=o.ax>0?1:-1;o.st='sw';o.t=.32}return true}
 // soul rain: raise the trident and hurl a quick volley of fire bombs at and around the player
 if(S0==='rn'){o.t-=dt;o.fs=dx>0?1:-1;if(Math.random()<dt*30)purple(o.x+(Math.random()-.5)*40,o.y,1,150+Math.random()*60);
  if(o.t<=0){const tp=o.tip||{x:o.x,y:o.y-180},j=o.n?60:0;RKBM.push({x0:tp.x,y0:tp.y,x1:P.x+(Math.random()-.5)*2*j,y1:P.y+(Math.random()-.5)*j,t:0,dur:.7,R:70});SND.play('hthrow',o.x,o.y);SND.play('fire',o.x,o.y);
   o.n++;if(o.n>=4){o.st='rec';o.t=.6*sp}else o.t=.18}return true}
 return false}
// ---- big bosses notice druid summons: during a boss tick the target may be swapped to a nearby ally
var BSW=null;
function allyHere(){return DA.concat(PLN.filter(a=>a.m===MAP),FWC.filter(a=>a.m===MAP&&a.hp>0))}
function bossPick(o,dt){const ok=t=>t===P?P.hp>0:(t&&t.hp>0&&t.m===MAP);if(o._tgT>0&&ok(o._tg)){o._tgT-=dt;return o._tg}const t=bossTarget(o);o._tg=t;o._tgT=2.5;return t}
function bossSwap(o,fn,dt){const T=o.on&&P.hp>0?bossPick(o,dt):P;if(T===P){fn(dt);return}
 const fx=P.fx,fy=P.fy;BSP.x=P.x;BSP.y=P.y;P.x=T.x;P.y=T.y;BSW=T;BSWO=o;BSWH=false;
 try{fn(dt)}finally{BSW=null;BSWO=null;P.x=BSP.x;P.y=BSP.y;P.fx=fx;P.fy=fy}}
// is the real player also inside the blow that just hit the ally? (next to the ally, or in the same line from the boss)
var BSP={x:0,y:0},BSWO=null,BSWH=false;
function bswP(){const o=BSWO,T=BSW;if(!o||!T||P.hp<=0)return false;const px=BSP.x,py=BSP.y;
 if(Math.hypot(px-T.x,(py-T.y)/TILT)<95)return true;
 const ax=T.x-o.x,ay=(T.y-o.y)/TILT,ad=Math.hypot(ax,ay)||1,bx=px-o.x,by=(py-o.y)/TILT,bd=Math.hypot(bx,by)||1;
 if(bd>ad+70)return false;let a=Math.abs(Math.atan2(by,bx)-Math.atan2(ay,ax));a=Math.min(a,6.283-a);return a<.6||bd<80}
function bswHurt(k,n){const T=BSW,tx=P.x,ty=P.y;P.x=BSP.x;P.y=BSP.y;BSW=null;const o=BSWO,ux=P.x-o.x,uy=(P.y-o.y)/TILT,ul=Math.hypot(ux,uy)||1;try{hurt(ux/ul,uy/ul,k,n/RKM);BSWH=true}finally{BSW=T;P.x=tx;P.y=ty}}
// bandit vs summons: summons are always fair game for him; if he is hostile, his slash also catches the player standing in it
function isAlly(T){return T!==P&&(PLN.includes(T)||DA.includes(T))}
function bnHitAlly(T,ux,uy,m,cone){hitAlly(T,ux,uy,m);if(!BN.hostile||P.hp<=0)return;const px=P.x-BN.x,py=(P.y-BN.y)/TILT,pd=Math.hypot(px,py)||1;
 if(cone){if(pd<108){let a=Math.abs(Math.atan2(py,px)-Math.atan2(BN.ay,BN.ax));a=Math.min(a,6.283-a);if(a<.95)hurt(px/pd,py/pd,32,1.4)}}else if(pd<40)hurt(BN.ax,BN.ay,24,1.3)}
var RKM=1;
// ---- telegraphed blows hit exactly who stands inside the marked area: the player and every summon, whoever the attack was aimed at
function hitSetT(){const L=allyHere().filter(a=>a.hp>0);return P.hp>0?[P,...L]:L}
function allT(fn){const T0=BSW,sx=P.x,sy=P.y,rx=T0?BSP.x:P.x,ry=T0?BSP.y:P.y;
 try{BSW=null;P.x=rx;P.y=ry;fn('P');for(const a of allyHere()){if(a.hp<=0)continue;BSW=a;P.x=a.x;P.y=a.y;fn('A')}}
 finally{BSW=T0;P.x=sx;P.y=sy}}
