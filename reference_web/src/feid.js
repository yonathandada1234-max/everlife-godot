// ======== FEIDWEAVER: clone, telekinesis, shield, push, black hole + 5 passives. Balance lives in FWCFG (cls_core.js).
var FWC=[],FLT=[],FWH=[],FWP=[],FWW=[],FWR=[],FWZ=[];
const FWS={on:false,dx:1,dy:0,hp:0,max:0,hitT:0,fade:0},FWE={p:0,pct:0},FWD={still:0,on:false,lx:0,ly:0,a:0},FWK={map:null,cls:null};
const FWT=()=>performance.now()/1000,fwMag=k=>1+AV('mag')*k;
const FPU='#9b7cf0',FBL='#6fb6ff';
function fwFoes(){let L=[];try{L=lockFoes()}catch(e){}return L.filter(o=>o&&o.hp>0&&!ANIM.includes(o))}
// size class used by push and pull: 0 small, 1 medium, 2 large, 3 boss (never moved)
function fwSz(o){if(isBoss(o)||o===RK||o.boss)return 3;if(isBig(o)||o.yeti||(o.max||0)>=100)return 2;if((o.max||0)>=70)return 1;return 0}
function fwMovable(o,lv){const z=fwSz(o);return z===0||(z===1&&lv>=2)||(z===2&&lv>=3)}
function fwEmpM(a){if(a===P||!a)return FWE.p>FWT()?1+FWE.pct:1;return a._emp>FWT()?1+(a._empP||0):1}
function fwSpark(x,y,n,z=30,sp=120){for(let i=0;i<n;i++){const an=Math.random()*6.283,v=sp*(.4+Math.random()*.8);parts.push({x,y,z:z+Math.random()*20,vx:Math.cos(an)*v,vy:Math.sin(an)*v*.6,vz:40+Math.random()*90,k:'bone',col:[FPU,FBL,'#e6dcff','#bfe0ff'][i%4],sz:1.8+Math.random()*1.4,life:.5+Math.random()*.4,land:0,rot:0})}}
function fwHit(o,n,ux,uy){if(!o||o.hp<=0)return 0;n=Math.max(1,Math.round(n));hitFoe(o,n,ux,uy);abXP(n*.4,o.x,o.y-20);return n}
// ---------- clean-up on map change, class change or death
function fwClear(keepF){if(!keepF){for(const f of FLT){f.x=P.x+(Math.random()-.5)*30;f.y=P.y+(Math.random()-.5)*20;fwDropBack(f)}FLT.length=0}for(const a of FWC)fwSpark(a.x,a.y,10);FWC.length=0;FWH.length=0;FWP.length=0;FWW.length=0;FWR.length=0;FWZ.length=0;
 if(FWS.on){FWS.on=false;if(ABX.f_shield)ABX.f_shield.t=0}FWD.on=false;FWD.still=0}
// ---------- Feid Clone
function fwCastClone(){if(P.hp<=0)return false;const C=FWCFG.clone;for(const a of FWC)fwSpark(a.x,a.y,12);FWC.length=0;
 const pct=C.pct+C.pctR*rk('f_clone','pow'),dur=C.dur+C.durR*rk('f_clone','dur'),q=freeNear(P.x,P.y,40),mx=Math.round(HPMAX()*pct);
 const a={k:'clone',x:q[0],y:q[1],m:MAP,hp:mx,max:mx,t:dur,t0:dur,pct,fs:P.fs,fx:P.fx,fy:P.fy,walk:0,atk:0,cd:.5,hitDone:true,wep:GEAR.weapon,rng:RNGW(),fl:0,born:FWT()};
 FWC.push(a);fwSpark(a.x,a.y,26,10,160);SND.play('ward',a.x,a.y);SND.play('dash');abXP(6,a.x,a.y-40);return true}
function fwCloneDmg(a){const c0=CHM;CHM=1;const d=PD()*a.pct*fwEmpM(a)/fwEmpM(P);CHM=c0;return d}
function fwUpdClone(a,dt){a.t-=dt;if(a.fl>0)a.fl-=dt;if(a.t<=0||a.hp<=0){fwSpark(a.x,a.y,22,20,150);SND.play('shade',a.x,a.y,true);return false}
 if(a.m!==MAP)return true;const dP=Math.hypot(P.x-a.x,(P.y-a.y)/TILT);if(dP>700){const q=freeNear(P.x,P.y,46);a.x=q[0];a.y=q[1];fwSpark(a.x,a.y,10)}
 if(!a.tg||a.tg.hp<=0||Math.hypot(a.tg.x-a.x,(a.tg.y-a.y)/TILT)>400){a.tg=null;let bd=320;for(const o of fwFoes()){const d=Math.hypot(o.x-a.x,(o.y-a.y)/TILT);if(d<bd&&Math.hypot(o.x-P.x,(o.y-P.y)/TILT)<480){bd=d;a.tg=o}}}
 const sp=195*MSPD();let moving=false;
 if(a.tg){const o=a.tg,d=Math.hypot(o.x-a.x,(o.y-a.y)/TILT),want=a.rng?(a.wep==='twand'?210:230):56;
  if(d>want){moving=plNav(a,o.x,o.y,sp,dt)}else if(a.rng&&d<120){const ux=(a.x-o.x)/(d||1),uy=(a.y-o.y)/TILT/(d||1),nx=a.x+ux*sp*.6*dt,ny=a.y+uy*sp*.6*dt*TILT;if(!blocked(nx,ny)){a.x=nx;a.y=ny;moving=true}}
  const ux=(o.x-a.x)/(d||1),uy=(o.y-a.y)/TILT/(d||1);if(a.atk<=0){a.fx=ux;a.fy=uy;if(Math.abs(ux)>.2)a.fs=ux>0?1:-1}
  a.cd-=dt;if(a.cd<=0&&a.atk<=0&&d<=want+14){a.atk=.25;a.hitDone=false;a.cd=WCD()*1.05}}
 else{a.cd=Math.max(a.cd-dt,0);if(dP>80){const tx=P.x-P.fx*46+(P.fs>0?-30:30),ty=P.y-P.fy*30*TILT+10;moving=plNav(a,tx,ty,dP>260?sp*1.5:sp,dt);const ux=(tx-a.x),uy=(ty-a.y);if(Math.abs(ux)>4){a.fs=ux>0?1:-1;a.fx=Math.sign(ux)||1;a.fy=0}}}
 if(moving){a.walk+=dt*12;const sk=Math.floor(a.walk/Math.PI);if(sk!==a.sk){a.sk=sk;const dP2=Math.hypot(P.x-a.x,(P.y-a.y)/TILT);if(dP2<600)SND.play('step',(MAP==='reaper'?.35:.7)*Math.max(.3,1-dP2/600),0,fwSurf(a.x,a.y))}}
 if(a.atk>0){a.atk-=dt;if(!a.hitDone&&a.atk<.17){a.hitDone=true;const dm=fwCloneDmg(a),aim=Math.atan2(a.fy,a.fx);
   if(!a.rng){SND.play('swing',a.x,a.y,a.wep||'fists');const R=80*(a.wep?1:.65);for(const o of fwFoes()){const dx=o.x-a.x,dy=(o.y-a.y)/TILT,l=Math.hypot(dx,dy);if(l>R+(isBig(o)?30:0))continue;let df=Math.abs(Math.atan2(dy,dx)-aim);df=Math.min(df,6.283-df);if(df<1.3){hitFoe(o,dm,dx/(l||1),dy/(l||1),180);o._lp=a;o._lpt=performance.now()}}}
   else if(a.wep==='twand'){const o=a.tg;if(o&&o.hp>0){hitFoe(o,dm,a.fx,a.fy);FWZ.push({x0:a.x,y0:a.y-30,x1:o.x,y1:o.y-24,life:.18});SND.play('zap',a.x,a.y,false)}}
   else{const ar=a.wep==='bow',v=ar?600:430;FWP.push({x:a.x+a.fx*18,y:a.y+a.fy*18*TILT,vx:a.fx*v,vy:a.fy*v*TILT,life:.8,dm,k:ar?'arrow':'fire',a:aim});SND.play(ar?'bow':'fire',a.x,a.y)}}}
 return true}
function fwUpdProj(dt){for(let i=FWP.length-1;i>=0;i--){const q=FWP[i];q.x+=q.vx*dt;q.y+=q.vy*dt;q.life-=dt;let dead=q.life<=0||blocked(q.x,q.y,true);
  if(!dead)for(const o of fwFoes()){if(Math.hypot(o.x-q.x,(o.y-q.y)/TILT)<(isBig(o)?34:18)){const l=Math.hypot(q.vx,q.vy)||1;hitFoe(o,q.dm,q.vx/l,q.vy/l/TILT);if(q.k==='fire'&&o.burn!==undefined){o.burn=Math.max(o.burn||0,2)}dead=true;break}}
  if(dead){FWP.splice(i,1);fwSpark(q.x,q.y,4,16,60);if(q.k==='fire')SND.play('fimp',q.x,q.y,false)}}}
function fwSurf(x,y){if(MAP==='cave'||MAP==='tomb')return'cave';if(MAP==='reaper')return'grass';if(MAP==='frost')return'snow';if(MAP==='home')return'wood';try{if(Math.abs(y-BY)<BW&&Math.abs(x-riverX(BY))<RHW+34)return'wood';if(Math.abs(y-pathY(x))<58)return'path'}catch(e){}return'grass'}
// draw the clone with the player's own drawing: swap its state into P for a moment
function fwDrawClone(a){const t=FWT(),fa=Math.min(1,a.t/1.2,(t-a.born)*3);g.save();
 g.globalAlpha=.5*fa;const gl=g.createRadialGradient(a.x,a.y-26,4,a.x,a.y-26,44);gl.addColorStop(0,'rgba(155,124,240,.55)');gl.addColorStop(1,'rgba(111,182,255,0)');g.fillStyle=gl;g.beginPath();g.ellipse(a.x,a.y-26,40,46,0,0,7);g.fill();g.restore();
 const keep=Object.assign({},P),aon=A.on,fon=FAIM.on,don=DAIM.on;
 Object.assign(P,{x:a.x,y:a.y,fs:a.fs,fx:a.fx,fy:a.fy,walk:a.walk,atk:a.atk,hp:Math.max(1,a.hp),dash:0,flash:a.fl>0?a.fl:0,frz:0,burn:0,chill:0,slip:0,inv:0,_lx:a._lx,_ly:a._ly,_mv:a._mv,chv:0});
 A.on=false;FAIM.on=false;DAIM.on=false;const gw=GEAR.weapon;GEAR.weapon=a.wep;
 g.save();g.globalAlpha=.88*fa;try{drawPlayer()}catch(e){}g.restore();
 a._lx=P._lx;a._ly=P._ly;a._mv=P._mv;GEAR.weapon=gw;for(const k in P)if(!(k in keep))delete P[k];Object.assign(P,keep);A.on=aon;FAIM.on=fon;DAIM.on=don;
 g.save();g.globalCompositeOperation='lighter';g.globalAlpha=.25*fa;g.fillStyle=FPU;g.beginPath();g.ellipse(a.x,a.y-28,15,30,0,0,7);g.fill();g.restore();
 g.save();g.translate(a.x,a.y);g.scale(1,TILT*.5);g.strokeStyle='rgba(190,170,255,'+(.6*fa).toFixed(2)+')';g.lineWidth=2;g.beginPath();g.arc(0,0,18+Math.sin(t*5)*2,0,7);g.stroke();g.restore();
 if(Math.random()<.25)parts.push({x:a.x+(Math.random()-.5)*24,y:a.y,z:10+Math.random()*40,vx:0,vy:0,vz:30,k:'bone',col:Math.random()<.5?FPU:FBL,sz:1.6,life:.5,land:0,rot:0});
 if(a.hp<a.max){const w=34,k=Math.max(0,a.hp/a.max);g.fillStyle='rgba(0,0,0,.45)';g.fillRect(a.x-w/2,a.y-72,w,5);g.fillStyle='#a58cff';g.fillRect(a.x-w/2,a.y-72,w*k,5)}
 if(a.feMax){const w=34,k=Math.max(0,Math.min(1,a.fe/a.feMax));g.fillStyle='rgba(0,0,0,.45)';g.fillRect(a.x-w/2,a.y-66,w,3);g.fillStyle='#7d6be0';g.fillRect(a.x-w/2,a.y-66,w*k,3)}}
// ---------- Telekinesis
function fwReach(){return FWCFG.tk.reach*(1+FWCFG.tk.reachR*rk('f_tk','reach'))}
function fwCap(){return Math.min(4,FWCFG.tk.cap+rk('f_tk','cap'))}
function fwLiftables(){const L=[];for(const q of PUSH)if(!q.big&&!q._tk&&q.t>=1&&(q.m||'forest')===MAP)L.push({lift:1,kind:'stone',ref:q,x:q.x,y:q.y});
 for(const d of DROPS)if((d.id==='branch'||d.id==='coal')&&!d.ft)L.push({lift:1,kind:d.id,ref:d,x:d.x,y:d.y});return L}
function fwTkPick(x,y,R){let best=null,bd=62;for(const o of fwLiftables()){if(Math.hypot(o.x-P.x,(o.y-P.y)/TILT)>R+20)continue;const d=Math.hypot(o.x-x,(o.y-y)/TILT);if(d<bd){bd=d;best=o}}
 if(best&&FLT.length<fwCap())return best;if(!FLT.length)return best;bd=95;let fo=null;for(const o of fwFoes()){if(Math.hypot(o.x-P.x,(o.y-P.y)/TILT)>R+80)continue;const d=Math.hypot(o.x-x,(o.y-y)/TILT);if(d<bd){bd=d;fo=o}}return fo||best}
function fwLift(L){if(FLT.length>=fwCap()){return false}const fc=feCost('f_tk');if(!feHas(fc)){ABX.f_tk.nope=.35;feFail();return false}feSpend(fc);
 if(L.kind==='stone'){const q=L.ref;q._tk={x:q.x,y:q.y};q.x=q.fx=q.tx=-99999;q.y=q.fy=q.ty=-99999}else{const i=DROPS.indexOf(L.ref);if(i<0)return false;DROPS.splice(i,1)}
 FLT.push({kind:L.kind,ref:L.ref,ox:L.x,oy:L.y,x:L.x,y:L.y,z:0,st:'rise',t:0,a:Math.random()*6,ph:Math.random()*6,rot:Math.random()*6});
 fwSpark(L.x,L.y,12,4,80);SND.play('ward',L.x,L.y);ABX.f_tk.cd=FWCFG.tk.lift;return true}
function fwThrow(o){const fl=FLT.filter(f=>f.st!=='fly');if(!fl.length||!o)return false;fl.forEach((f,i)=>{f.st='fly';f.tg=o;f.dl=i*.09;f.lx=o.x;f.ly=o.y});face(o.x);P.fx=(o.x-P.x);P.fy=(o.y-P.y)/TILT;const l=Math.hypot(P.fx,P.fy)||1;P.fx/=l;P.fy/=l;SND.play('dash');return true}
function fwCastTK(tg){if(P.hp<=0)return false;const R=fwReach();
 if(tg&&tg.lift)return fwLift(tg)?'own':false;
 if(tg&&tg.hp>0)return fwThrow(tg);
 // a plain tap: throw at the closest enemy if something floats, otherwise lift the closest object
 if(FLT.length){let bd=R+60,fo=null;for(const o of fwFoes()){const d=Math.hypot(o.x-P.x,(o.y-P.y)/TILT);if(d<bd){bd=d;fo=o}}if(fo)return fwThrow(fo)}
 let bd=R,best=null;for(const o of fwLiftables()){const d=Math.hypot(o.x-P.x,(o.y-P.y)/TILT);if(d<bd){bd=d;best=o}}if(best&&FLT.length<fwCap())return fwLift(best)?'own':false;return false}
function fwPlace(x,y){if(!blocked(x,y))return[x,y];for(let r=10;r<160;r+=10)for(let k=0;k<12;k++){const an=k/12*6.283,px=x+Math.cos(an)*r,py=y+Math.sin(an)*r*TILT;if(!blocked(px,py))return[px,py]}return[x,y]}
function fwDropBack(f){if(f.kind==='stone'){const q=f.ref,p=fwPlace(f.x,f.y);q.x=q.fx=q.tx=p[0];q.y=q.fy=q.ty=p[1];q.m=MAP==='forest'?undefined:MAP;q._tk=null}
 else{const p=fwPlace(f.x,f.y);DROPS.push({x:p[0],y:p[1],id:f.kind,t:WT,np:true})}}
function fwUpdFloat(dt){const n=FLT.filter(f=>f.st!=='fly').length;let i=0;const t=FWT();
 for(let j=FLT.length-1;j>=0;j--){const f=FLT[j];f.rot+=dt*(f.st==='fly'?9:1.2);
  if(f.st==='fly'){if(f.dl>0){f.dl-=dt;continue}let o=f.tg;if(!o||o.hp<=0){o=null;let bd=220;for(const q of fwFoes()){const d=Math.hypot(q.x-f.x,(q.y-f.y)/TILT);if(d<bd){bd=d;o=q}}f.tg=o}
   const tx=o?o.x:f.lx,ty=o?o.y:f.ly,dx=tx-f.x,dy=(ty-f.y)/TILT,d=Math.hypot(dx,dy),st=FWCFG.tk.spd*dt;f.z+=(18-f.z)*Math.min(1,dt*6);
   if(d<=Math.max(st,o&&isBig(o)?30:20)){FLT.splice(j,1);
    if(o){const base=FWCFG.tk.dmg[f.kind]||30,dm=base*(1+FWCFG.tk.impR*rk('f_tk','imp'))*fwMag(FWCFG.tk.mag)*fwEmpM(P);fwHit(o,dm,dx/(d||1),dy/(d||1));SHK=Math.max(SHK,3);SND.play('rock',o.x,o.y);fwSpark(o.x,o.y,10,20,120)}
    f.x=tx;f.y=ty;if(f.kind==='stone'||!o)fwDropBack(f);else for(let k=0;k<10;k++)parts.push({x:f.x,y:f.y,z:20,vx:(Math.random()-.5)*200,vy:(Math.random()-.5)*120,vz:80+Math.random()*120,k:'bone',col:f.kind==='coal'?'#2a2420':'#8a6a44',sz:2.4,life:.7,land:0,rot:Math.random()*6});
    continue}
   f.x+=dx/d*st;f.y+=dy/d*st*TILT;continue}
  // orbit beside the player
  const k=i++,an=t*1.5+k*6.283/Math.max(1,n),tx=P.x+Math.cos(an)*40,ty=P.y+Math.sin(an)*16;
  if(f.st==='rise'){f.t+=dt;f.z=46*Math.min(1,f.t/.4);if(f.t>=.4)f.st='orbit'}else f.z=46+Math.sin(t*2.2+f.ph)*5;
  f.x+=(tx-f.x)*Math.min(1,dt*(f.st==='rise'?4:7));f.y+=(ty-f.y)*Math.min(1,dt*(f.st==='rise'?4:7))}}
function fwDrawObj(f){const t=FWT();g.save();g.translate(f.x,f.y);g.globalAlpha=.25;g.fillStyle=INK;g.beginPath();g.ellipse(0,0,10,4,0,0,7);g.fill();g.globalAlpha=1;
 g.translate(0,-f.z);const gl=g.createRadialGradient(0,0,2,0,0,26);gl.addColorStop(0,'rgba(170,140,255,.45)');gl.addColorStop(1,'rgba(111,182,255,0)');g.fillStyle=gl;g.beginPath();g.arc(0,0,26,0,7);g.fill();
 g.rotate(f.rot*.3);g.strokeStyle=INK;g.lineWidth=3;
 if(f.kind==='stone'){poly(Array.from({length:8},(_,i)=>{const a=i/8*6.283,r=11+Math.sin(i*2.1)*2;return[Math.cos(a)*r,Math.sin(a)*r*.85]}),'#9a968a');g.fillStyle='#bdb9ad';g.beginPath();g.ellipse(-3,-4,5,3,-.4,0,7);g.fill()}
 else if(f.kind==='branch'){g.lineCap='round';g.lineWidth=7;g.beginPath();g.moveTo(-16,6);g.lineTo(16,-6);g.moveTo(2,0);g.lineTo(8,-12);g.stroke();g.strokeStyle='#8a6a44';g.lineWidth=4;g.stroke()}
 else{poly([[-9,-5],[-2,-9],[8,-6],[10,3],[2,8],[-8,5]],'#2e2824');g.fillStyle='#f08a35';g.globalAlpha=.6;g.beginPath();g.arc(2,0,2,0,7);g.fill();g.globalAlpha=1}
 g.restore();if(Math.random()<.15)parts.push({x:f.x+(Math.random()-.5)*16,y:f.y,z:f.z+(Math.random()-.5)*10,vx:0,vy:0,vz:20,k:'bone',col:Math.random()<.5?FPU:FBL,sz:1.5,life:.45,land:0,rot:0})}
// ---------- Feid Shield
function fwShieldArc(){return FWCFG.shield.arc*(1+FWCFG.shield.arcR*rk('f_shield','cov'))}
function fwCastShield(){if(P.hp<=0||FWS.on)return false;const C=FWCFG.shield,S=ABX.f_shield;const mx=C.hp*(1+C.hpR*rk('f_shield','res'));if(FWS.left==null||FWS.lmax!==mx){FWS.left=mx;FWS.lmax=mx}if(FWS.left<mx*.15){S.nope=.35;return false}FWS.on=true;FWS.max=mx;FWS.hp=FWS.left;FWS.hitT=0;FWS.fade=0;
 const d=DAIM.on&&DAIM.ab==='f_shield'&&DAIM.moved?[DAIM.dx,DAIM.dy]:[P.fx,P.fy];FWS.dx=d[0];FWS.dy=d[1];S.dur=C.dur+C.durR*rk('f_shield','sus');S.t=S.dur;SND.play('ward');fwSpark(P.x+FWS.dx*40,P.y+FWS.dy*30,10);return true}
function fwShieldOff(){if(!FWS.on)return;FWS.left=Math.max(0,FWS.hp);FWS.on=false;FWS.fade=.3;if(ABX.f_shield&&ABX.f_shield.t>0)ABX.f_shield.t=0}
function fwShieldBreak(){const x=P.x+FWS.dx*FWCFG.shield.rad,y=P.y+FWS.dy*FWCFG.shield.rad*TILT;fwShieldOff();FWS.fade=0;SND.play('shatter',x,y);SHK=Math.max(SHK,4);
 for(let k=0;k<18;k++)parts.push({x:x+(Math.random()-.5)*50,y:y+(Math.random()-.5)*20,z:20+Math.random()*30,vx:(Math.random()-.5)*220,vy:(Math.random()-.5)*120,vz:60+Math.random()*120,k:'bone',col:[FPU,FBL,'#e6dcff'][k%3],sz:2.4,life:.7,land:0,rot:Math.random()*6})}
function fwInArc(x,y,pad){const dx=x-P.x,dy=(y-P.y)/TILT,d=Math.hypot(dx,dy);if(d>FWCFG.shield.rad+pad||d<4)return 0;let a=Math.abs(Math.atan2(dy,dx)-Math.atan2(FWS.dy,FWS.dx));a=Math.min(a,6.283-a);return a<fwShieldArc()?d:0}
// called by hurt(): returns how much of the blow gets through (0 = all of it stopped)
function fwShieldHit(dx,dy,dmg){if(!FWS.on||(Math.abs(dx)+Math.abs(dy))<.01)return 1;const l=Math.hypot(dx,dy);let a=Math.abs(Math.atan2(-dy/l,-dx/l)-Math.atan2(FWS.dy,FWS.dx));a=Math.min(a,6.283-a);if(a>fwShieldArc())return 1;
 return fwShieldTake(Math.max(1,dmg))}
function fwShieldTake(dmg){FWS.hp-=dmg;FWS.hitT=.18;SND.play('hit',P.x,P.y);abXP(dmg*.2);if(FWS.hp>=0)return 0;const over=-FWS.hp/dmg;fwShieldBreak();return Math.min(1,over)}
function fwUpdShield(dt){if(FWS.fade>0)FWS.fade-=dt;if(FWS.hitT>0)FWS.hitT-=dt;if(!FWS.on){if(FWS.left!=null&&FWS.lmax)FWS.left=Math.min(FWS.lmax,FWS.left+FWS.lmax*FECFG.shieldRegen*dt);return}if(P.hp<=0||!worn('f_shield')||CLS.cur!=='feid'){fwShieldOff();return}
 const sc=feCost('f_shield')*dt;if(!feHas(sc)){FE.e=0;feFail();fwShieldOff();return}feSpend(sc);
 if(DAIM.on&&DAIM.ab==='f_shield'&&DAIM.moved){FWS.dx=DAIM.dx;FWS.dy=DAIM.dy}
 const Rw=FWCFG.shield.rad;for(const o of fwFoes()){const pad=isBig(o)?34:16,d=fwInArc(o.x,o.y,pad);if(d){const ux=(o.x-P.x)/d,uy=(o.y-P.y)/TILT/d,nx=P.x+ux*(Rw+pad),ny=P.y+uy*(Rw+pad)*TILT;if(!blocked(nx,ny)||isBoss(o)){o.x=nx;o.y=ny}}}
 for(let i=arrows.length-1;i>=0;i--){const a=arrows[i];if(fwInArc(a.x,a.y+20,10)){arrows.splice(i,1);fwSpark(a.x,a.y+20,6,20,80);fwShieldTake(14*(a.n||1));if(!FWS.on)break}}}
function fwDrawShield(){const on=FWS.on,al=on?1:FWS.fade/.3;if(al<=0)return;const t=FWT(),R=FWCFG.shield.rad,hw=fwShieldArc(),a0=Math.atan2(FWS.dy,FWS.dx),dmg=on?1-FWS.hp/FWS.max:0;
 g.save();g.translate(P.x,P.y-24);g.globalAlpha=al;
 const arc=(r)=>{g.beginPath();for(let i=0;i<=24;i++){const a=a0-hw+i/24*hw*2;g[i?'lineTo':'moveTo'](Math.cos(a)*r,Math.sin(a)*r*TILT)}};
 for(let h=0;h<5;h++){g.save();g.translate(0,-h*7+14);arc(R);g.strokeStyle=h%2?'rgba(111,182,255,.32)':'rgba(155,124,240,.32)';g.lineWidth=11;g.lineCap='round';g.stroke();g.restore()}
 g.save();g.globalCompositeOperation='lighter';g.translate(0,0);arc(R);g.strokeStyle='rgba(230,220,255,'+(.55+.3*Math.sin(t*9)+(FWS.hitT>0?.4:0)).toFixed(2)+')';g.lineWidth=3;g.stroke();
 g.translate(0,-28);arc(R);g.stroke();g.restore();
 if(dmg>.25){g.strokeStyle='rgba(255,255,255,.85)';g.lineWidth=1.6;const nC=Math.floor(dmg*8);for(let k=0;k<nC;k++){const a=a0-hw*.8+((k*.37)%1)*hw*1.6,x=Math.cos(a)*R,y=Math.sin(a)*R*TILT;g.beginPath();g.moveTo(x,y+6-k%3*6);g.lineTo(x+5,y-4-k%3*6);g.lineTo(x-2,y-12-k%3*6);g.stroke()}}
 g.restore()}
// ---------- Feid Push
function fwPushR(){return FWCFG.push.range*(1+FWCFG.push.rangeR*rk('f_push','reach'))}
function fwCastPush(tg){if(P.hp<=0)return false;const C=FWCFG.push;let dx=P.fx,dy=P.fy;if(tg&&tg.dx!==undefined){dx=tg.dx;dy=tg.dy}const l=Math.hypot(dx,dy)||1;dx/=l;dy/=l;P.fx=dx;P.fy=dy;if(Math.abs(dx)>.2)P.fs=dx>0?1:-1;
 const R=fwPushR(),fo=rk('f_push','force'),dm=C.dmg*(1+C.dmgR*rk('f_push','dest'))*fwMag(C.mag)*fwEmpM(P),kb=C.kb*(1+(fo>=1?C.kbR:0)),aim=Math.atan2(dy,dx);let n=0;
 for(const o of fwFoes()){const ox=o.x-P.x,oy=(o.y-P.y)/TILT,d=Math.hypot(ox,oy);if(d>R+(isBig(o)?30:0))continue;let a=Math.abs(Math.atan2(oy,ox)-aim);a=Math.min(a,6.283-a);if(a>C.arc&&d>40)continue;
  const ux=d?ox/d:dx,uy=d?oy/d:dy;fwHit(o,dm,ux,uy);n++;fwSpark(o.x,o.y,6,26,140);
  if(fwSz(o)===3){o.fl=.15;continue}if(fwMovable(o,fo)&&o.kx!==undefined&&o!==B){o.kx=ux*kb;o.ky=uy*kb*TILT;o.st=o.st==='aim'||o.st==='wind'?'idle':o.st}else o.rootT=Math.max(o.rootT||0,fwSz(o)===1?.6:.4)}
 FWW.push({x:P.x,y:P.y,a:aim,R,hw:C.arc,life:.42,l0:.42});SND.play('boom');SND.play('dash');SHK=Math.max(SHK,5);
 for(let k=0;k<20;k++){const a=aim+(Math.random()-.5)*C.arc*2,v=200+Math.random()*260;parts.push({x:P.x+Math.cos(a)*20,y:P.y+Math.sin(a)*20*TILT,z:22+Math.random()*16,vx:Math.cos(a)*v,vy:Math.sin(a)*v*TILT,vz:20+Math.random()*40,k:'bone',col:[FPU,FBL,'#e6dcff'][k%3],sz:2,life:.45,land:0,rot:0})}
 abXP(4+n*3,P.x,P.y-50);return true}
function fwDrawWave(w){const k=1-w.life/w.l0,r=20+w.R*k;g.save();g.translate(w.x,w.y-18);g.scale(1,TILT);g.globalAlpha=(1-k)*.9;g.globalCompositeOperation='lighter';
 for(let i=0;i<3;i++){const rr=r-i*14;if(!(rr>1))continue;g.beginPath();g.arc(0,0,rr,w.a-w.hw,w.a+w.hw);g.strokeStyle=i%2?'rgba(111,182,255,.8)':'rgba(170,140,255,.85)';g.lineWidth=10-i*3;g.lineCap='round';g.stroke()}g.restore()}
// ---------- Black Hole
function fwCastHole(pt){if(P.hp<=0)return false;const C=FWCFG.hole,gr=rk('f_hole','grav');if(!pt){let o=null;if(LOCK.on){const L=lockTgt();if(L&&dist(L,P)<=C.aim+60)o=L}if(!o){let bd=C.aim;for(const q of fwFoes()){if(!(q.hp>0))continue;const d=dist(q,P);if(d<bd){bd=d;o=q}}}if(o)pt={x:o.x,y:o.y}}let x=pt?pt.x:P.x+P.fx*150,y=pt?pt.y:P.y+P.fy*150*TILT;if(pt)face(x);
 FWH.length=0;FWH.push({x,y,m:MAP,t:0,dur:C.dur+C.durR*rk('f_hole','pers'),R:C.R*(1+(gr>=1?C.RR:0)),gr,dps:C.dps*(1+C.dpsR*rk('f_hole','sing'))*fwMag(C.mag),tick:0,rot:0});SND.play('shade',x,y,true);SND.play('ward',x,y);return true}
function fwUpdHole(dt){for(let i=FWH.length-1;i>=0;i--){const h=FWH[i];h.t+=dt;h.rot+=dt*3;if(h.t>=h.dur+.4){FWH.splice(i,1);continue}if(h.m!==MAP||h.t>h.dur)continue;
  h.tick-=dt;const tk=h.tick<=0;if(tk)h.tick=.5;const pw=1+(h.gr>=1?.35:0);
  for(const o of fwFoes()){const dx=h.x-o.x,dy=(h.y-o.y)/TILT,d=Math.hypot(dx,dy);if(d>h.R)continue;
   if(tk)fwHit(o,h.dps*.5*fwEmpM(P),0,0);
   if(fwMovable(o,h.gr)&&o!==B&&d>8){const sp=(70+170*(1-d/h.R))*pw,st=Math.min(d-6,sp*dt),nx=o.x+dx/d*st,ny=o.y+dy/d*st*TILT;if(!blocked(nx,ny)){o.x=nx;o.y=ny}if(o.kx!==undefined){o.kx*=.8;o.ky*=.8}}}
  if(Math.random()<dt*40){const an=Math.random()*6.283,r=h.R*(.6+Math.random()*.4);parts.push({x:h.x+Math.cos(an)*r,y:h.y+Math.sin(an)*r*TILT,z:20,vx:-Math.cos(an)*r*1.6,vy:-Math.sin(an)*r*TILT*1.6,vz:0,k:'bone',col:Math.random()<.5?FPU:FBL,sz:2,life:.55,land:0,rot:0})}}}
function fwDrawHole(h){const t=FWT(),sc=h.t<.3?h.t/.3:h.t>h.dur?Math.max(0,1-(h.t-h.dur)/.4):1;if(sc<=0)return;g.save();g.translate(h.x,h.y);
 g.save();g.scale(1,TILT);g.globalAlpha=.35*sc;g.strokeStyle='rgba(155,124,240,.6)';g.lineWidth=2;g.setLineDash([6,8]);g.lineDashOffset=t*30;g.beginPath();g.arc(0,0,h.R,0,7);g.stroke();g.setLineDash([]);g.restore();
 g.translate(0,-34);g.scale(sc,sc);const gl=g.createRadialGradient(0,0,2,0,0,46);gl.addColorStop(0,'rgba(120,90,220,.0)');gl.addColorStop(.45,'rgba(120,90,220,.35)');gl.addColorStop(1,'rgba(60,110,220,0)');g.fillStyle=gl;g.beginPath();g.arc(0,0,46,0,7);g.fill();
 for(let k=0;k<2;k++){g.save();g.rotate(h.rot*(k?-1:1)+k);g.scale(1,.36);g.beginPath();g.arc(0,0,34-k*6,0,7);g.strokeStyle=k?'rgba(111,182,255,.9)':'rgba(190,160,255,.95)';g.lineWidth=4;g.setLineDash([22,10]);g.stroke();g.setLineDash([]);g.restore()}
 const cg=g.createRadialGradient(-5,-5,2,0,0,20);cg.addColorStop(0,'#2a2140');cg.addColorStop(.7,'#05030a');cg.addColorStop(1,'#000');g.fillStyle=cg;g.beginPath();g.arc(0,0,19+Math.sin(t*8)*1.2,0,7);g.fill();g.strokeStyle='rgba(200,180,255,.8)';g.lineWidth=2;g.stroke();g.restore()}
// ---------- passives
function fwInf(it){if(!pas('f_inf')||String(it.tag).startsWith('Magic'))return 0;const C=FWCFG.inf,p=C.pct+C.pctR*rk('f_inf','conv')+(CHM>1?C.ch*rk('f_inf','chg'):0);return AV('mag')*2*p}
function fwPulse(){if(!pas('f_pulse')||P.hp<=0)return;const tn=FWT();if(tn-(FWE.pt||0)<.5)return;FWE.pt=tn;const C=FWCFG.pulse,R=C.R*(1+C.RR*rk('f_pulse','rad')),dm=C.dmg*(1+C.dmgR*rk('f_pulse','pow'))*fwMag(C.mag)*fwEmpM(P),dis=rk('f_pulse','dis');
 for(const o of fwFoes()){const dx=o.x-P.x,dy=(o.y-P.y)/TILT,d=Math.hypot(dx,dy);if(d>R+(isBig(o)?24:0))continue;fwHit(o,dm,dx/(d||1),dy/(d||1));if(dis){o._fwsT=Math.max(o._fwsT||0,1);o._fwsP=Math.max(o._fwsP||0,C.slow*dis)}}
 FWR.push({x:P.x,y:P.y,R,life:.28,l0:.28})}
function fwKill(o){if(o._fwk)return;o._fwk=1;const t=FWT();
 if(pas('f_abs')){const C=FWCFG.absorb;let s=C.s+C.sR*rk('f_abs','abs');if(Math.random()<C.ovf*rk('f_abs','ovf'))s*=2;feGain(s);nums.push({x:P.x,y:P.y,z:84,t:'+'+s+' Mana',life:.9,col:'#b9a8ff'})}
 if(pas('f_emp')){const C=FWCFG.emp,R=C.R*(1+C.RR*rk('f_emp','inf')),r=rk('f_emp','per'),du=C.dur+r,pc=r>=0?C.pctR[rk('f_emp','emp')]||C.pct:C.pct;
  if(Math.hypot(P.x-o.x,(P.y-o.y)/TILT)<R&&P.hp>0){FWE.p=t+du;FWE.pct=pc}for(const a of allyHere())if(a.hp>0&&Math.hypot(a.x-o.x,(a.y-o.y)/TILT)<R){a._emp=t+du;a._empP=pc}
  FWR.push({x:o.x,y:o.y,R:R*.6,life:.4,l0:.4,soft:1})}}
function fwUpdDist(dt){const C=FWCFG.dist;if(!pas('f_dist')||P.hp<=0){FWD.on=false;FWD.still=0;return}const mv=Math.hypot(P.x-FWD.lx,P.y-FWD.ly);FWD.lx=P.x;FWD.ly=P.y;
 if(mv>.6||P.dash>0||P.slip>0){FWD.still=0;if(FWD.on)FWD.on=false;return}FWD.still+=dt;const dl=C.delay-C.delayR*rk('f_dist','foc')-(rk('f_dist','foc')>=3?.25:0);if(!FWD.on&&FWD.still>=dl){FWD.on=true;FWD.a=0;SND.play('ward')}
 if(!FWD.on)return;FWD.a=Math.min(1,FWD.a+dt*3);const R=fwDistR(),sl=C.slow+C.slowR*rk('f_dist','dis');
 for(const o of fwFoes())if(Math.hypot(o.x-P.x,(o.y-P.y)/TILT)<R){o._fwsT=Math.max(o._fwsT||0,.15);o._fwsP=Math.max(sl,o._fwsT>.2?o._fwsP||0:0)}
 for(const a of arrows)if(Math.hypot(a.x-P.x,(a.y+20-P.y)/TILT)<R){a.x-=a.vx*dt*sl;a.y-=a.vy*dt*sl;a.life+=dt*sl}}
function fwDistR(){const C=FWCFG.dist;return C.R*(1+C.RR*rk('f_dist','exp'))}
function fwDrawDist(){if(!FWD.on)return;const t=FWT(),R=fwDistR();g.save();g.translate(P.x,P.y);g.globalAlpha=FWD.a;g.scale(1,TILT);
 const gl=g.createRadialGradient(0,0,R*.5,0,0,R);gl.addColorStop(0,'rgba(120,100,220,0)');gl.addColorStop(.85,'rgba(120,110,230,.10)');gl.addColorStop(1,'rgba(150,130,255,.0)');g.fillStyle=gl;g.beginPath();g.arc(0,0,R,0,7);g.fill();
 g.strokeStyle='rgba(190,175,255,.5)';g.lineWidth=2;g.beginPath();for(let i=0;i<=48;i++){const a=i/48*6.283,r=R*(1+.025*Math.sin(a*6+t*3));g[i?'lineTo':'moveTo'](Math.cos(a)*r,Math.sin(a)*r)}g.stroke();
 g.strokeStyle='rgba(130,190,255,.3)';g.setLineDash([5,9]);g.lineDashOffset=-t*20;g.beginPath();g.arc(0,0,R*.72,0,7);g.stroke();g.setLineDash([]);g.restore();
 if(Math.random()<.3){const an=Math.random()*6.283;parts.push({x:P.x+Math.cos(an)*R*.9,y:P.y+Math.sin(an)*R*.9*TILT,z:6,vx:0,vy:0,vz:24,k:'bone',col:Math.random()<.5?FPU:FBL,sz:1.5,life:.6,land:0,rot:0})}}
// ---------- per-frame
function fwUpd(dt){if(FWK.map!==MAP||FWK.cls!==CLS.cur||P.hp<=0){
  // the clone is a summon: it walks through doors with you (cave, cabin, tomb, other regions) until it fades; only death or a new path ends it early
  const mv=P.hp>0&&FWK.cls===CLS.cur&&FWK.map!==MAP,keep=mv?FWC.filter(a=>a.hp>0&&a.t>0):[];
  if(FWK.map!==null&&(FLT.length||FWC.length||FWH.length||FWS.on||FWD.on))fwClear(mv);
  if(mv)for(const f of FLT){f.x=P.x;f.y=P.y;if(f.st==='fly'){f.st='orbit'}}
  for(const a of keep){const q=freeNear(P.x,P.y,46);a.m=MAP;a.x=q[0];a.y=q[1];a.tg=null;a.wpt=null;a.navT=0;a.ti=PTR.seq;FWC.push(a);fwSpark(a.x,a.y,12)}
  FWK.map=MAP;FWK.cls=CLS.cur;if(P.hp<=0)return}
 if(CLS.un.has('druid')&&CLS.un.has('feid')&&OWN.has('mbone'))OWN.delete('mbone');
 if(dlgOpen)return;for(let i=FWC.length-1;i>=0;i--)if(!fwUpdClone(FWC[i],dt))FWC.splice(i,1);fwUpdProj(dt);fwUpdFloat(dt);fwUpdShield(dt);fwUpdHole(dt);fwUpdDist(dt);
 for(const L of[FWW,FWR,FWZ])for(let i=L.length-1;i>=0;i--){L[i].life-=dt;if(L[i].life<=0)L.splice(i,1)}}
function fwList(all){const t=FWT();
 if(MAP!=='forest')for(const q of PUSH)if(q.m===MAP&&!q._tk)all.push({y:q.y,f:()=>drawPushQ(q)});
 for(const a of FWC)if(a.m===MAP)all.push({y:a.y,f:()=>fwDrawClone(a)});for(const f of FLT)all.push({y:f.y+.5,f:()=>fwDrawObj(f)});for(const h of FWH)if(h.m===MAP)all.push({y:h.y,f:()=>fwDrawHole(h)});
 if(FWS.on||FWS.fade>0)all.push({y:P.y+FWS.dy*FWCFG.shield.rad*TILT+(FWS.dy>0?1:-1),f:fwDrawShield});if(FWD.on)all.push({y:-4e6,f:fwDrawDist});
 for(const w of FWW)all.push({y:w.y+40,f:()=>fwDrawWave(w)});
 for(const r of FWR)all.push({y:-3e6,f:()=>{const k=1-r.life/r.l0;g.save();g.translate(r.x,r.y);g.scale(1,TILT);g.globalAlpha=(1-k)*(r.soft?.5:.9);g.strokeStyle=r.soft?'rgba(240,220,140,.9)':'rgba(170,150,255,.9)';g.lineWidth=r.soft?3:6*(1-k)+2;g.beginPath();g.arc(0,0,Math.max(1,r.R*(.3+.7*k)),0,7);g.stroke();g.restore()}});
 for(const q of FWP)all.push({y:q.y,f:()=>{g.save();g.translate(q.x,q.y-22);g.rotate(q.a);if(q.k==='arrow'){g.strokeStyle='#d8ccff';g.lineWidth=3;g.beginPath();g.moveTo(-12,0);g.lineTo(8,0);g.stroke();poly([[8,-3],[14,0],[8,3]],'#bfe0ff')}else{g.fillStyle='rgba(170,140,255,.9)';g.beginPath();g.arc(0,0,7,0,7);g.fill();g.fillStyle='#fff';g.beginPath();g.arc(0,0,3,0,7);g.fill()}g.restore()}});
 for(const z of FWZ)all.push({y:z.y1,f:()=>{g.save();g.strokeStyle='rgba(220,210,255,'+(z.life/.18).toFixed(2)+')';g.lineWidth=3;g.beginPath();g.moveTo(z.x0,z.y0);const n=5;for(let i=1;i<=n;i++){const k=i/n;g.lineTo(z.x0+(z.x1-z.x0)*k+(i<n?(Math.random()-.5)*16:0),z.y0+(z.y1-z.y0)*k+(i<n?(Math.random()-.5)*16:0))}g.stroke();g.restore()}});
 // empowerment glow
 const emp=[];if(FWE.p>t)emp.push(P);for(const a of allyHere())if(a._emp>t)emp.push(a);
 for(const a of emp)all.push({y:a.y-.2,f:()=>{g.save();g.translate(a.x,a.y);g.scale(1,TILT*.55);g.globalAlpha=.55+.25*Math.sin(t*6);g.strokeStyle='#f0d98c';g.lineWidth=2.5;g.beginPath();g.arc(0,0,a===P?20:(a.k==='tree'?34:20),0,7);g.stroke();g.restore()}})}
// ---------- aim drawing (purple version of the druid sight)
function fwDrawAim(){const ab=DAIM.ab,A2=AIMAB[ab],t=FWT();g.save();
 if(A2.k==='hold'){g.restore();return}
 g.save();g.translate(P.x,P.y);g.scale(1,TILT);g.strokeStyle='rgba(190,175,255,.45)';g.lineWidth=2;g.setLineDash([8,8]);g.lineDashOffset=-t*20;g.beginPath();g.arc(0,0,A2.R,0,7);g.stroke();g.setLineDash([]);g.restore();
 if(A2.k==='dir'){const a=Math.atan2(DAIM.dy,DAIM.dx),R=A2.R,hw=FWCFG.push.arc;g.save();g.translate(P.x,P.y);g.scale(1,TILT);g.fillStyle='rgba(155,124,240,.18)';g.strokeStyle='rgba(210,195,255,.8)';g.lineWidth=2.5;g.beginPath();g.moveTo(0,0);g.arc(0,0,R,a-hw,a+hw);g.closePath();g.fill();g.stroke();g.restore();g.restore();return}
 const tg=DAIM.tg,x=tg?tg.x:DAIM.x,y=tg?tg.y:DAIM.y,ok=!!tg||A2.k==='pt';
 g.strokeStyle=ok?'rgba(200,185,255,.8)':'rgba(240,200,160,.6)';g.lineWidth=2.4;g.setLineDash([6,6]);g.beginPath();g.moveTo(P.x,P.y-20);g.quadraticCurveTo((P.x+x)/2,Math.min(P.y,y)-60,x,y-(tg?16:0));g.stroke();g.setLineDash([]);
 g.save();g.translate(x,y);g.scale(1,TILT);const rr=A2.k==='pt'?FWCFG.hole.R*(1+(rk('f_hole','grav')>=1?FWCFG.hole.RR:0)):(tg&&tg.lift?22:tg&&isBig(tg)?40:28)+Math.sin(t*6)*3;
 g.fillStyle=ok?'rgba(155,124,240,.2)':'rgba(240,180,140,.15)';g.beginPath();g.arc(0,0,rr,0,7);g.fill();g.strokeStyle=ok?'#d8ccff':'#f0c8a0';g.lineWidth=3;g.stroke();
 g.rotate(t*1.5);for(let k=0;k<4;k++){g.rotate(Math.PI/2);g.beginPath();g.moveTo(rr-7,0);g.lineTo(rr+7,0);g.stroke()}g.restore();
 if(tg&&tg.lift){g.save();g.globalCompositeOperation='lighter';const gl=g.createRadialGradient(x,y-8,2,x,y-8,30);gl.addColorStop(0,'rgba(170,140,255,.7)');gl.addColorStop(1,'rgba(170,140,255,0)');g.fillStyle=gl;g.beginPath();g.arc(x,y-8,30,0,7);g.fill();g.restore()}
 g.restore()}
