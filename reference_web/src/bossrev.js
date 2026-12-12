// ---- Editor only: every boss comes back to life 6 game hours after it dies (nothing is saved in the editor).
// NEW BOSSES: add one line here (map, home spot, how to tell it is dead, how to bring it back).
var BOSSREV=[
 {id:'Bone King',m:'forest',h:()=>BH,dead:()=>!!B.done,rev:()=>{B.done=false;B.hp=B.max;resetB()}},
 {id:'Bandit',m:'forest',h:()=>BNH,dead:()=>BN.hp<=0,rev:()=>{BN.hp=BN.max;resetBN()}},
 {id:'Wizard',m:'cave',h:()=>null,dead:()=>!!(window.WZ&&WZ.done),rev:()=>{WZ.done=false;caveReset()}},
 {id:'Yeti Warlord',m:'frost',h:()=>({x:GIX,y:GIY}),dead:()=>!!YB.dead,rev:()=>{YB.dead=false;ybLeave()}},
 {id:'Athronos',m:'reaper',h:()=>RKB,dead:()=>!!RKDEAD,rev:()=>{RKDEAD=false;rkReset()}}];
var BRT={};const BREV_MIN=360;
function bossRevUpd(){if(!EDIT){for(const k in BRT)delete BRT[k];return}
 for(const b of BOSSREV){let d=false;try{d=b.dead()}catch(e){}if(!d){delete BRT[b.id];continue}
  if(BRT[b.id]===undefined){BRT[b.id]=WT;continue}
  if(WT-BRT[b.id]<BREV_MIN)continue;
  let away=MAP!==b.m;if(!away){const h=b.h();away=!!h&&Math.hypot(P.x-h.x,(P.y-h.y)/TILT)>900}
  if(!away)continue;try{b.rev();delete BRT[b.id];toast('Editor: '+b.id+' has risen again.')}catch(e){safeWarn(e)}}}
// ---- the editor keeps its own save, apart from the real game
const SKED='forest_save_v1_editor';
function edSave(d){try{localStorage.setItem(SKED,JSON.stringify(d))}catch(e){}}
function getEdSave(){try{const v=localStorage.getItem(SKED);if(v)return JSON.parse(v)}catch(e){}return null}
function edClear(){try{localStorage.removeItem(SKED)}catch(e){}}
