
// ---- Druid gameplay: creatures, roots, spores, bloom, thorns, poison
const PLN=[],AWK=[],RTS=[],CLOUDS=[],BLOOMS=[],TOXP=[],LINKS=[],RINGS=[];
const dist=(a,b)=>Math.hypot(a.x-b.x,(a.y-b.y)/TILT);
function fxReset(){for(const a of PLN)if(a.src)a.src.awk=false;PLN.length=0;for(const o of AWK)o.awk=false;AWK.length=0;for(const r of RTS)if(r.o&&r.o.ug)ugRestore(r.o,false);RTS.length=0;CLOUDS.length=0;BLOOMS.length=0;TOXP.length=0;LINKS.length=0;RINGS.length=0}
function allyFoes(){const L=MAP==='cave'?caveFoes():MAP==='reaper'?GHL():MAP==='frost'?[...YT,...CATL(),...FAL()]:MAP==='forest'?[...ARS,...SWS,...SHD,B,...(BN.hostile?[BN]:[])]:[];
 return L.filter(o=>o&&o.hp>0&&!(o===B&&!B.on)&&o.on!==false&&!o.ug)}
function pickFoe(R){let best=null,bs=1e9;for(const o of allyFoes()){const dx=o.x-P.x,dy=(o.y-P.y)/TILT,d=Math.hypot(dx,dy);if(d>R)continue;const dot=(dx*P.fx+dy*P.fy)/(d||1),s=d-dot*70;if(s<bs){bs=s;best=o}}return best}
function face(x){if(Math.abs(x-P.x)>4)P.fs=x>P.x?1:-1}
function dirt(x,y,n){for(let i=0;i<n;i++){const an=Math.random()*6.283,sp=40+Math.random()*140;parts.push({x,y,z:4+Math.random()*10,vx:Math.cos(an)*sp,vy:Math.sin(an)*sp,vz:90+Math.random()*170,k:'bone',col:['#6b5238','#8a6a48','#4f3c28'][i%3],sz:2+Math.random()*1.6,life:.9,land:0,rot:Math.random()*6})}}
function cloudFx(x,y,n,c){for(let i=0;i<n/5;i++)PUFF.push({x:x+(Math.random()-.5)*n,y:y+(Math.random()-.5)*n*.6,life:.6,r:9+Math.random()*6})}
function hitFoe(o,n,ux,uy,kb){if(!o||o.hp<=0)return;n=Math.max(1,Math.round(n));if(o===BN){dmgBN(Math.atan2(uy||0,ux||1),kb||200,n);return}hitAny(o,n,ux||0,uy||0,'p');if(kb!==undefined&&o!==B&&o.kx!==undefined&&!isBoss(o)){o.kx=(ux||0)*kb;o.ky=(uy||0)*kb*TILT}}
function heal(n,col){if(P.hp<=0||n<=0)return 0;const h=Math.min(HPMAX()-P.hp,n);if(h<=0)return 0;P.hp+=h;P._ph=P.hp;nums.push({x:P.x+(Math.random()-.5)*10,y:P.y,z:70,t:'+'+Math.round(h),life:1,col:col||'#8fe07a'});return h}
// ---- poison (green damage numbers through the soft-damage path)
function poison(o,dps,dur,rot,sb){if(!o||o.hp<=0||ANIM.includes(o))return false;const fresh=!(o.psn>0);o.psn=Math.max(o.psn||0,dur);o.pdps=fresh?dps:Math.max(o.pdps||0,dps);o.prt=fresh?(rot||0):Math.max(o.prt||0,rot||0);if(sb)o._sb=Math.max(o._sb||0,sb);if(fresh)o.ptk=1;return fresh}
function updPoison(dt){for(const o of burnTargets()){if(!o||!(o.psn>0))continue;if(o.hp<=0||ANIM.includes(o)){o.psn=0;continue}if(o.ug)continue;o.psn-=dt;o.ptk-=dt;if(o.ptk<=0){o.ptk=1;const n=Math.max(1,Math.round(o.pdps+(o.max||o.hp)*(o.prt||0)));o._soft=true;o._pz=true;hitAny(o,n,0,0,'burn');if(o.hp<=0){o._soft=false;o._pz=false}}if(o.psn<=0){o.psn=0;o._sb=0}}}
// ---- creatures
function plLimit(k){const g2=rk('d_wake','grove');return k==='tree'?1+g2:2+g2}
function plBase(k){const kin=rk('d_wake','kin'),hpM=1+.15*rk('d_wake','hp')+(pas('d_liv')?.1*rk('d_liv','tough'):0),atM=(1+.1*rk('d_wake','pow'))*(1+AV('mag')*.008);
 return k==='tree'?{hp:Math.round(100*hpM),atk:10*atM}:{hp:Math.round(40*hpM),atk:10*(1/3+kin/6)*atM}}
function gPer(){return .05+.02*rk('d_anc','per')}
function plRecalc(){for(const a of PLN){const b=plBase(a.k),m=Math.round(b.hp*(1+gPer()*a.stk));const f=a.hp/a.max;a.atk0=b.atk;a.max=m;a.hp=Math.max(1,Math.round(m*f));a.dr=rk('d_wake','elder')?.8:1}}
function plGrow(a,n){const cap=10+3*rk('d_anc','cap');if(a.stk>=cap)return;const s0=a.stk;a.stk=Math.min(cap,a.stk+n);const b=plBase(a.k),m=Math.round(b.hp*(1+gPer()*a.stk));a.hp+=m-a.max;a.max=m;
 nums.push({x:a.x,y:a.y,z:a.k==='tree'?110:50,t:'Growth '+a.stk,life:1.1,col:'#d7f5b0'});leafBurst(a.x,a.y-30,8);if(s0===0)SND.play('rustle',a.x,a.y)}
for(const o of RTR)o.rt=1;
function wakeList(){return MAP==='forest'?objs:MAP==='frost'?FT:MAP==='reaper'?RTR:[]}
function wakeOK(o){if(o.rt)return !o.awk;return !(o.awk||o.k0||(o.k!=='pine'&&o.k!=='round'&&o.k!=='bush')||(MAP==='forest'&&Math.hypot(o.x-NPC.x,o.y-NPC.y)<4)||(typeof BT!=='undefined'&&o===BT))}
function wakeTarget(){const L=wakeList();let best=null,bs=1e9;
 for(const o of L){if(!wakeOK(o))continue;const dx=o.x-P.x,dy=(o.y-P.y)/TILT,d=Math.hypot(dx,dy);if(d>230)continue;const s=d-(dx*P.fx+dy*P.fy)/(d||1)*60;if(s<bs){bs=s;best=o}}return best}
function plDie(a,why){a.hp=0;const i=PLN.indexOf(a);if(i>=0)PLN.splice(i,1);if(a.m===MAP){leafBurst(a.x,a.y-(a.k==='tree'?40:12),a.k==='tree'?26:12);dirt(a.x,a.y,8);SND.play('crk',a.x,a.y)}
 if(a.src){a.src.rgAt=performance.now()+40000;if(!AWK.includes(a.src))AWK.push(a.src)}
 if(a._shT&&performance.now()-a._shT<1200&&pas('d_liv')&&rk('d_liv','gift')&&P.hp>0){heal(25);for(const o of allyFoes())if(dist(o,a)<110)poison(o,4,4,0);cloudFx(a.x,a.y,90);LINKS.push({x0:a.x,y0:a.y,life:.5,heal:1})}}
function castWake(tg){const o=tg||wakeTarget();if(!o)return false;const k=o.k==='bush'?'bush':'tree';
 const same=PLN.filter(a=>a.k===k);while(same.length>=plLimit(k)){const old=same.shift();plDie(old,'replaced')}
 const b=plBase(k);o.awk=true;const a={pl:1,k,src:o,ft:MAP==='frost',rt:!!o.rt,x:o.x,y:o.y+1,hp:b.hp,max:b.hp,atk0:b.atk,stk:0,dr:rk('d_wake','elder')?.8:1,fs:P.x<o.x?-1:1,walk:0,st:'idle',fl:0,cd:.8,m:MAP,age:0,sw:0,wake:1,sd:Math.random()<.5?-1:1,oy:(Math.random()-.5)*40,wb:0,wbT:0,hits:0};PLN.push(a);
 face(o.x);leafBurst(o.x,o.y-(k==='tree'?50:14),k==='tree'?30:14);dirt(o.x,o.y,14);SHK=Math.max(SHK,k==='tree'?6:3);SND.play('rustle',o.x,o.y);SND.play('crk',o.x,o.y);
 LINKS.push({x0:P.x,y0:P.y-30,x1:o.x,y1:o.y-(k==='tree'?50:14),life:.45});abXP(8,P.x,P.y-20);return true}
function plAtk(a){return a.atk0*(1+gPer()*a.stk)*(a.wbT>0?1+.08*a.wb:1)*fwEmpM(a)}
function bondHeal(n,hits){if(!pas('d_bond')||P.hp<=0)return;let p=.06+.02*rk('d_bond','pct');if(rk('d_bond','chorus'))p+=.01*Math.max(0,PLN.filter(a=>a.hp>0&&a.m===MAP).length-1);if(hits>1&&rk('d_bond','sweep'))p*=1.2;if(rk('d_bond','low')&&P.hp<HPMAX()*.35)p*=2;
 P._bond=(P._bond||0)+n*p;if(P._bond>=1){const h=Math.floor(P._bond);P._bond-=h;const got=heal(h,'#b9f08a');if(got>0)LINKS.push({link:1,life:.25})}}
function updPlants(dt){const now=performance.now();
 for(const o of AWK){if(o.awk&&o.rgAt&&now>o.rgAt&&!PLN.some(a=>a.src===o)){const near=Math.hypot(P.x-o.x,(P.y-o.y)/TILT)<40;if(!near){o.awk=false;o.rgAt=0;if(vis(o.x,o.y)&&((o.k==='bush'||o.k==='pine'||o.k==='round')))leafBurst(o.x,o.y-30,10)}}}
 for(let i=AWK.length-1;i>=0;i--)if(!AWK[i].awk)AWK.splice(i,1);
 if(P.hp<=0||dlgOpen)return;const L=allyFoes();
 for(let i=PLN.length-1;i>=0;i--){const a=PLN[i];if(a.m!==MAP)continue;if(a.hp<=0){plDie(a,'killed');continue}
  a.age+=dt;a.cd-=dt;a.fl-=dt;if(a.sw>0)a.sw-=dt;if(a.wake>0)a.wake-=dt*1.6;if(a.wbT>0)a.wbT-=dt;else a.wb=0;
  if(rk('d_wake','elder')&&a.hp<a.max)a.hp=Math.min(a.max,a.hp+a.max*.02*dt);
  if(a.wake>0)continue;
  const vine=rk('d_wake','vine'),reach=(a.k==='tree'?50:40)*(vine?2.1:1);
  if(a.ignT>0)a.ignT-=dt;else a.ign=null;let T=null,bd=9e9;for(const o of L){if(o===a.ign)continue;const dP=Math.hypot(o.x-P.x,(o.y-P.y)/TILT);if(dP>520)continue;const d=dist(o,a);if(d<bd){bd=d;T=o}}
  let tx,ty,sp,stop;const idx=PLN.indexOf(a);if(T){tx=T.x;ty=T.y;sp=a.k==='tree'?150:180;stop=reach-8}else{const an=.7+idx*1.95,rr=a.k==='tree'?80:56;tx=P.x+Math.cos(an)*rr;ty=P.y+Math.sin(an)*rr*.55*TILT+10;sp=a.k==='tree'?140:170;stop=18;if(blocked(tx,ty)){tx=P.x;ty=P.y;stop=64}}
  const dx=tx-a.x,dy=(ty-a.y)/TILT,d=Math.hypot(dx,dy)||1;let mv=false;
  if(d>stop){const k=T?1:Math.min(2.4,1+d/240);mv=plNav(a,tx,ty,sp*k,dt);
   if(a.cx===undefined){a.cx=a.x;a.cy=a.y;a.ck=0}a.ck+=dt;if(a.ck>=(T?1.6:1.2)){const mvd=Math.hypot(a.x-a.cx,(a.y-a.cy)/TILT);a.ck=0;a.cx=a.x;a.cy=a.y;if(mvd<14){if(T){a.ign=T;a.ignT=3}else plWarp(a)}}}else{a.ck=0;a.cx=a.x;a.cy=a.y}
  if(Math.abs(dx)>2)a.fs=dx>0?1:-1;a.st=mv?'run':'idle';if(mv)a.walk+=dt*(a.k==='tree'?8:12);
  if(!T&&Math.hypot(a.x-P.x,(a.y-P.y)/TILT)>650)plWarp(a)
  if(T&&bd<=reach&&a.cd<=0){a.cd=a.k==='tree'?1.15:.8;a.sw=.28;a.hits++;const l=dist(T,a)||1,ux=(T.x-a.x)/l,uy=(T.y-a.y)/TILT/l,n=plAtk(a);let hits=1,dealt=0;
   const one=(o,m,kb)=>{const h0=o.hp;o._lp=a;o._lpt=performance.now();hitFoe(o,n*m,ux,uy,kb);if(vine&&!isBoss(o)&&o.hp>0)o.slowT=Math.max(o.slowT||0,1.2);dealt+=Math.max(0,h0-Math.max(0,o.hp))};
   one(T,1,a.k==='tree'?260:160);
   if(a.k==='tree'&&rk('d_wake','slam')&&a.hits%3===0){for(const o of L)if(o!==T&&o.hp>0&&dist(o,a)<90){one(o,.8,220);hits++}RINGS.push({x:a.x,y:a.y,R:90,life:.45,col:'#c9a46a'});dirt(a.x,a.y,12);SHK=Math.max(SHK,5);SND.play('rock',a.x,a.y,true)}
   sparks.push({x:T.x,y:T.y,z:30,a:Math.atan2(uy,ux),life:.16,big:a.k==='tree'});if(vine)LINKS.push({x0:a.x,y0:a.y-(a.k==='tree'?40:12),x1:T.x,y1:T.y-26,life:.22,vine:1});
   bondHeal(dealt,hits)}}}
// ---- Living Armor, thorns, toxic blood: called from hurt() before damage lands
function clsHurt(dx,dy,k,n){if(CLS.cur!=='druid')return 1;let A=null,ad=150;for(const o of allyFoes()){const d=dist(o,P);if(d<ad){ad=d;A=o}}
 const S=ABX.d_thorn,th=S&&S.t>0&&abLearned('d_thorn');let f=1;
 if(th&&A){const dm=8+3*rk('d_thorn','spike'),l=dist(A,P)||1;hitFoe(A,dm,(A.x-P.x)/l,(A.y-P.y)/TILT/l,180);S.xpc=(S.xpc||0);if(S.xpc<10){S.xpc+=2;abXP(2,P.x,P.y-30)}
  if(Math.random()<.2*rk('d_thorn','venom'))poison(A,4,4,0);if(rk('d_thorn','regrow'))heal(dm*.1);for(let i=0;i<6;i++)parts.push({x:P.x,y:P.y,z:30,vx:(A.x-P.x)/l*160+(Math.random()-.5)*90,vy:(A.y-P.y)/l*160+(Math.random()-.5)*60,vz:80+Math.random()*80,k:'bone',col:['#5f7d36','#8fb35a','#3f5a24'][i%3],sz:2,life:.5,land:0,rot:0})}
 if(th&&rk('d_thorn','bark'))f*=.85;
 if(A&&pas('d_tox')&&Math.random()<.2+.08*rk('d_tox','ch')){const dps=3+2*rk('d_tox','pot'),du=4+2*rk('d_tox','dur');poison(A,dps,du,0);abXP(1);if(rk('d_tox','spread')){let B2=null,bd=120;for(const o of allyFoes())if(o!==A){const d=dist(o,A);if(d<bd){bd=d;B2=o}}if(B2)poison(B2,dps,du,0)}}
 if(pas('d_liv')){const L=PLN.filter(a=>a.hp>0&&a.m===MAP);if(L.length){const dmg=Math.max(1,n*f*20-DEFT())*(1-.08*rk('d_liv','share'));const tg=rk('d_liv','many')?L:[L.reduce((m,a)=>a.hp>m.hp?a:m)];
   for(const a of tg){const s=dmg/tg.length*(a.dr||1);a.hp-=s;a.fl=.15;a._shT=performance.now();nums.push({x:a.x,y:a.y,z:a.k==='tree'?100:44,t:'-'+Math.round(s),life:.8,col:'#e7d28a'});LINKS.push({x0:P.x,y0:P.y-28,x1:a.x,y1:a.y-(a.k==='tree'?50:16),life:.35})}
   P.inv=Math.max(P.inv,.6);P.flash=.12;SND.play('crk',P.x,P.y);leafBurst(P.x,P.y-30,6);return true}}
 return f}
// ---- roots
function ugRestore(o,dead){if(!o.ug)return;const u=o.ug;o.x=u.x;o.y=u.y;o.ug=null;o.rootT=0;o.kx=0;o.ky=0;if(!dead){dirt(o.x,o.y,16);SND.play('rock',o.x,o.y);SHK=Math.max(SHK,3)}}
function castRoot(tg){const T=tg||pickFoe(320);if(!T)return false;face(T.x);const hold=2.5+1.5*rk('d_root','hold');
 const grab=o=>{if(isBig(o)){o.rootT=Math.max(o.rootT||0,hold);RTS.push({o,t:hold,T:hold,big:1,th:rk('d_root','thorn')?1:0})}else{const du=3+rk('d_root','deep');o.rootT=.55;RTS.push({o,t:du+.55,T:du+.55,ph:'grab',x:o.x,y:o.y,dps:35/3*(1+.1*rk('d_root','crush')),old:.02*rk('d_root','old'),tk:.5})}};
 grab(T);if(rk('d_root','web')){let n=0;for(const o of allyFoes()){if(o===T||n>=2)continue;if(dist(o,T)<130){o.rootT=Math.max(o.rootT||0,2.2);RTS.push({o,t:2.2,T:2.2,big:1,web:1});n++}}}
 dirt(T.x,T.y,18);SND.play('rock',T.x,T.y,true);SND.play('crk',T.x,T.y);SHK=Math.max(SHK,4);abXP(6,P.x,P.y-20);return true}
function updRoots(dt){for(let i=RTS.length-1;i>=0;i--){const r=RTS[i],o=r.o;r.t-=dt;
  if(P.hp<=0&&o.ug){ugRestore(o,false);RTS.splice(i,1);continue}
  if(r.big){if(o.hp<=0||r.t<=0){RTS.splice(i,1);continue}if(r.th){r.tk=(r.tk||0)-dt;if(r.tk<=0){r.tk=.5;o._soft=true;o._pz=true;hitAny(o,Math.round(5+(o.max||200)*.012),0,0,'burn');if(o.hp<=0){o._soft=false;o._pz=false}}}continue}
  if(r.ph==='grab'){if(o.hp<=0){RTS.splice(i,1);continue}if(r.t<=r.T-.55){r.ph='under';r.x=o.x;r.y=o.y;o.burn=0;o.psn=0;o.ug={x:o.x,y:o.y};o.x+=600000;o.rootT=99;dirt(r.x,r.y,14);SND.play('crk',r.x,r.y)}continue}
  if(r.ph==='under'){if(!o.ug){RTS.splice(i,1);continue}o.rootT=99;r.tk-=dt;if(r.tk<=0){r.tk=.5;const n=Math.max(1,Math.round(r.dps*.5+(o.max||50)*r.old*.5));nums.push({x:r.x+(Math.random()-.5)*12,y:r.y,z:20,t:'-'+n,life:.7,col:'#c9a46a'});
    if(o.hp-n<=0){ugRestore(o,true);o._ugk=1;hitAny(o,n,0,0,'burn');dirt(o.x,o.y,20);SND.play('rock',o.x,o.y,true);RTS.splice(i,1);continue}o._soft=true;hitAny(o,n,0,0,'burn')}
   if(r.t<=0){ugRestore(o,false);o.slowT=Math.max(o.slowT||0,.8);RTS.splice(i,1)}}}}
// ---- spores
function castSpore(pt){const T=pt?null:pickFoe(330);let x,y;if(pt){x=pt.x;y=pt.y;face(x)}else if(T){x=T.x;y=T.y;face(T.x)}else{x=P.x+P.fx*110;y=P.y+P.fy*110*TILT}
 const R=80*(1+.15*rk('d_spore','wide')),du=6+2*rk('d_spore','lin');while(CLOUDS.length>=2)CLOUDS.shift();CLOUDS.push({x,y,R,t:du,T:du,m:MAP,dps:3+rk('d_spore','vir'),rot:.004*rk('d_spore','rot'),choke:rk('d_spore','choke'),burst:rk('d_spore','burst'),drift:rk('d_spore','drift'),xp:0,ph:Math.random()*6,seen:new Set()});
 LINKS.push({x0:P.x,y0:P.y-30,x1:x,y1:y-10,life:.3,pod:1});cloudFx(x,y,R);SND.play('splash',x,y);SND.play('rustle',x,y);return true}
function updClouds(dt){for(let i=CLOUDS.length-1;i>=0;i--){const c=CLOUDS[i];c.t-=dt;if(c.t<=0){CLOUDS.splice(i,1);continue}if(c.m!==MAP)continue;
  const L=allyFoes();if(c.drift){let T=null,bd=400;for(const o of L){const d=dist(o,c);if(d<bd){bd=d;T=o}}if(T&&bd>10){const l=bd;c.x+=(T.x-c.x)/l*55*dt;c.y+=(T.y-c.y)/l*55*dt}}
  for(const o of L){if(dist(o,c)>c.R+(isBig(o)?18:6))continue;const fresh=poison(o,c.dps,4,c.rot,c.burst?c.dps:0);if(c.choke&&!isBoss(o))o.slowT=Math.max(o.slowT||0,.35);if(fresh&&!c.seen.has(o)&&c.xp<8){c.seen.add(o);c.xp+=2;abXP(2,o.x,o.y-30)}}}}
// ---- bloom
function castBloom(pt){const x=pt?pt.x:P.x+P.fx*34,y=pt?pt.y:P.y+P.fy*34*TILT+6,R=130*(1+.15*rk('d_bloom','rad')),n=4+2*rk('d_bloom','pulse'),h=12+3*rk('d_bloom','nect');
 BLOOMS.length=0;BLOOMS.push({x,y,R,n,left:n,h,next:.7,age:0,m:MAP,s:1,xp:0});if(rk('d_bloom','twin'))BLOOMS.push({x:x+(P.fs>0?-70:70),y:y+10,R:R*.75,n,left:n,h:h*.6,next:1.2,age:0,m:MAP,s:.7,xp:0});
 leafBurst(x,y-10,16);SND.play('ward',x,y);return true}
function updBlooms(dt){for(let i=BLOOMS.length-1;i>=0;i--){const b=BLOOMS[i];b.age+=dt;if(b.left<=0){b.fade=(b.fade||0)+dt;if(b.fade>.8)BLOOMS.splice(i,1);continue}if(b.m!==MAP)continue;b.next-=dt;
  if(b.next<=0){b.next=1.5;b.left--;RINGS.push({x:b.x,y:b.y,R:b.R,life:.7,col:'#f6e27a',heal:1});SND.play('pick',b.x,b.y);
   if(P.hp>0&&dist(P,b)<b.R){const got=heal(b.h);if(got>0&&b.xp<10){const g2=Math.min(10-b.xp,Math.ceil(got/5));b.xp+=g2;abXP(g2)}if(rk('d_bloom','grace')){P.burn=0;P.chill=0}}
   for(const a of PLN)if(a.hp>0&&a.m===MAP&&dist(a,b)<b.R){const hh=Math.min(a.max-a.hp,b.h*1.5*(1+.3*rk('d_bloom','sap')));if(hh>0){a.hp+=hh;nums.push({x:a.x,y:a.y,z:a.k==='tree'?110:50,t:'+'+Math.round(hh),life:.9,col:'#8fe07a'})}if(rk('d_bloom','wild')){a.wb=Math.min(3,a.wb+1);a.wbT=5}}}}}
// ---- thorn armor
function castThorn(){const S=ABX.d_thorn;S.dur=10+3*rk('d_thorn','last');S.t=S.dur;S.xpc=0;leafBurst(P.x,P.y-30,14);SND.play('rustle',P.x,P.y);SND.play('crk',P.x,P.y);abXP(3,P.x,P.y-20);return true}
function thornEnd(){if(!rk('d_thorn','nova'))return;const nr=rk('d_thorn','nrad'),R=110*(1+.2*nr),dm=20+6*nr;RINGS.push({x:P.x,y:P.y,R,life:.5,col:'#8fb35a',thorn:1});SND.play('fimp',P.x,P.y,true);SHK=Math.max(SHK,6);
 for(const o of allyFoes()){const d=dist(o,P);if(d<R+(isBig(o)?20:0)){const l=d||1;hitFoe(o,dm,(o.x-P.x)/l,(o.y-P.y)/TILT/l,300)}}
 for(let i=0;i<30;i++){const an=i/30*6.283;parts.push({x:P.x,y:P.y,z:24,vx:Math.cos(an)*260,vy:Math.sin(an)*200,vz:60+Math.random()*60,k:'bone',col:['#5f7d36','#8fb35a','#3f5a24'][i%3],sz:2.4,life:.6,land:0,rot:0})}}
// ---- decomposition
function rotPlant(x,y){if(TOXP.filter(t=>t.m===MAP).length>=6)TOXP.splice(TOXP.findIndex(t=>t.m===MAP),1);const du=8+4*rk('d_dec','life');TOXP.push({x,y,R:60*(1+.2*rk('d_dec','area')),t:du,T:du,m:MAP,dps:3+2*rk('d_dec','pot'),tk:0,ph:Math.random()*6});dirt(x,y,6)}
function updRot(dt){for(let i=TOXP.length-1;i>=0;i--){const t=TOXP[i];t.t-=dt;if(t.t<=0){TOXP.splice(i,1);continue}if(t.m!==MAP)continue;for(const o of allyFoes())if(dist(o,t)<t.R)poison(o,t.dps,3,0)}}
// ---- cast dispatcher (called from useAbility)
const CASTS={d_wake:castWake,d_root:castRoot,d_spore:castSpore,d_bloom:castBloom,d_thorn:castThorn,f_clone:fwCastClone,f_tk:fwCastTK,f_shield:fwCastShield,f_push:fwCastPush,f_hole:fwCastHole};
const NOPE={d_wake:'No tree or bush close enough.',d_root:'No enemy close enough.',f_tk:'Nothing to lift or throw.'};
function clsCast(id,tg){const S=ABX[id],A=CLSAB[id];if(!S||!A||S.cd>0||S.t>0)return;if(pathMsg(id))return;if(!abLearned(id)||CLS.cur!==A.cls||TEV.on){S.nope=.35;return}
 const mg=feMagic(id),c=mg?feNeed(id):0,pre=mg&&id!=='f_tk';if(pre&&!feHas(c)){S.nope=.35;feFail();return}
 const ok=CASTS[id](tg);if(!ok){S.nope=.35;return}if(pre&&id!=='f_shield')feSpend(c);if(ok==='own'){P.atk=0;return}if(!mg)S.cd=S.cdMax;P.atk=0}
// ---- update (every frame of play)
function clsUpd(dt){ABXP.pool=Math.min(CLSCFG.abPool,ABXP.pool+CLSCFG.abRegen*dt);
 for(const id in CLSAB){const S=ABX[id];if(!S)continue;if(S.t>0){S.t-=dt;if(S.t<=0){S.t=0;if(id==='d_thorn')thornEnd();if(id==='f_shield')fwShieldOff()}}else if(S.cd>0)S.cd-=dt;if(S.nope>0)S.nope-=dt}
 if(ABX.d_thorn.t>0&&(P.hp<=0||!worn('d_thorn')))ABX.d_thorn.t=0;
 fwUpd(dt);trailTick();plFollowMap();updRoots(dt);if(dlgOpen)return;updPlants(dt);updPoison(dt);updClouds(dt);updBlooms(dt);updRot(dt);
 for(const L of[LINKS,RINGS])for(let i=L.length-1;i>=0;i--){L[i].life-=dt;if(L[i].life<=0)L.splice(i,1)}}

// ---- aiming: hold an ability button, drag to move the sight, release to cast
const AIMAB={d_wake:{R:300,k:'tree'},d_root:{R:340,k:'foe'},d_spore:{R:330,k:'pt'},d_bloom:{R:220,k:'pt'},
 f_tk:{get R(){return fwReach()},k:'tk'},f_shield:{R:90,k:'hold'},f_push:{get R(){return fwPushR()},k:'dir'},f_hole:{R:FWCFG.hole.aim,k:'pt'}};
const DAIM={on:false,id:null,i:0,ab:null,dx:0,dy:0,l:0,moved:false,x:0,y:0,tg:null};
function daimStart(i,ab,e){const S=ABX[ab];if(!S||P.hp<=0||dlgOpen||paused||P.frz>0)return;if(pathMsg(ab))return;if(S.cd>0||S.t>0){S.nope=.35;return}if(!abLearned(ab)||CLS.cur!==CLSAB[ab].cls){S.nope=.35;return}if(feMagic(ab)&&ab!=='f_tk'&&!feHas(feNeed(ab))){S.nope=.35;feFail();return}
 Object.assign(DAIM,{on:true,id:e.pointerId,i,ab,dx:P.fx,dy:P.fy,l:0,moved:false,tg:null});daimUpd();if(AIMAB[ab].k==='hold'){clsCast(ab);if(!FWS.on)DAIM.on=false}}
function daimUpd(){const A2=AIMAB[DAIM.ab],d=A2.R*Math.min(1,DAIM.l/70);DAIM.x=P.x+DAIM.dx*d;DAIM.y=P.y+DAIM.dy*d*TILT;let tg=null;
 if(A2.k==='tree'){const L=wakeList();let bd=85;for(const o of L){if(!wakeOK(o)||Math.hypot(o.x-P.x,(o.y-P.y)/TILT)>A2.R+20)continue;const q=Math.hypot(o.x-DAIM.x,(o.y-DAIM.y)/TILT);if(q<bd){bd=q;tg=o}}}
 else if(A2.k==='tk'){tg=fwTkPick(DAIM.x,DAIM.y,A2.R)}
 else if(A2.k==='foe'){let bd=95;for(const o of allyFoes()){if(dist(o,P)>A2.R+30)continue;const q=Math.hypot(o.x-DAIM.x,(o.y-DAIM.y)/TILT);if(q<bd){bd=q;tg=o}}}
 DAIM.tg=tg}
function daimEnd(){DAIM.on=false;const ab=DAIM.ab;const k0=AIMAB[ab].k;if(k0==='hold'){fwShieldOff();return}if(paused||dlgOpen||P.hp<=0)return;if(!DAIM.moved){clsCast(ab);return}daimUpd();const k=AIMAB[ab].k;
 if(k==='dir'){clsCast(ab,{dx:DAIM.dx,dy:DAIM.dy});return}if(k==='tk'){if(!DAIM.tg){ABX[ab].nope=.35;return}clsCast(ab,DAIM.tg);return}
 if(k==='pt'){if(blocked(DAIM.x,DAIM.y,true)&&ab==='d_bloom'){ABX[ab].nope=.35;return}clsCast(ab,{x:DAIM.x,y:DAIM.y});return}
 if(!DAIM.tg){ABX[ab].nope=.35;return}clsCast(ab,DAIM.tg)}
cv.addEventListener('pointermove',e=>{if(!DAIM.on||e.pointerId!==DAIM.id)return;const[x,y]=pp(e),b=bAb(DAIM.i),dx=x-b.x,dy=y-b.y,l=Math.hypot(dx,dy);if(l>14){DAIM.moved=true;DAIM.dx=dx/l;DAIM.dy=dy/l;DAIM.l=l}else DAIM.l=0;daimUpd()});
cv.addEventListener('pointerup',e=>{if(!DAIM.on||e.pointerId!==DAIM.id)return;daimEnd()});
cv.addEventListener('pointercancel',e=>{if(DAIM.on&&e.pointerId===DAIM.id){DAIM.on=false;if(AIMAB[DAIM.ab]&&AIMAB[DAIM.ab].k==='hold')fwShieldOff()}});
function drawDAimBtn(){if(!DAIM.on)return;const b=bAb(DAIM.i),k=Math.min(1,DAIM.l/70);g.save();g.strokeStyle='rgba(214,245,160,.6)';g.lineWidth=2;g.setLineDash([4,5]);g.beginPath();g.arc(b.x,b.y,70,0,7);g.stroke();g.setLineDash([]);g.fillStyle='rgba(166,227,106,.9)';g.strokeStyle=INK;g.lineWidth=2.4;g.beginPath();g.arc(b.x+DAIM.dx*70*k,b.y+DAIM.dy*70*k,10,0,7);g.fill();g.stroke();g.restore()}
function drawDAim(){if(!DAIM.on||P.hp<=0)return;daimUpd();if(CLSAB[DAIM.ab]&&CLSAB[DAIM.ab].cls==='feid'){fwDrawAim();return}const ts=performance.now()/1000,A2=AIMAB[DAIM.ab];g.save();
 g.save();g.translate(P.x,P.y);g.scale(1,TILT);g.strokeStyle='rgba(214,245,160,.45)';g.lineWidth=2;g.setLineDash([8,8]);g.lineDashOffset=-ts*20;g.beginPath();g.arc(0,0,A2.R,0,7);g.stroke();g.setLineDash([]);g.restore();
 const tg=DAIM.tg,x=tg?tg.x:DAIM.x,y=tg?tg.y:DAIM.y,ok=tg||A2.k==='pt';
 g.strokeStyle=ok?'rgba(214,245,160,.75)':'rgba(240,200,160,.6)';g.lineWidth=2.4;g.setLineDash([6,6]);g.beginPath();g.moveTo(P.x,P.y-20);g.quadraticCurveTo((P.x+x)/2,Math.min(P.y,y)-60,x,y-(tg?20:0));g.stroke();g.setLineDash([]);
 g.save();g.translate(x,y);g.scale(1,TILT);const rr=A2.k==='pt'?(DAIM.ab==='d_spore'?80*(1+.15*rk('d_spore','wide')):130*(1+.15*rk('d_bloom','rad'))):(tg&&isBig(tg)?40:28)+Math.sin(ts*6)*3;
 g.fillStyle=ok?'rgba(166,227,106,.18)':'rgba(240,180,140,.15)';g.beginPath();g.arc(0,0,rr,0,7);g.fill();g.strokeStyle=ok?'#d7f5b0':'#f0c8a0';g.lineWidth=3;g.stroke();
 g.rotate(ts*1.5);for(let k2=0;k2<4;k2++){g.rotate(Math.PI/2);g.beginPath();g.moveTo(rr-7,0);g.lineTo(rr+7,0);g.stroke()}g.restore();
 if(tg&&A2.k==='tree'){g.fillStyle='rgba(214,245,160,.9)';g.font='bold 22px "Patrick Hand",system-ui';g.textAlign='center';g.fillText('✦',x,y-(tg.k==='bush'?40:110)-Math.sin(ts*5)*4)}
 g.restore()}

// ---- creature pathing: straight when clear, else follow the trail the player walked, steer round small obstacles
const PTR={m:null,pts:[],seq:0};let CLSM=null;
function los(x0,y0,x1,y1){const d=Math.hypot(x1-x0,(y1-y0)/TILT),n=Math.ceil(d/16);for(let i=1;i<n;i++){const t=i/n;if(blocked(x0+(x1-x0)*t,y0+(y1-y0)*t))return false}return true}
function trailTick(){if(PTR.m!==MAP){PTR.m=MAP;PTR.pts.length=0}if(P.hp<=0)return;const q=PTR.pts[PTR.pts.length-1];if(!q||Math.hypot(P.x-q[0],(P.y-q[1])/TILT)>26){PTR.pts.push([P.x,P.y,++PTR.seq]);if(PTR.pts.length>90)PTR.pts.shift()}}
function plNav(a,tx,ty,sp,dt){a.navT=(a.navT||0)-dt;
 if(a.navT<=0){a.navT=.3;a.wpt=null;if(!los(a.x,a.y,tx,ty)){const L=PTR.pts;let n=0;for(let i=L.length-1;i>=0&&n<45;i--){const q=L[i];if(q[2]<(a.ti||0))break;if(Math.hypot(q[0]-a.x,(q[1]-a.y)/TILT)>700)continue;n++;if(los(a.x,a.y,q[0],q[1])){a.wpt=q;break}}}else a.ti=PTR.seq}
 let gx=tx,gy=ty;if(a.wpt){gx=a.wpt[0];gy=a.wpt[1];if(Math.hypot(gx-a.x,(gy-a.y)/TILT)<14){a.ti=a.wpt[2];a.navT=0}}
 const dx=gx-a.x,dy=(gy-a.y)/TILT,d=Math.hypot(dx,dy)||1,ux=dx/d,uy=dy/d,st=Math.min(d,sp*dt);
 const step=(vx,vy)=>{const sx=a.x+vx*st,sy=a.y+vy*st*TILT;if(!blocked(sx,sy)){a.x=sx;a.y=sy;return true}return false};
 if(step(ux,uy)){a.sv=0;return true}const sd=a.sv||(a.sv=Math.random()<.5?1:-1);
 for(const r of[.6*sd,1.2*sd,-.6*sd,-1.2*sd,1.8*sd,-1.8*sd]){const c=Math.cos(r),sn=Math.sin(r);if(step(ux*c-uy*sn,ux*sn+uy*c)){if(Math.abs(r)>1)a.sv=r>0?1:-1;return true}}a.sv=-sd;return false}
function freeNear(x,y,r0){for(let k=0;k<24;k++){const an=k*2.4+Math.random()*.4,rr=r0+(k%4)*16,px=x+Math.cos(an)*rr,py=y+Math.sin(an)*rr*TILT;if(!blocked(px,py)&&los(x,y,px,py))return[px,py]}return[x,y]}
function plWarp(a){const q=freeNear(P.x,P.y,46+(a.k==='tree'?20:0));if(a.m===MAP&&vis(a.x,a.y))leafBurst(a.x,a.y-30,8);a.x=q[0];a.y=q[1];a.wpt=null;a.ti=PTR.seq;a.navT=0;a.ck=0;a.cx=a.x;a.cy=a.y;leafBurst(a.x,a.y-30,10)}
function plFollowMap(){if(CLSM===MAP)return;const old=CLSM;CLSM=MAP;if(!old||P.hp<=0||old==='reaper'||MAP==='reaper')return;
 for(const a of PLN)if(a.m===old&&a.hp>0){a.m=MAP;a.ign=null;plWarp(a)}}
