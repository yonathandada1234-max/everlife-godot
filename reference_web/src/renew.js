// ---- Stones in Frostmore & Reaper's Gate, and half-day renewal of the world
var RNW={p:null,pend:false,tk:0};
function rnStone(x,y,m){return{x,y,big:false,r:17,req:2,t:1,fx:x,fy:y,tx:x,ty:y,ang:x*.7,a0:0,da:0,shake:0,m}}
function rnFrostOK(x,y,L){if(x<FX0+120||x>fmx(y)-120||y<110||y>FH-90)return false;
 for(const[px,py,r]of[[TRB.x,TRB.y,260],[GIX,GIY,330],[HFX,HFY,240],[GRX,GRY,230],[CTX,CTY,230]])if(Math.hypot(x-px,(y-py)/TILT)<r)return false;
 for(const o of FT)if(Math.hypot(x-o.x,(y-o.y)/TILT)<o.cr+46)return false;
 return !L.some(q=>Math.hypot(q.x-x,(q.y-y)/TILT)<150)}
function rnReapOK(x,y,L){if(x<RX0+160||x>RX0+RW-160||y<120||y>RH-90)return false;
 if(Math.abs(y-pathR(x))<120)return false;
 for(const[px,py,r]of[[RSP.x,RSP.y,300],[RGX,RGY,300],[RKB.x,RKB.y-60,420]])if(Math.hypot(x-px,(y-py)/TILT)<r)return false;
 try{if(!rWalk(x,y)||!rWalk(x+30,y)||!rWalk(x-30,y)||!rWalk(x,y+20)||!rWalk(x,y-20))return false}catch(e){return false}
 return !L.some(q=>Math.hypot(q.x-x,(q.y-y)/TILT)<160)}
function rnDefs(){const out=[];let s=9137;const q=()=>(s=(s*16807)%2147483647)/2147483647;
 const fr=[];for(let k=0;k<4000&&fr.length<16;k++){const x=FX0+q()*FW,y=q()*FH;if(rnFrostOK(x,y,fr))fr.push({x,y})}
 const rp=[];for(let k=0;k<4000&&rp.length<12;k++){const x=RX0+q()*RW,y=q()*RH;if(rnReapOK(x,y,rp))rp.push({x,y})}
 for(const a of fr)out.push(rnStone(Math.round(a.x),Math.round(a.y),'frost'));
 for(const a of rp)out.push(rnStone(Math.round(a.x),Math.round(a.y),'reaper'));return out}
var RNDEF=null;
function rnAdd(){if(!RNDEF)RNDEF=rnDefs();for(const q of PUSH){q.hx=q.x;q.hy=q.y;q.hm=q.m||'forest'}
 for(const d of RNDEF){const q={...d};q.hx=q.x;q.hy=q.y;q.hm=q.m;PUSH.push(q)}}
resetPush=(f=>function(){f();rnAdd()})(resetPush);
try{if(!PUSH.some(q=>q.hm))rnAdd()}catch(e){}
// stones that sit in Frostmore / Reaper's Gate block walking there
function hitPushM(x,y,ex){for(const q of PUSH)if(q!==ex&&q.m===MAP&&!q._tk&&!q.big&&Math.abs(x-q.x)<q.r&&Math.abs(y-q.y)<q.r&&Math.hypot(x-q.x,(y-q.y)/TILT)<q.r)return true;return false}
function rnSnow(q){g.rotate(-(q.ang||0));if(q.m==='frost'){g.fillStyle='#f3f7fb';g.beginPath();g.ellipse(-6,-24,27,12,-.15,0,7);g.fill();g.fillStyle='#dfe8f1';g.beginPath();g.ellipse(4,-20,16,6,-.1,0,7);g.fill()}
 else if(q.m==='reaper'){g.fillStyle='rgba(32,18,44,.42)';g.beginPath();g.ellipse(0,0,40,36,0,0,7);g.fill()}}
// ---- half-day renewal (only what is missing)
function rnPer(){return Math.floor(WT/720)}
function rnNeed(m){let base=0,cur=0;for(const q of PUSH){if(q.big)continue;if(q.hm===m)base++;const qm=q._tk?MAP:(q.m||'forest');if(qm===m)cur++}return base-cur}
function rnFree(m,x,y){return !PUSH.some(q=>(q._tk?MAP:(q.m||'forest'))===m&&Math.hypot(q.x-x,(q.y-y)/TILT)<40)&&!(MAP===m&&Math.hypot(P.x-x,(P.y-y)/TILT)<60)}
function rnTry(){let left=false;
 for(const m of['forest','frost','reaper']){let n=rnNeed(m);if(n<=0)continue;
  for(const b of PUSH){if(n<=0)break;if(b.big||b.hm!==m)continue;if(!rnFree(m,b.hx,b.hy))continue;
   if(MAP===m&&vis(b.hx,b.hy))continue;const q=rnStone(b.hx,b.hy,m==='forest'?undefined:m);PUSH.push(q);n--}
  if(n>0)left=true}
 for(const o of[...objs,...FT])if(o.k0&&o.k==='char'){if(vis(o.x,o.y)&&(MAP==='forest'?o.x<FX0:MAP==='frost'&&o.x>=FX0)){left=true;continue}o.k=o.k0;o.cr=o.cr0;delete o.k0;delete o.burnAt;delete o.FL}
 return left}
function rnUpd(dt){if(MAP==='reaper'&&RNW.p!==null&&!RNW.pend)return;const p=rnPer();if(RNW.p===null){RNW.p=p;return}
 if(p>RNW.p){RNW.p=p;RNW.pend=true;RNW.tk=0}
 if(RNW.pend){RNW.tk-=dt;if(RNW.tk<=0){RNW.tk=.5;RNW.pend=rnTry()}}}
function rnSave(){return RNW.p}
function rnLoad(v){RNW.p=isFinite(v)&&v!==null?+v:null;RNW.pend=false}
function rnReset(){RNW.p=null;RNW.pend=false}
// ---- safety: a glitch in one of the new systems must never freeze the game
var SAFEW=0;function safeWarn(e){if(SAFEW++<20)try{console.warn('[Everlife]',e)}catch(_){}}
function safeList(all,n0){for(let i=n0;i<all.length;i++){const it=all[i],f0=it.f;if(typeof f0!=='function')continue;all[i]=Object.assign({},it,{f:function(){g.save();try{f0.apply(this,arguments)}catch(e){safeWarn(e)}g.restore()}})}}
function safeUpd(dt){if(P.flash>0&&P._fl===P.flash)P.flash=Math.max(0,P.flash-dt);P._fl=P.flash;for(const f of[clsUpd,pUnstick,pudUpd,fsUpd,rnUpd,invOutfit,bossRevUpd,feUpd])try{f(dt)}catch(e){safeWarn(e)}}
