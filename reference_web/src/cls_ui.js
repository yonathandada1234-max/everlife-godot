
// ---- the Crystal (class menu)
const CRY={open:false,v:'main',c:'druid',ab:null,msg:''};
function nearCR(){return MAP==='home'&&P.hp>0&&Math.hypot(P.x-TB.x,(P.y-(TB.y+40))/TILT)<82}
function openCrystal(){dlgOpen=false;dlg.hidden=true;paused=true;CRY.open=true;joy.on=false;A.on=false;qAtk=qDash=false;$('crys').hidden=false;$('t').style.opacity=0;CRY.msg='';
 CRY.v=OWN.has('mbone')&&!CLS.un.has('druid')?'reveal':'main';SND.play('ward');crRender()}
function closeCrystal(){if(!CRY.open)return;CRY.open=false;paused=false;$('crys').hidden=true;save()}
const esc=s=>String(s).replace(/[&<>"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
function pips(r,m){let h='<span class="pips">';for(let i=0;i<m;i++)h+='<i'+(i<r?' class="on"':'')+'></i>';return h+'</span>'}
function crRender(){const B2=$('crB'),T=$('crT'),bk=$('crBk');bk.hidden=CRY.v==='main'||CRY.v==='reveal';$('crys').querySelector('.crp').classList.toggle('wide',CRY.v!=='main'&&CRY.v!=='reveal');
 if(CRY.v==='reveal'){T.textContent='The Crystal';B2.innerHTML='<div class="crrev" id="crRev"><div class="rembs"><img class="remb" alt="" src="'+emblem('druid')+'"><img class="remb" alt="" src="'+emblem('feid')+'"></div><p>The crystal grows warm. Deep inside it, something green begins to stir, and beside it a thread of violet light.</p><p class="dim">It knows Myrel’s Luz Bone.</p><button class="cbt pri" id="crWake">Hold the bone to the crystal</button></div>';
  $('crWake').onclick=()=>{const r=$('crRev');r.classList.add('wake');$('crWake').disabled=true;SND.play('lvl');setTimeout(()=>{clsUnlock('druid');clsUnlock('feid');OWN.delete('mbone');save();toast('Two paths awaken: Druid and Feidweaver');CRY.msg='Choose the path you want to walk first.';CRY.v='main';crRender()},1300)};return}
 if(CRY.v==='main'){T.textContent='The Crystal';let h='<p class="crintro">Every path sleeps inside the crystal. A path wakes when its Luz Bone is brought here.</p><div class="crgrid">';
  CLASSES.forEach((c,i)=>{if(c.id&&CLS.un.has(c.id)){const D=clsD(c.id);h+='<button class="crc on'+(CLS.cur===c.id?' cur':'')+'" data-c="'+c.id+'"><img alt="" src="'+emblem(c.id)+'"><b>'+c.n+'</b><small>Level '+D.lv+(D.pts>0?' · <em>'+D.pts+' point'+(D.pts>1?'s':'')+'</em>':'')+'</small>'+(CLS.cur===c.id?'<span class="tag">Your path</span>':'')+'</button>'}
   else if(c.id)h+='<button class="crc lk" data-l="1"><img alt="" class="sil" src="'+emblem(c.id)+'"><b>???</b><small>Sleeps until a god’s bone wakes it</small><span class="lock"></span></button>';
   else h+='<button class="crc lk" data-l="1"><img alt="" src="'+emblem(c.sil)+'"><b>???</b><small>Not yet awakened</small><span class="lock"></span></button>'});
  h+='</div><p class="crmsg" id="crMsg">'+esc(CRY.msg)+'</p>';if(EDIT)h+='<div class="cred"><span>Editor</span><button class="cbt sm" id="edUn">'+(CLS.un.has('druid')?'Lock paths':'Unlock paths')+'</button></div>';B2.innerHTML=h;
  B2.querySelectorAll('.crc').forEach(b=>b.onclick=()=>{if(b.dataset.c){CRY.c=b.dataset.c;CRY.v='cls';crRender()}else{b.classList.remove('shk');void b.offsetWidth;b.classList.add('shk');CRY.msg='This path is still asleep. Its Luz Bone has not been found.';$('crMsg').textContent=CRY.msg}});
  if(EDIT)$('edUn').onclick=()=>{if(CLS.un.has('druid')){for(const c of['druid','feid']){clsUnequipAll(c);CLS.un.delete(c)}CLS.cur=null}else{clsUnlock('druid');clsUnlock('feid')}crRender()};return}
 const c=CLSBY[CRY.c],D=clsD(c.id);T.textContent=c.n;
 if(CRY.v==='cls'){const nx=CLSCFG.need(D.lv),mx=D.lv>=CLSCFG.maxLv;let h='<div class="crd"><div class="crl"><div class="lvb"><small>Level</small><b>'+D.lv+'</b></div><img class="cemb" alt="" src="'+emblem(c.id)+'"><h3 class="c-'+c.id+(c.n.length>7?' lng':'')+'">'+c.n.toUpperCase()+'</h3><div class="csub">'+c.sub+'</div>'+
   '<div class="xpb"><i style="width:'+(mx?100:Math.min(100,D.xp/nx*100)).toFixed(1)+'%"></i><span>'+(mx?'MAX':Math.floor(D.xp)+' / '+nx+' XP')+'</span></div>'+
   '<div class="ptb'+(D.pts>0?' on':'')+'">Upgrade points: <b>'+D.pts+'</b></div>'+(CLS.cur===c.id?'<div class="tag2">Your path</div>':'<button class="cbt sm" id="crCur">Walk this path</button>')+edTools(c.id)+'</div><div class="crr">';
  for(const ty of['active','passive']){h+='<h4>'+(ty==='active'?'Active Abilities':'Passive Abilities')+'</h4><div class="abrow">';
   for(const id in CLSAB){const A=CLSAB[id];if(A.cls!==c.id||A.ty!==ty)continue;const L=abLearned(id),sp=abSpent(id),tot=A.nodes.reduce((t,q)=>t+q.max,0),av=L?A.nodes.some(q=>canBuy(id,q)):D.pts>0;
    h+='<button class="abt'+(L?'':' nl')+(worn(id)?' eq':'')+'" data-a="'+id+'"><img alt="" src="'+icon(id)+'"><b>'+A.n+'</b><small>'+(L?sp+' / '+tot:'Not learned')+'</small>'+(worn(id)?'<span class="eqm">Equipped</span>':'')+(av?'<span class="up">+</span>':'')+'</button>'}h+='</div>'}
  h+='<p class="crnote">Tap an ability to learn it and spend points on its upgrades. You can equip 2 active and 2 passive abilities.</p></div></div>';B2.innerHTML=h;
  B2.querySelectorAll('.abt').forEach(b=>b.onclick=()=>{CRY.ab=b.dataset.a;CRY.v='ab';crRender()});const cc=$('crCur');if(cc)cc.onclick=()=>{for(const k of['active','active2','passive','passive2'])if(GEAR[k]&&CLSAB[GEAR[k]]&&CLSAB[GEAR[k]].cls!==c.id)GEAR[k]=null;CLS.cur=c.id;save();crRender()};edWire(c.id);return}
 if(CRY.v==='ab'){const id=CRY.ab,A=CLSAB[id],L=abLearned(id),a=A.ty,sl=[GEAR[a],GEAR[a+'2']];T.textContent=A.n;
  let h='<div class="abnav">';for(const t2 of['active','passive']){h+='<span class="abnl">'+(t2==='active'?'Active':'Passive')+'</span>';for(const k in CLSAB){const B3=CLSAB[k];if(B3.cls!==c.id||B3.ty!==t2)continue;h+='<button class="abnb'+(k===id?' cur':'')+(abLearned(k)?'':' nl')+'" data-j="'+k+'" title="'+esc(B3.n)+'"><img alt="" src="'+icon(k)+'"><small>'+esc(B3.n)+'</small></button>'}}h+='</div>';h+='<div class="crab"><div class="abl"><img class="abi" alt="" src="'+icon(id)+'"><h3>'+A.n+'</h3><div class="chips">'+ITEMS[id].chips+'</div><p>'+A.d+'</p>'+(L?'<p class="now"><b>Now:</b> '+abNow(id)+'</p>':'')+'<div class="ptb'+(D.pts>0?' on':'')+'">Upgrade points: <b>'+D.pts+'</b></div>';
  if(!L)h+='<button class="cbt pri" id="abLearn"'+(D.pts>0?'':' disabled')+'>Learn · 1 point</button>'+(D.pts>0?'':'<p class="dim">Earn points by leveling the '+c.n+': defeat enemies and use '+c.n+' abilities.</p>');
  else{h+='<button class="cbt'+(worn(id)?'':' pri')+'" id="abEq">'+(worn(id)?'Remove':'Equip')+'</button>';const nm=x=>x?(ITEMS[x]?ITEMS[x].n:x):'empty';h+='<p class="dim">'+(a==='active'?'Active':'Passive')+' slots: '+esc(nm(sl[0]))+' · '+esc(nm(sl[1]))+(!worn(id)&&sl[0]&&sl[1]?'<br>Equipping replaces '+esc(nm(sl[1]))+'.':'')+'</p>'}
  h+='</div><div class="abtree">';
  for(const t of[1,2,3]){const ns=A.nodes.filter(q=>q.t===t);if(!ns.length)continue;h+='<div class="tier"><div class="tl"><b>'+['','I','II','III'][t]+'</b>'+(CLSTN[t].need?'<small>'+CLSTN[t].need+' points in this ability</small>':'<small>First upgrades</small>')+'</div><div class="tn">';
   for(const q of ns){const st=nodeSt(id,q),r=rk(id,q.id),ok=canBuy(id,q);
    h+='<div class="nd '+st+(ok?' buy':'')+'"><div class="nh"><b>'+q.n+'</b>'+pips(r,q.max)+'</div><p>'+q.d+'</p>'+(q.ex?'<span class="ex">Choose one path</span>':'')+(q.req?'<span class="ex">Needs '+q.req.map(x=>A.nodes.find(z=>z.id===x).n).join(' or ')+'</span>':'')+
     (st==='own'?'<span class="ns">Mastered</span>':st==='ex'?'<span class="ns">Other path chosen</span>':st==='nolearn'?'<span class="ns">Learn the ability first</span>':st==='lock'?'<span class="ns">Locked</span>':'<button class="cbt sm" data-n="'+q.id+'"'+(ok?'':' disabled')+'>Upgrade · 1 point</button>')+'</div>'}h+='</div></div>'}
  h+='</div></div>';B2.innerHTML=h;
  B2.querySelectorAll('.abnb').forEach(b=>b.onclick=()=>{if(b.dataset.j===CRY.ab)return;CRY.ab=b.dataset.j;SND.play('pick');crRender();B2.scrollTop=0});const lb=$('abLearn');if(lb)lb.onclick=()=>{if(learnAb(id)){SND.play('lvl');crRender()}};const eb=$('abEq');if(eb)eb.onclick=()=>{clsEquip(id);crRender()};
  B2.querySelectorAll('.nd button[data-n]').forEach(b=>b.onclick=()=>{const q=A.nodes.find(z=>z.id===b.dataset.n);if(buyNode(id,q)){SND.play('pick');crRender()}})}}
function edTools(c){if(!EDIT)return '';return '<div class="cred col"><span>Editor · saved apart from your game</span><div><button class="cbt sm" data-e="l-1">Lv −1</button><button class="cbt sm" data-e="l1">Lv +1</button><button class="cbt sm" data-e="l10">Lv +10</button></div><div><input id="edLv" type="number" min="1" max="'+CLSCFG.maxLv+'" value="'+clsD(c).lv+'" aria-label="Class level"><button class="cbt sm" data-e="set">Set level</button></div><div><button class="cbt sm" data-e="p1">+1 point</button><button class="cbt sm" data-e="p5">+5 points</button></div><div><button class="cbt sm" data-e="all">Max everything</button><button class="cbt sm" data-e="rst">Reset tree</button></div></div>'}
function edSetLv(c,v){const D=clsD(c);v=Math.max(1,Math.min(CLSCFG.maxLv,v|0));D.pts=Math.max(0,D.pts+(v-D.lv));D.lv=v;D.xp=0}
function edWire(c){if(!EDIT)return;const D=clsD(c);$('crB').querySelectorAll('[data-e]').forEach(b=>b.onclick=()=>{const e=b.dataset.e;
 if(e==='l-1')edSetLv(c,D.lv-1);else if(e==='l1')edSetLv(c,D.lv+1);else if(e==='l10')edSetLv(c,D.lv+10);else if(e==='set')edSetLv(c,+$('edLv').value);else if(e==='p1')D.pts++;else if(e==='p5')D.pts+=5;
 else if(e==='all'){for(const id in CLSAB){const A=CLSAB[id];if(A.cls!==c)continue;D.n[id]=1;for(const q of A.nodes){if(q.ex&&A.nodes.some(o=>o!==q&&o.ex===q.ex&&(D.n[id+'.'+o.id]|0)>0))continue;if(q.req&&!q.req.some(x=>(D.n[id+'.'+x]|0)>0))continue;D.n[id+'.'+q.id]=q.max}}plRecalc()}
 else if(e==='rst'){D.n={};D.pts=D.lv;clsUnequipAll(c);plRecalc()}crRender()})}

function abNow(id){const r=n=>rk(id,n),f=v=>Math.round(v*10)/10;
 if(id==='d_wake'){const t=plBase('tree'),b=plBase('bush');return 'Tree '+t.hp+' health, '+f(t.atk)+' attack · Bush '+b.hp+' health, '+f(b.atk)+' attack · Awake at once: '+plLimit('tree')+' tree'+(plLimit('tree')>1?'s':'')+', '+plLimit('bush')+' bushes'}
 if(id==='d_root')return 'Underground '+(3+r('deep'))+'s · about '+Math.round(35*(1+.1*r('crush'))/3*(3+r('deep')))+' damage'+(r('old')?' + '+(2*r('old'))+'% health/s':'')+' · Holds large enemies '+(2.5+1.5*r('hold'))+'s';
 if(id==='d_spore')return 'Cloud lasts '+(6+2*r('lin'))+'s · '+(3+r('vir'))+' poison/s'+(r('rot')?' + '+(.4*r('rot'))+'% health/s':'')+' · Size +'+(15*r('wide'))+'%';
 if(id==='d_bloom')return (4+2*r('pulse'))+' pulses · heals '+(12+3*r('nect'))+' each · Radius +'+(15*r('rad'))+'%';
 if(id==='d_thorn')return 'Lasts '+(10+3*r('last'))+'s · cuts for '+(8+3*r('spike'))+(r('venom')?' · '+(20*r('venom'))+'% poison':'')+(r('nova')?' · burst '+(20+6*r('nrad')):'');
 if(id==='d_tox')return (20+8*r('ch'))+'% chance · '+(3+2*r('pot'))+' poison/s · '+(4+2*r('dur'))+'s';
 if(id==='d_liv')return 'Your creature takes '+(100-8*r('share'))+'% of each blow'+(r('many')?', split between all of them':'');
 if(id==='d_dec')return 'Rot plant lives '+(8+4*r('life'))+'s · '+(3+2*r('pot'))+' poison/s · Area +'+(20*r('area'))+'%';
 if(id==='d_anc')return '+'+Math.round(gPer()*100)+'% per growth · up to '+(10+3*r('cap'))+' growths';
 if(id==='d_bond')return (6+2*r('pct'))+'% of their damage'+(r('chorus')?' · +1% per extra creature':'');
 const C=FWCFG,p=v=>Math.round(v*100)+'%';
 if(id==='f_clone')return p(C.clone.pct+C.clone.pctR*r('pow'))+' of your strength · lasts '+(C.clone.dur+C.clone.durR*r('dur'))+'s · '+feCostTxt('f_clone');
 if(id==='f_tk')return 'Carry '+fwCap()+' · Stone '+Math.round(C.tk.dmg.stone*(1+C.tk.impR*r('imp'))*fwMag(C.tk.mag))+' · Branch '+Math.round(C.tk.dmg.branch*(1+C.tk.impR*r('imp'))*fwMag(C.tk.mag))+' · Reach '+Math.round(fwReach());
 if(id==='f_shield')return 'Holds '+Math.round(C.shield.hp*(1+C.shield.hpR*r('res')))+' damage · up to '+(C.shield.dur+C.shield.durR*r('sus'))+'s · width +'+(15*r('cov'))+'%';
 if(id==='f_push')return Math.round(C.push.dmg*(1+C.push.dmgR*r('dest'))*fwMag(C.push.mag))+' damage · range '+Math.round(fwPushR())+' · throws '+(r('force')>=3?'small, medium and large':r('force')>=2?'small and medium':'small')+' enemies';
 if(id==='f_hole')return Math.round(C.hole.dps*(1+C.hole.dpsR*r('sing'))*fwMag(C.hole.mag))+' damage/s · lasts '+(C.hole.dur+C.hole.durR*r('pers'))+'s · pulls '+(r('grav')>=3?'small, medium and large':r('grav')>=2?'small and medium':'small')+' enemies';
 if(id==='f_inf')return p(C.inf.pct+C.inf.pctR*r('conv'))+' of Magic'+(r('chg')?' · +'+(C.inf.ch*r('chg')*100).toFixed(1)+'% when charged':'')+' · now +'+f(AV('mag')*2*(C.inf.pct+C.inf.pctR*r('conv')))+' damage';
 if(id==='f_pulse')return Math.round(C.pulse.dmg*(1+C.pulse.dmgR*r('pow'))*fwMag(C.pulse.mag))+' damage · radius '+Math.round(C.pulse.R*(1+C.pulse.RR*r('rad')))+(r('dis')?' · slows '+(5*r('dis'))+'% for 1s':'');
 if(id==='f_abs')return '+'+(C.absorb.s+C.absorb.sR*r('abs'))+' Mana per kill'+(r('ovf')?' · '+(5*r('ovf'))+'% chance for double':'');
 if(id==='f_emp')return '+'+p(C.emp.pctR[r('emp')]||C.emp.pct)+' attack · '+(C.emp.dur+r('per'))+'s · radius '+Math.round(C.emp.R*(1+C.emp.RR*r('inf')));
 if(id==='f_dist'){const d=C.dist.delay-C.dist.delayR*r('foc')-(r('foc')>=3?.25:0);return 'Slows '+p(C.dist.slow+C.dist.slowR*r('dis'))+' · radius '+Math.round(fwDistR())+' · forms after '+d+'s'}
 return ''}
// ---- Class tab in the bag: current class + its learned abilities, equip only
function renderClsTab(){const box=$('clsTab'),c=CLSBY[CLS.cur];if(!c){box.innerHTML='<p class="ctnone">No path chosen yet. Choose one at the Crystal in your cabin.</p>';return}const D=clsD(c.id),nx=CLSCFG.need(D.lv),mx=D.lv>=CLSCFG.maxLv;
 let h='<div class="ctl"><img alt="" src="'+emblem(c.id)+'"><h3>'+c.n+'</h3><div class="ctlv">Level <b>'+D.lv+'</b></div><div class="xpb"><i style="width:'+(mx?100:Math.min(100,D.xp/nx*100)).toFixed(1)+'%"></i><span>'+(mx?'MAX':Math.floor(D.xp)+' / '+nx+' XP')+'</span></div>'+
  '<div class="ctp'+(D.pts>0?' on':'')+'">Upgrade points: <b>'+D.pts+'</b></div><p class="cthint">Learn and upgrade abilities at the Crystal in your cabin.</p></div><div class="ctr">';
 for(const ty of['active','passive']){const L=Object.keys(CLSAB).filter(id=>CLSAB[id].cls===c.id&&CLSAB[id].ty===ty&&abLearned(id)),sl=[GEAR[ty],GEAR[ty+'2']];
  h+='<h4>'+(ty==='active'?'Active':'Passive')+' <small>Equipped '+sl.filter(Boolean).length+' / 2</small></h4><div class="ctrow">';
  if(!L.length)h+='<p class="ctnone">Nothing learned yet.</p>';
  for(const id of L){const w=worn(id);h+='<div role="button" tabindex="0" class="ctab'+(w?' eq':'')+(CTSEL===id?' sel':'')+'" data-a="'+id+'"><img alt="" src="'+icon(id)+'"><div><b>'+CLSAB[id].n+'</b><small>'+abNow(id)+'</small></div><button class="ctb" data-e="'+id+'">'+(w?'Remove':'Equip')+'</button></div>'}h+='</div>';if(CTSEL&&L.includes(CTSEL))h+=ctInfo(CTSEL)}
 box.innerHTML=h+'</div>';box.querySelectorAll('.ctab').forEach(b=>b.onclick=()=>{CTSEL=CTSEL===b.dataset.a?null:b.dataset.a;renderClsTab();const d=box.querySelector('.ctinfo');if(d)d.scrollIntoView({block:'nearest',behavior:'smooth'})});box.querySelectorAll('.ctb').forEach(b=>b.onclick=e=>{e.stopPropagation();clsEquip(b.dataset.e);renderClsTab()})}
var CTSEL=null;
function ctInfo(id){const A=CLSAB[id];let t='';for(const q of A.nodes){const r=rk(id,q.id);if(r>0)t+='<li><b>'+q.n+'</b> '+pips(r,q.max)+'<span>'+q.d+'</span></li>'}
 return '<div class="ctinfo"><div class="cih"><img alt="" src="'+icon(id)+'"><div><b>'+A.n+'</b><div class="chips">'+ITEMS[id].chips+'</div></div></div><p>'+A.d+'</p><p class="now"><b>Now:</b> '+abNow(id)+'</p>'+(t?'<h5>Upgrades</h5><ul>'+t+'</ul>':'<p class="dim">No upgrades yet. Spend points at the Crystal in your cabin.</p>')+'</div>'}
