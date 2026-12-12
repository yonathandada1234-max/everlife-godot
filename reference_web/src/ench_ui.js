// ---- Enchantment Table window: Enchant / Upgrade
const ENC={open:false,tab:'en',w:null,s:null,msg:''};
function openEnch(){dlgOpen=false;dlg.hidden=true;paused=true;ENC.open=true;joy.on=false;A.on=false;qAtk=qDash=false;$('ench').hidden=false;$('t').style.opacity=0;ENC.msg='';
 const ws=fsWeapons();if(!ws.includes(ENC.w))ENC.w=GEAR.weapon&&ws.includes(GEAR.weapon)?GEAR.weapon:ws[0]||null;const ss=Object.keys(FS.own);if(!ss.includes(ENC.s))ENC.s=ss[0]||null;SND.play('ward');encRender()}
function closeEnch(){if(!ENC.open)return;ENC.open=false;paused=false;$('ench').hidden=true;save()}
function fsWeapons(){return Object.keys(ITEMS).filter(id=>ITEMS[id].slot==='weapon'&&OWN.has(id))}
function encRender(){const B2=$('enB');document.querySelectorAll('#ench .entab').forEach(b=>b.classList.toggle('on',b.dataset.t===ENC.tab));
 const ss=Object.keys(FS.own),ws=fsWeapons();
 if(ENC.tab==='en'){let h='<div class="encol"><h4>Weapons</h4><div class="enlist">';
  if(!ws.length)h+='<p class="dim">You carry no weapons.</p>';
  for(const w of ws){const s=fsIn(w);h+='<button class="enit'+(ENC.w===w?' sel':'')+'" data-w="'+w+'"><img alt="" src="'+icon(w)+'"><span><b>'+ITEMS[w].n+'</b><small>'+(s?FSDEF[s].n+' · '+FSRN[FS.own[s].r-1]:'Empty socket')+'</small></span></button>'}
  h+='</div></div><div class="enmid">';
  const w=ENC.w,s=ENC.s,cur=w?fsIn(w):null;
  if(w){h+='<div class="enpair"><div class="enw"><img alt="" src="'+icon(w)+'"><b>'+ITEMS[w].n+'</b></div><div class="enlink">✦</div><div class="ens'+(s?'':' empty')+'">'+(s?'<img alt="" src="'+fsIcon(s)+'"><b>'+FSDEF[s].n+'</b><small>Rank '+FSRN[FS.own[s].r-1]+'</small>':'<i></i><b>No stone</b>')+'</div></div>';
   if(s)h+='<div class="eneff"><b>'+FSDEF[s].effN+'</b><span>'+fsEffTxt(s,FS.own[s].r)+'</span>'+(FSDEF[s].eff==='str'?'<small>While this weapon is in your hand.</small>':'<small>Of the damage this weapon deals.</small>')+'</div>';
   const where=s?FS.own[s].w:null;
   if(s&&cur===s)h+='<button class="cbt" id="enRem">Remove Stone</button>';
   else if(s)h+='<button class="cbt pri fs" id="enGo">Enchant Weapon</button>'+(where&&where!==w?'<p class="dim">It will be taken out of '+ITEMS[where].n+'.</p>':'')+(cur?'<p class="dim">'+FSDEF[cur].n+' will return to your bag.</p>':'');
   if(cur&&cur!==s)h+='<button class="cbt" id="enRem">Remove '+FSDEF[cur].n+'</button>'}
  else h+='<p class="dim">Choose a weapon.</p>';
  h+='<p class="enmsg">'+esc(ENC.msg)+'</p></div><div class="encol"><h4>Feid Stones</h4><div class="enlist">';
  if(!ss.length)h+='<p class="dim">You have no Feid Stones yet.</p>';
  for(const id of ss){const S=FS.own[id];h+='<button class="enit'+(ENC.s===id?' sel':'')+'" data-s="'+id+'"><img alt="" src="'+fsIcon(id)+'"><span><b>'+FSDEF[id].n+'</b><small>Rank '+FSRN[S.r-1]+(S.w?' · in '+ITEMS[S.w].n:'')+'</small></span></button>'}
  h+='</div></div>';B2.innerHTML='<div class="engrid">'+h+'</div>';
  B2.querySelectorAll('[data-w]').forEach(b=>b.onclick=()=>{ENC.w=b.dataset.w;ENC.msg='';encRender()});B2.querySelectorAll('[data-s]').forEach(b=>b.onclick=()=>{ENC.s=b.dataset.s;ENC.msg='';encRender()});
  const go=$('enGo');if(go)go.onclick=()=>{fsSet(ENC.w,ENC.s);ENC.msg=FSDEF[ENC.s].n+' is set into '+ITEMS[ENC.w].n+'.';encRender();encFlash()};
  const rm=$('enRem');if(rm)rm.onclick=()=>{const c=fsIn(ENC.w);fsUnset(ENC.w);ENC.msg=(c?FSDEF[c].n:'The stone')+' returns to your bag.';SND.play('pick');encRender()};return}
 // upgrade tab
 let h='<div class="encol"><h4>Feid Stones</h4><div class="enlist">';if(!ss.length)h+='<p class="dim">You have no Feid Stones yet.</p>';
 for(const id of ss){const S=FS.own[id];h+='<button class="enit'+(ENC.s===id?' sel':'')+'" data-s="'+id+'"><img alt="" src="'+fsIcon(id)+'"><span><b>'+FSDEF[id].n+'</b><small>Rank '+FSRN[S.r-1]+(S.w?' · in '+ITEMS[S.w].n:'')+'</small></span></button>'}
 h+='</div></div><div class="enup">';const id=ENC.s;
 if(id){const D=FSDEF[id],S=FS.own[id],mx=S.r>=FSMAX;h+='<div class="enbig"><img alt="" src="'+fsIcon(id)+'"><div><h3>'+D.n+'</h3><div class="enrk">'+FSRN.map((r,i)=>'<i class="'+(i<S.r?'on':'')+'">'+r+'</i>').join('')+'</div><p>'+D.d+'</p></div></div>';
  h+='<div class="encmp"><div><small>Now · Rank '+FSRN[S.r-1]+'</small><b>'+fsEffTxt(id,S.r)+'</b></div><div class="arr">→</div><div><small>'+(mx?'Fully awakened':'Rank '+FSRN[S.r])+'</small><b>'+(mx?'—':fsEffTxt(id,S.r+1))+'</b></div></div>';
  if(!mx){const need=D.cost[S.r],lv=D.lv[S.r],okL=LUZ>=need,okV=LV>=lv;h+='<div class="enreq"><span class="'+(okL?'ok':'no')+'">Luz bones: <b>'+LUZ+' / '+need+'</b></span><span class="'+(okV?'ok':'no')+'">Feid Level: <b>'+LV+' / '+lv+'</b></span></div>';
   h+='<button class="cbt pri fs" id="enUp"'+(okL&&okV?'':' disabled')+'>Upgrade Stone</button>';if(!okL||!okV)h+='<p class="enmiss">'+(!okV?'You need Feid Level '+lv+'.':'')+(!okV&&!okL?' ':'')+(!okL?'You need '+(need-LUZ)+' more Luz bone'+(need-LUZ>1?'s':'')+'.':'')+'</p>'}}
 else h+='<p class="dim">Choose a stone.</p>';
 h+='<p class="enmsg">'+esc(ENC.msg)+'</p></div>';B2.innerHTML='<div class="engrid up">'+h+'</div>';
 B2.querySelectorAll('[data-s]').forEach(b=>b.onclick=()=>{ENC.s=b.dataset.s;ENC.msg='';encRender()});
 const up=$('enUp');if(up)up.onclick=()=>{if(fsUpgrade(ENC.s)){ENC.msg=FSDEF[ENC.s].n+' reaches Rank '+FSRN[FS.own[ENC.s].r-1]+'.';encRender();encFlash()}}}
function encFlash(){const p=document.querySelector('#ench .crp');if(!p)return;p.classList.remove('enfl');void p.offsetWidth;p.classList.add('enfl')}
// ---- Feid Stones tab in the bag (look only; set and upgrade at the table)
function renderStTab(){const box=$('stTab'),ss=Object.keys(FS.own);if(!ss.length){box.innerHTML='<p class="ctnone">No Feid Stones yet.</p>';return}
 let h='<div class="stl">';for(const id of ss){const D=FSDEF[id],S=FS.own[id];h+='<div class="stc"><img alt="" src="'+fsIcon(id)+'"><div><h4>'+D.n+' <small>Rank '+FSRN[S.r-1]+'</small></h4><p>'+D.d+'</p><div class="chips"><span class="chip m">'+D.effN+'</span><span class="chip d">'+fsEffTxt(id,S.r)+'</span><span class="chip">'+(S.w?'Set in '+ITEMS[S.w].n:'Not set in a weapon')+'</span></div></div></div>'}
 box.innerHTML=h+'</div><p class="cthint">Stones are set and upgraded at the Enchantment Table in your cabin.</p>'}
// ---- Feid Stones live in the regular bag as items (only the ones not set in a weapon)
function fsBagIds(){return Object.keys(FS.own).filter(id=>!FS.own[id].w)}
function fsTiles(gr){for(const id of fsBagIds()){const k='fs:'+id,b=document.createElement('button');b.className='tile'+(SEL===k?' sel':'');b.innerHTML='<img alt="'+FSDEF[id].n+'" src="'+fsIcon(id)+'">'+(FS.nw===id?'<span class="dot"></span>':'');b.onclick=()=>{if(FS.nw===id)FS.nw=false;tapItem(k)};gr.appendChild(b)}}
function fsDetail(det,id){const D=FSDEF[id],S=FS.own[id];if(!D||!S){det.innerHTML='';return}
 det.innerHTML='<h4>'+D.n+'</h4><div class="chips"><span class="chip m">Feid Stone · Rank '+FSRN[S.r-1]+'</span><span class="chip d">'+fsEffTxt(id,S.r)+'</span></div><p>'+D.d+'</p><p class="dim" style="opacity:.7">Set it into a weapon or upgrade it at the Enchantment Table in your cabin.</p>'}
