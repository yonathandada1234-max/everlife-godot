// ================= Mana =================
// All balance numbers live here. m = Magic power (AV('mag'), 0..99 at 0..20 points).
// Magic 0 pts ≈ 100 energy / 3 per s · 10 pts ≈ 200 / 5 · 20 pts = 300 / 7 (keeps growing past that).
const FECFG={
 max:m=>100+m*2.0202,
 regen:m=>3+m*.040404,
 cost:{d_wake:30,d_root:20,d_spore:25,d_bloom:30,d_thorn:20,f_clone:45,f_tk:10,f_shield:5,f_push:15,f_hole:35},
 per:{f_tk:'object',f_shield:'second'},   // shown as "10 per object", "5 per second"
 tkHold:3,                                  // Telekinesis: mana per second for each object held in the air
 cloneEff:.10,                              // Energy Efficiency: −10% clone cost per rank
 absorb:{base:2,per:1,dbl:.05},            // Energy Absorption: energy per kill (+1 per rank), double chance per Overflow rank
 shieldRegen:1/6,                           // a lowered shield recovers 1/6 of its durability per second
 flash:.7};
// Hooks for future content (weapon stones, charms, zones, enemies, hybrid classes).
// Each entry is a function; they are applied in order.
const FEMOD={max:[],regen:[],cost:[]};      // max:(v)=>v · regen:(v)=>v · cost:(c,id)=>c
const FE={e:null,fl:0,show:0};
function feMag(){return AV('mag')}
function feMax(){let v=FECFG.max(feMag());for(const f of FEMOD.max)v=f(v);return Math.max(1,Math.round(v))}
function feRegen(){let v=FECFG.regen(feMag());for(const f of FEMOD.regen)v=f(v);return Math.max(0,v)}
// magical abilities cost energy; an ability with phys:1 (future physical classes) keeps its cooldown
function feMagic(id){const A=CLSAB[id];return !!A&&A.ty==='active'&&!A.phys}
function feCost(id){let c=FECFG.cost[id];if(c==null)return 0;if(id==='f_clone')c*=1-FECFG.cloneEff*rk('f_clone','rec');for(const f of FEMOD.cost)c=f(c,id);return Math.max(0,Math.round(c))}
function feNow(){if(FE.e==null)FE.e=feMax();return FE.e}
function feHas(n){return feNow()>=n-1e-6}
function feSpend(n){if(!(n>0))return true;if(!feHas(n))return false;FE.e=feNow()-n;return true}
function feGain(n){if(!(n>0))return;FE.e=Math.min(feMax(),feNow()+n)}
function feFail(){FE.fl=FECFG.flash}
// cost a button must be able to pay before it can be pressed (Telekinesis only pays when lifting, the Shield pays per second)
function feNeed(id){return feMagic(id)?feCost(id):0}
function feUpd(dt){if(SCR!=='play')return;const mx=feMax();if(FE.e==null)FE.e=mx;if(P.hp>0)FE.e=Math.min(mx,FE.e+feRegen()*dt);if(FE.e>mx)FE.e=mx;if(FE.fl>0)FE.fl-=dt;
 const held=FLT.filter(f=>f.st!=='fly');if(held.length&&P.hp>0){const c=held.length*FECFG.tkHold*dt;if(feHas(c))FE.e-=c;else{FE.e=0;feFail();for(const f of held){fwDropBack(f);FLT.splice(FLT.indexOf(f),1)}}}
 for(const a of FWC){if(a.feMax==null){a.feMax=Math.round(mx*a.pct);a.fe=a.feMax}a.fe=Math.min(a.feMax,a.fe+feRegen()*a.pct*dt)}}
// HUD bar under the health bar
function feBar(){try{drawBigF(1/60)}catch(e){}const mx=feMax(),e=feNow(),f=Math.max(0,Math.min(1,e/mx)),fl=FE.fl>0?Math.abs(Math.sin(FE.fl*14)):0;
 bar(30,42,140,15,f,fl>.5?'#c9b4ff':'#7d6be0',0);
 g.save();g.font='bold 11px "Patrick Hand",system-ui';g.direction='ltr';g.textAlign='center';g.textBaseline='middle';g.lineJoin='round';g.lineWidth=2.6;g.strokeStyle='rgba(30,22,40,.9)';const t=Math.floor(e)+' / '+mx;g.strokeText(t,100,50);g.fillStyle='#f4efff';g.fillText(t,100,50);g.restore();
 if(fl>0){g.save();g.globalAlpha=.55*fl;g.strokeStyle='#c9b4ff';g.lineWidth=2;g.beginPath();g.roundRect?g.roundRect(28,40,144,19,8):g.rect(28,40,144,19);g.stroke();g.restore()}}
// Magic gates for future magical mechanisms (like Strength for stones and Agility for tight gaps)
function magReq(n,silent){if(ATTR.mag>=n)return true;if(!silent)toast('The magic here is too strong for you. (Magic '+n+')');return false}
// texts
function feCostTxt(id){if(!feMagic(id))return '';const c=feCost(id),p=FECFG.per[id];return 'Mana '+c+(p?' per '+p:'')+(id==='f_tk'?' · '+FECFG.tkHold+'/s each while held':'')}
(function(){for(const id in CLSAB){const A=CLSAB[id];if(A.ty!=='active'||A.phys)continue;A.chips=A.chips.filter(c=>!/ooldown/i.test(c));A.chips.push(feCostTxt(id).replace('Mana ','Mana · '));
 ITEMS[id].chips='<span class="chip m">'+CLSBY[A.cls].n+' · Active</span>'+A.chips.map(c=>'<span class="chip d">'+c+'</span>').join('');if(ABX[id])ABX[id].chips=ITEMS[id].chips}})();
// keep energy full on a fresh world / load, and show what a point of Magic adds
clsReset=(f=>function(){f.apply(this,arguments);FE.e=null;FE.fl=0})(clsReset);
setAttr=(f=>function(k,v){if(k!=='mag')return f(k,v);const m0=feMax(),r0=feRegen(),e0=feNow();f(k,v);const m1=feMax(),r1=feRegen();if(m1!==m0){FE.e=Math.max(0,Math.min(m1,e0+(m1-m0)))}})(setAttr);
// ability buttons: dark when the energy isn't there; a small cost tag on magical ones
function feDark(id){const S=ABX[id];if(CLSAB[id]&&CLS.cur!==CLSAB[id].cls)return true;if(!feMagic(id))return S.cd>0&&S.t<=0;if(S.t>0)return false;if(id==='f_tk')return !FLT.length&&!feHas(feCost('f_tk'));return !feHas(feNeed(id))}
function feBtnCost(id,b){if(!feMagic(id))return;const c=feCost(id),ok=!feDark(id);g.save();g.font='bold 11px "Patrick Hand",system-ui';g.direction='ltr';g.textAlign='center';g.textBaseline='middle';const x=b.x+b.r*.72,y=b.y+b.r*.72,t=String(c);
 g.fillStyle=ok?'#6a58d0':'#4a4458';g.strokeStyle=INK;g.lineWidth=1.6;g.beginPath();g.arc(x,y,9,0,7);g.fill();g.stroke();g.fillStyle=ok?'#efe9ff':'#a9a3b8';g.fillText(t,x,y+.5);g.restore()}
abNow=(f=>function(id){const s=f(id);if(!feMagic(id)||id==='f_clone')return s;return feCostTxt(id)+(s?' · '+s:'')})(abNow);

let PTHT=0;function pathMsg(id){const A=CLSAB[id];if(!A||CLS.cur===A.cls)return false;ABX[id].nope=.35;if(performance.now()-PTHT>1500){PTHT=performance.now();const c=CLASSES.find(c=>c.id===A.cls);toast('Walk the '+(c?c.n:A.cls)+' path to use this')}return true}
