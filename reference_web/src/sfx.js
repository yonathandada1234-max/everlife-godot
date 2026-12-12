// hit samples: sword/lsword/hammer/fists/arrow/yeti breath/bone king/giant
var HWS=null,HWT=0,MHW=null;
function hwPlay(x,y,k,v,r){SND.play('hsx',x,y,{k:k,v:v||.8,r:r||1})}
function hwKey(w){return w==='lsword'?'lsw':w==='yhammer'?'ham':(!w||w==='fists')?'pun':['sw1','sw2']}
function hwImp(t){if(t.pl||!MHW)return false;const o=t.o;if(performance.now()-MHW.t>400||Math.hypot(o.x-P.x,(o.y-P.y)/TILT)>160||o._mhw===MHW.id)return false;o._mhw=MHW.id;
 if(MHW.n++===0)hwPlay(o.x,o.y,hwKey(MHW.w),MHW.ch?1:.8,MHW.ch?.76:1);return !MHW.ch}
(function(){const W=(f,tag)=>function(){const o=HWS;HWS=typeof tag==='function'?tag.apply(this,arguments):tag;try{return f.apply(this,arguments)}finally{HWS=o}};
 if(typeof updB0==='function')updB0=W(updB0,'bk');
 if(typeof updBX==='function')updBX=W(updBX,'gsk');
 updF=W(updF,(dt,F)=>{if(F._isk===undefined){const t=TR.find(t=>t.o===F);if(t)F._isk=t.k==='bone'}return F._isk?'sk':HWS});
 const h0=hurt;hurt=function(){const a=P.hp,r=h0.apply(this,arguments);if(P.hp<a&&HWS){if(HWS==='sk')hwPlay(P.x,P.y,['sw1','sw2'],.85);else if((HWS==='bk'||HWS==='gsk')&&performance.now()-HWT>450)hwPlay(P.x,P.y,HWS==='bk'?'bkh':'gsk',.9)}return r}})();
