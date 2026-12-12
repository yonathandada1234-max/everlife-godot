import sys,re
D='/home/claude/cls/'
def rd(f):return open(D+f,encoding='utf8').read()
JS='\n'+'\n'.join(rd(f) for f in ['cls_core.js','cls_play.js','cls_draw.js','cls_icons.js','cls_ui.js','rk2.js','edges.js','lock.js','puddle.js','feid.js','ench.js','ench_ui.js','renew.js','inv.js','bossrev.js','attr.js','energy.js','bighit.js','sfx.js','intro.js','homebg.js'])+'\n'
CSS=rd('cls.css')
HTML='<style id="clsCss">'+CSS+'</style>\n<div id="crys" class="cover" hidden><div class="crp"><div class="crh"><button class="crbk" id="crBk" aria-label="Back" hidden>‹</button><h2 id="crT">The Crystal</h2><button class="x" id="crX" aria-label="Close">✕</button></div><div class="crb" id="crB"></div></div></div>\n<div id="ench" class="cover" hidden><div class="crp"><div class="crh"><h2>Enchantment Table</h2><div class="entabs"><button class="entab" data-t="en">Enchant</button><button class="entab" data-t="up">Upgrade</button></div><button class="x" id="enX" aria-label="Close">✕</button></div><div class="crb" id="enB"></div></div></div>\n'
WIRE="$('tabCls').onclick=()=>setTab('cls');$('tabSt').onclick=()=>setTab('st');$('enX').onclick=closeEnch;document.querySelectorAll('#ench .entab').forEach(b=>b.onclick=()=>{ENC.tab=b.dataset.t;ENC.msg='';encRender()});$('crX').onclick=closeCrystal;$('crBk').onclick=()=>{CRY.v=CRY.v==='ab'?'cls':'main';crRender()};\n"
P=[
("<h1>Everlife</h1>","<img id=\"hlogo\" src=\"__LOGO_SRC__\" alt=\"Everlife\" draggable=\"false\">",1),
("if(SCR!=='play'){drawMenu(n);","if(SCR!=='play'){if(!(SCR==='home'&&HMV.on))drawMenu(n);",1),
("const duck=(paused&&SCR==='play')?.55:1","const duck=window.INTRO?0:(paused&&SCR==='play')?.55:1",1),
("duck=(paused&&SCR==='play')?.55:1;mDuck=duck","duck=window.INTRO?0:(paused&&SCR==='play')?.55:1;mDuck=duck",1),
("c.width=FW;c.height=FH;const x=c.getContext('2d');","c.width=Math.round(FW*.6);c.height=Math.round(FH*.6);const x=c.getContext('2d');x.scale(.6,.6);",1),
("g.drawImage(frostFC(),FX0,0)","g.drawImage(frostFC(),FX0,0,FW,FH)",1),
("const FXS={\n","const FXS={\n  hsx(x,y,o){const p=pos(x,y);if(p.v<.03)return;let k=o.k;if(Array.isArray(k))k=k[Math.floor(R()*k.length)];sp(k,Math.min(1,p.v*(o.v||.8)),(o.r||1)*(.95+R()*.1),p.p)},\n",1),
("SND.play('swing',0,0,GEAR.weapon||'fists');","SND.play('swing',0,0,GEAR.weapon||'fists');MHW={t:performance.now(),w:GEAR.weapon||'fists',ch:CHM>1.05,id:Math.random(),n:0};",1),
("hsmash(x,y,k){const p=pos(x,y);","hsmash(x,y,k){if(window.HWS==='bk'||window.HWS==='gsk'){FXS.hsx(x,y,{k:HWS==='bk'?'bkh':'gsk',v:1});window.HWT=performance.now();return}const p=pos(x,y);",1),
("function impact(t,n0,dx,dy){SND.play(","function impact(t,n0,dx,dy){if(!hwImp(t))SND.play(",1),
("if(hit){dead=true;const n=PD();","if(hit){dead=true;const n=PD();if(q.k==='arrow')SND.play('hsx',hit.x,hit.y,{k:'arw',v:.85});",1),
("hurt(a.ax,a.ay,14,a.n||1)","SND.play('hsx',P.x,P.y,{k:'arw',v:.8});hurt(a.ax,a.ay,14,a.n||1)",1),
("o.st='breath';o.t=.55;o.did=false;SND.play('icex',o.x,o.y)","o.st='breath';o.t=.55;o.did=false;SND.play('hsx',o.x,o.y,{k:'yice',v:.95})",1),
("B.st='slamhit';B.t=.35;SND.play('hsmash',B.sx,B.sy,true);","B.st='slamhit';B.t=.35;SND.play('hsmash',B.sx,B.sy,true);SHK=Math.max(SHK,6);bigDust(B.sx,B.sy,.9);",2),
("o.st='ss';o.t=.24;o.h=false;SND.play('ysw',o.x,o.y);SND.play('fire',o.x,o.y)","o.st='ss';o.t=.24;o.h=false;SND.play('ysw',o.x,o.y);SND.play('fire',o.x,o.y);SHK=Math.max(SHK,6)",1),
("o.st='thr';o.t=.17;o.len=0;o.h=false;SND.play('hthrow',o.x,o.y);SND.play('fire',o.x,o.y)","o.st='thr';o.t=.17;o.len=0;o.h=false;SND.play('hthrow',o.x,o.y);SND.play('fire',o.x,o.y);SHK=Math.max(SHK,5)",1),
("BOLTS.push({k:'bolt',x:q.x,y:q.y,life:.32,l0:.32});","BOLTS.push({k:'bolt',x:q.x,y:q.y,life:.32,l0:.32});SHK=Math.max(SHK,6);bigDust(q.x,q.y,.8);",1),
("P.hp=Math.max(0,P.hp-Math.max(1,n*20-DEFT()));","{const _bd=Math.max(1,n*20-DEFT());P.hp=Math.max(0,P.hp-_bd);if(_bd>=40)bigHurt(_bd)}",1),
("memSave=d;try{localStorage.setItem(SK,JSON.stringify(d))}catch(e){}}","if(EDIT){edSave(d);return}memSave=d;try{localStorage.setItem(SK,JSON.stringify(d))}catch(e){}}",1),
("Editor mode \u00b7 points are free \u00b7 nothing is saved","Editor mode \u00b7 points are free \u00b7 saved apart from your game",1),
("else if(!ed)clearSave();","else if(!ed)clearSave();else edClear();",1),
("'<span>Health <b>'+Math.ceil(Math.max(0,P.hp))+'/'+HPMAX()+'</b></span>","'<span>Health <b>'+Math.ceil(Math.max(0,P.hp))+'/'+HPMAX()+'</b></span><span>Mana <b>'+Math.floor(feNow())+'/'+feMax()+'</b></span>",1),
("const S=ABX[id],b=bAb(i),cd=S.cd>0&&S.t<=0,","const S=ABX[id],b=bAb(i),cd=CLSAB[id]?feDark(id):S.cd>0&&S.t<=0,",1),
("else if(cd){g.font='17px","else if(cd&&S.cd>0&&!feMagic(id)){g.font='17px",1),
("g.restore()}}\nfunction drawAegis(){","feBtnCost(id,b);g.restore()}}\nfunction drawAegis(){",1),
("if(ATTR.str<q.req){q.shake=.4;toast('It won\u2019t budge. (Strength '+q.req+')');return}","if(ATTR.str<q.req){if(q.big&&caveSqueeze(q))return;q.shake=.4;toast(q.big&&caveBlk(q)?'It won\u2019t budge. (Strength '+q.req+' \u00b7 or Agility 4 to squeeze past)':'It won\u2019t budge. (Strength '+q.req+')');return}",1),
("drawPushBtn(b,ATTR.str>=q.req)","drawPushBtn(b,ATTR.str>=q.req||(q.big&&caveBlk(q)&&agiReq(4,true)))",1),
("STMAX=()=>3+AV('sta')*.15,","STMAX=()=>3,",1),
("(ATTR[k]/AMAX*100).toFixed(1)+'%\"></i></div></div><button class=\"plus\" data-k","(ATTR[k]/AMAX*100).toFixed(1)+'%\"></i></div><small class=\"atd\">'+(dd||'')+'</small>'+(k==='mag'?'<small class=\"atx\">Max Mana '+feMax()+' · Regen '+feRegen().toFixed(1)+'/s</small>':'')+'</div><button class=\"plus\" data-k",1),
("const ATTRS=[['str','Strength','#e59a8f','<rect x=\"2\" y=\"8\" width=\"4\" height=\"8\" rx=\"1\"/><rect x=\"18\" y=\"8\" width=\"4\" height=\"8\" rx=\"1\"/><rect x=\"6\" y=\"10.5\" width=\"12\" height=\"3\"/>'],\n ['hp','Health','#e88378','<path d=\"M12 21C5 15 2 12 2 8a5 5 0 0 1 10-1 5 5 0 0 1 10 1c0 4-3 7-10 13z\"/>'],\n ['sta','Stamina','#ecc165','<path d=\"M13 2L4 14h7l-1 8 9-12h-7z\"/>'],\n ['spd','Speed','#9fcdbf','<path d=\"M10 3h6v9l6 3v5H8V12z\"/><rect x=\"1\" y=\"9\" width=\"6\" height=\"2\" rx=\"1\"/><rect x=\"2\" y=\"14\" width=\"5\" height=\"2\" rx=\"1\"/>'],\n ['cun','Cunning','#c0a6d8','<path d=\"M3 3l5 5h8l5-5v9a9 9 0 0 1-18 0z\"/><circle cx=\"9\" cy=\"12.5\" r=\"1.5\" fill=\"#efe1b8\"/><circle cx=\"15\" cy=\"12.5\" r=\"1.5\" fill=\"#efe1b8\"/>'],\n ['mag','Magic','#8fd3df','<path d=\"M12 2l6 8-6 12-6-12z\"/><path d=\"M6.6 10h10.8\" stroke=\"#efe1b8\" stroke-width=\"1.5\"/>']];","const ATTRS=[['str','Strength','#e59a8f','<rect x=\"2\" y=\"8\" width=\"4\" height=\"8\" rx=\"1\"/><rect x=\"18\" y=\"8\" width=\"4\" height=\"8\" rx=\"1\"/><rect x=\"6\" y=\"10.5\" width=\"12\" height=\"3\"/>','Increases physical damage and lets you move heavy objects.'],\n ['hp','Health','#e88378','<path d=\"M12 21C5 15 2 12 2 8a5 5 0 0 1 10-1 5 5 0 0 1 10 1c0 4-3 7-10 13z\"/>','Increases your maximum health.'],\n ['mag','Magic','#8fd3df','<path d=\"M12 2l6 8-6 12-6-12z\"/><path d=\"M6.6 10h10.8\" stroke=\"#efe1b8\" stroke-width=\"1.5\"/>','Magic increases magical power, maximum Mana, mana regeneration, and the ability to interact with magical objects.'],\n ['agi','Agility','#9fcdbf','<path d=\"M20 3C11 4 6 9 5 17l-2 4 2 .5L6.5 18C14 17 19 12 20 3z\"/><path d=\"M7.5 15.5l8-8\" stroke=\"#efe1b8\" stroke-width=\"1.4\" fill=\"none\"/>','Agility improves movement speed, attack speed, and the ability to overcome physical obstacles.'],\n ['cun','Cunning','#c0a6d8','<path d=\"M3 3l5 5h8l5-5v9a9 9 0 0 1-18 0z\"/><circle cx=\"9\" cy=\"12.5\" r=\"1.5\" fill=\"#efe1b8\"/><circle cx=\"15\" cy=\"12.5\" r=\"1.5\" fill=\"#efe1b8\"/>','Opens clever new options when you talk to others.']];",1),
("const ATTR={str:0,dex:0,hp:0,sta:0,spd:0,cun:0,int:0,mag:0};","const ATTR={str:0,dex:0,hp:0,agi:0,cun:0,int:0,mag:0};",1),
("MSPD=()=>1+AV('spd')*.01","MSPD=()=>1+AV('agi')*.004,ASPD=()=>1+AV('agi')*.005",1),
("WCD=()=>WIT().cd/MSPD()","WCD=()=>WIT().cd/ASPD()",1),
("spd=it=>fmt(MSPD()/it.cd)+'/s'","spd=it=>fmt(ASPD()/it.cd)+'/s'",1),
("P.dcd-=dt;P.acd-=dt;if(P.stT>0)P.stT-=dt;else P.st=Math.min(STMAX(),P.st+dt/.85*(1+AV('sta')*.02));","P.dcd-=dt;P.acd-=dt;",1),
("if(qDash&&P.dcd<=0&&P.dash<=0&&P.st>=1){P.st-=1;P.stT=.55;P.dash=.17;SND.play('dash');P.dcd=.16;","if(qDash&&P.dash<=0){P.dash=.17;SND.play('dash');P.dcd=0;",1),
("btn(b,'rgba(126,104,160,.94)',P.st<1?1:0)","btn(b,'rgba(126,104,160,.94)',0)",1),
("const sf=Math.max(0,Math.min(1,P.st/STMAX()));bar(30,44,118,10,sf,P.st>=1?'#e7b04c':'#b98b3a',0);","feBar();",1),
("if(ATTR.dex||ATTR.int){PTS+=ATTR.dex+ATTR.int;ATTR.dex=0;ATTR.int=0}","if(ATTR.dex||ATTR.int){PTS+=ATTR.dex+ATTR.int;ATTR.dex=0;ATTR.int=0}if(d.attr&&('sta' in d.attr||'spd' in d.attr)){ATTR.agi=Math.min(AMAX,(ATTR.agi|0)+(d.attr.spd|0));PTS+=d.attr.sta|0}",1),
("ATTRS.map(([k,n,c,ic])=>","ATTRS.map(([k,n,c,ic,dd])=>",1),
('<button class="mb ed" id="bEd">Editor Mode</button>','<button class="mb ed" id="bEd">Editor Mode</button><button class="mb ed" id="bEdC">Editor · Continue</button>',1),
("$('bCont').disabled=!getSave();","$('bCont').disabled=!getSave();$('bEdC').disabled=!(getSave()||getEdSave());",1),
("$('bEd').onclick=()=>startPlay(false,true);","$('bEd').onclick=()=>startPlay(false,true);$('bEdC').onclick=()=>{if(getSave()||getEdSave())startPlay(true,true)};",1),
("{const dl=document.querySelector('.doll'),o=dl.querySelector('.wsl');if(o)o.remove();const w=GEAR.weapon,b=document.createElement('button');b.className='wsl'+(w?' has':'')+((w&&SEL===w)||(!w&&SEL==='fists')?' sel':'');b.setAttribute('aria-label','Weapon');\n  b.innerHTML='<img alt=\"\" src=\"'+icon(w||'fists')+'\"><small>'+(w?'Attack '+wDmg(ITEMS[w]):'Fists')+'</small>';b.onclick=()=>tapItem(w||'fists');dl.appendChild(b)}\n for(const[k,lab]of[['head','Head'],['cape','Scarf'],['shirt','Shirt'],['pants','Pants'],['feet','Boots']]){const id=GEAR[k],b=document.createElement('button');\n  if(id){const it=ITEMS[id];b.className='eqr'+(SEL===id?' sel':'');b.innerHTML='<img alt=\"\" src=\"'+icon(id)+'\"><div><b>'+it.n+'</b><small>'+(it.slot==='weapon'?'Attack '+wDmg(it):'Armor '+it.def)+'</small></div>';b.onclick=()=>tapItem(id)}\n  else{b.className='eqr empty'+(k==='weapon'&&SEL==='fists'||SEL==='empty:'+k?' sel':'');b.innerHTML=(k==='weapon'?'<img alt=\"\" src=\"'+icon('fists')+'\">':k==='feet'?'<i class=\"sl sm bt\">'+ACCSVG.feet+'</i>':'<i class=\"sl sm\"></i>')+'<div><b>'+lab+'</b><small>'+(k==='weapon'?'Fists \u00b7 Attack '+wDmg(FISTS):'Empty')+'</small></div>';b.onclick=()=>tapItem(k==='weapon'?'fists':k==='feet'?'empty:feet':null)}\n  eq.appendChild(b)}\n const ac=document.createElement('div');ac.className='accrow';ac.innerHTML='<span>Accessories</span>';for(const[k,lab]of ACC){if(k==='feet')continue;const id=GEAR[k],b=document.createElement('button');b.className='slb'+(id?' has':'')+((id&&SEL===id)||SEL==='empty:'+k?' sel':'');b.setAttribute('aria-label',lab);b.innerHTML=id?'<img alt=\"\" src=\"'+icon(id)+'\">':ACCSVG[k];b.onclick=()=>tapItem(id||'empty:'+k);ac.appendChild(b)}eq.appendChild(ac);","invSlots(eq);",1),
("let bad=cx<q.r||cy<q.r+20||cx>WW-q.r||cy>WH-q.r||((cx-CV.x)/(158+q.r*.6))**2+((cy-(CV.y-28))/(46+q.r*.25))**2<1||hitPush(cx,cy,q);","let bad=MAP==='forest'?(cx<q.r||cy<q.r+20||cx>WW-q.r||cy>WH-q.r||((cx-CV.x)/(158+q.r*.6))**2+((cy-(CV.y-28))/(46+q.r*.25))**2<1||hitPush(cx,cy,q)):hitPushM(cx,cy,q);",1),
("if(blocked(px,py,true)||Math.abs(px-riverX(py))<RHW+4||Math.hypot(px-AR.x,(py-AR.y)/TILT)<LR+4||hitPush(px,py,q))bad=true}","if(blocked(px,py,true)||(MAP==='forest'?(Math.abs(px-riverX(py))<RHW+4||Math.hypot(px-AR.x,(py-AR.y)/TILT)<LR+4||hitPush(px,py,q)):hitPushM(px,py,q)))bad=true}",1),
("&&!String(SEL).startsWith('empty:'))SEL=null;","&&!String(SEL).startsWith('empty:')&&!(String(SEL).startsWith('fs:')&&FS.own[String(SEL).slice(3)]&&!FS.own[String(SEL).slice(3)].w))SEL=null;",1),
("if(COAL>0){const b=document.createElement('button')","fsTiles(gr);if(COAL>0){const b=document.createElement('button')",1),
("Object.keys(MATDEF).filter(k=>MAT[k]>0).length;for(let i=tot","Object.keys(MATDEF).filter(k=>MAT[k]>0).length+fsBagIds().length;for(let i=tot",1),
("if(SEL==='coal'){det.innerHTML","if(SEL&&String(SEL).startsWith('fs:')){fsDetail(det,String(SEL).slice(3));requestAnimationFrame(drawPreview);return}if(SEL==='coal'){det.innerHTML",1),
("[['You’re welcome.',()=>bearMenu()]]","[['You’re welcome.',()=>FS.tom?bearMenu():fsTomTalk()]]",1),
("I won’t forget it.','tom12']","I won’t forget it.','tom12'],['Well, human... you actually defeated him.','tom13'],['I have something for you.','tom14'],['This stone belonged to an old friend of mine, Mewen. That was many years ago...','tom15'],['I think he’d be happy knowing it’s in your hands now.','tom16']",1),
("if(MAP==='frost')return !fWalk(x,y,fly);","if(MAP==='frost')return !fWalk(x,y,fly)||(!fly&&hitPushM(x,y));",1),
("if(MAP==='reaper')return !rWalk(x,y,fly);","if(MAP==='reaper')return !rWalk(x,y,fly)||(!fly&&hitPushM(x,y));",1),
("for(const q of PUSH)if(q!==ex&&","for(const q of PUSH)if(q!==ex&&!q.m&&",1),
("g.lineTo(24,-10)}g.stroke();","g.lineTo(24,-10)}g.stroke();rnSnow(q);",1),
("if(MAP==='cave')caveMelee(aim)}}}","if(MAP==='cave')caveMelee(aim)}fsSteal()}}",1),
("function updProj(dt){","function updProj(dt){fsSnap();updProj0(dt);fsSteal()}function updProj0(dt){",1),
("AV=k=>ATTR[k]*99/AMAX,","AV=k=>ATTR[k]*99/AMAX*(k==='str'?fsStrM():1),",1),
("h+='</div><p>'+it.d+'</p>';","h+='</div><p>'+it.d+'</p>'+(it.slot==='weapon'?fsWeaponHTML(SEL):'');",1),
("function dropItem(id){","function dropItem(id){if(ITEMS[id]&&ITEMS[id].slot==='weapon')fsUnset(id);",1),
(" if(BOSS.done)ops.push(['Goodbye',closeD]);"," if(BOSS.done&&!FS.tom)ops.unshift(['I defeated the Bone King.',fsTomTalk]);if(BOSS.done)ops.push(['Goodbye',closeD]);",1),
("all.push({y:TB.y,f:drawTable});","all.push({y:TB.y,f:drawTable});all.push({y:ET.y,f:drawET});",1),
("if(chestHit(x,y,r)||bedHit(x,y,r))return false;return true}","if(chestHit(x,y,r)||bedHit(x,y,r)||etHit(x,y,r))return false;return true}",1),
("function nearPush(){if(P.hp<=0)return null;let best=null,bd=1e9;for(const q of PUSH){if(q.t<1)continue;","function nearPush(){if(P.hp<=0)return null;let best=null,bd=1e9;for(const q of PUSH){if(q.t<1||(q.m||'forest')!==MAP)continue;",1),
("if(GATE.open&&!GATE.cd&&P.hp>0&&Math.abs(P.x-GATE.x)<30&&P.y<GATE.y+16)enterTomb()","if(GATE.open&&!GATE.cd&&P.hp>0&&Math.abs(P.x-GATE.x)<30&&P.y<GATE.y+16&&P.y>GATE.y-6)enterTomb()",1),
("if(!TEV.on&&!TOMB.lk&&P.y<LAD.y+22&&Math.abs(P.x-LAD.x)<40&&P.fy<-.3){leaveTomb();return}","if(!TEV.on&&!TOMB.lk&&P.y<LAD.y+46&&Math.abs(P.x-LAD.x)<58&&P.fy<-.15){leaveTomb();return}",1),
("else if(DA.includes(Q2)){hitAlly(Q2,ddx/l,ddy/l,F.dmm||1)}","else if(Q2!==P){if(Q2.hp>0)hitAlly(Q2,ddx/l,ddy/l,F.dmm||1)}",1),
("wDmg=it=>it.dmg+AV(String(it.tag).startsWith('Magic')?'mag':'str')*2,","wDmg=it=>it.dmg+AV(String(it.tag).startsWith('Magic')?'mag':'str')*2+fwInf(it),",1),
("PD=()=>Math.round(wDmg(WIT())*CHM),","PD=()=>Math.round(wDmg(WIT())*CHM*fwEmpM(P)),",1),
("P.dash=.17;SND.play('dash');","P.dash=.17;SND.play('dash');fwPulse();",1),
(" o._icd=dt*k;return o._icd}"," if(o._fwsT>0){o._fwsT-=dt;k*=1-(o._fwsP||0)}o._icd=dt*k;return o._icd}",1),
("pk:PUSH.map(q=>[Math.round(q.x),Math.round(q.y)])","pk:PUSH.map(q=>q._tk?[Math.round(P.x),Math.round(P.y)]:[Math.round(q.x),Math.round(q.y)]),pkm:PUSH.map(q=>q._tk?(MAP==='forest'?0:MAP):(q.m||0))",1),
("if(Array.isArray(d.pk)&&d.pk.length===PUSH.length)PUSH.forEach((q,i)=>{q.x=q.fx=q.tx=+d.pk[i][0]||q.x;q.y=q.fy=q.ty=+d.pk[i][1]||q.y});","if(Array.isArray(d.pk)&&d.pk.length>0){for(let i=PUSH.length-1;i>=0;i--)if(!PUSH[i].hm)PUSH.splice(i,1);d.pk.forEach((a,i)=>{const mm=Array.isArray(d.pkm)&&d.pkm[i]?String(d.pkm[i]):undefined;let q=PUSH[i];if(!q){q=rnStone(+a[0]||0,+a[1]||0,mm);PUSH.push(q)}q.x=q.fx=q.tx=+a[0]||q.x;q.y=q.fy=q.ty=+a[1]||q.y;q.m=mm;q._tk=null})}",1),
("if(!dead)for(const d of DA)if(!dead&&d.hp>0&&Math.hypot(a.x-d.x,(a.y+20-d.y)/TILT)<18){hitAlly(d,a.ax,a.ay,1);dead=true}","if(!dead)for(const d of allyHere())if(!dead&&d.hp>0&&Math.hypot(a.x-d.x,(a.y+20-d.y)/TILT)<18){hitAlly(d,a.ax,a.ay,1);dead=true}",1),
('const ddx=P.x-o.x,ddy=(P.y-o.y)/TILT,dd=Math.hypot(ddx,ddy);if(dd<190&&P.hp>0){let a=Math.abs(Math.atan2(ddy,ddx)-Math.atan2(o.ay,o.ax));a=Math.min(a,6.283-a);if(a<1.25){const h0=P.hp;hurt(ddx/(dd||1),ddy/(dd||1),70,3.2);if(P.hp<h0)rkBurnP(3)}}','allT(()=>{const ddx=P.x-o.x,ddy=(P.y-o.y)/TILT,dd=Math.hypot(ddx,ddy);if(dd<190&&P.hp>0){let a=Math.abs(Math.atan2(ddy,ddx)-Math.atan2(o.ay,o.ax));a=Math.min(a,6.283-a);if(a<1.25){const h0=P.hp;hurt(ddx/(dd||1),ddy/(dd||1),70,3.2);if(P.hp<h0)rkBurnP(3)}}})',1),
('if(!o.h&&P.hp>0){const rx=P.x-o.x,ry=(P.y-o.y)/TILT,tt=rx*o.ax+ry*o.ay,pp=Math.abs(-rx*o.ay+ry*o.ax);if(tt>-10&&tt<o.len+18&&pp<30){o.h=true;const h0=P.hp;hurt(o.ax,o.ay,60,4);if(P.hp<h0)rkBurnP(2)}}','if(!o.h&&P.hp>0){let hh=false;allT(()=>{const rx=P.x-o.x,ry=(P.y-o.y)/TILT,tt=rx*o.ax+ry*o.ay,pp=Math.abs(-rx*o.ay+ry*o.ax);if(tt>-10&&tt<o.len+18&&pp<30){hh=true;const h0=P.hp;hurt(o.ax,o.ay,60,4);if(P.hp<h0)rkBurnP(2)}});if(hh)o.h=true}',1),
('const ddx=P.x-o.x,ddy=(P.y-o.y)/TILT,dd=Math.hypot(ddx,ddy);if(dd<115&&P.hp>0){const h0=P.hp;hurt(ddx/(dd||1),ddy/(dd||1),80,3.6);if(P.hp<h0)rkBurnP(3)}','allT(()=>{const ddx=P.x-o.x,ddy=(P.y-o.y)/TILT,dd=Math.hypot(ddx,ddy);if(dd<115&&P.hp>0){const h0=P.hp;hurt(ddx/(dd||1),ddy/(dd||1),80,3.6);if(P.hp<h0)rkBurnP(3)}})',1),
('if(d<95&&P.hp>0)hurt(dx/d,dy/d,60,1.4)','allT(()=>{const dx=P.x-o.x,dy=(P.y-o.y)/TILT,d=Math.hypot(dx,dy)||1;if(d<95&&P.hp>0)hurt(dx/d,dy/d,60,1.4)})',1),
('const R=last?130:112,ang=last?1.5:1.15,ddx=P.x-o.x,ddy=(P.y-o.y)/TILT,dd=Math.hypot(ddx,ddy);if(dd<R){let a=Math.abs(Math.atan2(ddy,ddx)-Math.atan2(o.ay,o.ax));a=Math.min(a,6.283-a);if(a<ang)hurt(ddx/(dd||1),ddy/(dd||1),last?64:34,last?2.4:(o.k%2?1.9:1.3))}','allT(()=>{const R=last?130:112,ang=last?1.5:1.15,ddx=P.x-o.x,ddy=(P.y-o.y)/TILT,dd=Math.hypot(ddx,ddy);if(dd<R){let a=Math.abs(Math.atan2(ddy,ddx)-Math.atan2(o.ay,o.ax));a=Math.min(a,6.283-a);if(a<ang)hurt(ddx/(dd||1),ddy/(dd||1),last?64:34,last?2.4:(o.k%2?1.9:1.3))}})',1),
("\n  if(dd<38&&!(S0==='tout'?o.h1:o.h2)){if(S0==='tout')o.h1=true;else o.h2=true;hurt(ddx/(dd||1),ddy/(dd||1),44,3)}","\n  {let hh=false;allT(()=>{const ddx=P.x-hx,ddy=(P.y-hy)/TILT,dd=Math.hypot(ddx,ddy);if(dd<38&&!(S0==='tout'?o.h1:o.h2)){hh=true;hurt(ddx/(dd||1),ddy/(dd||1),44,3)}});if(hh){if(S0==='tout')o.h1=true;else o.h2=true}}",1),
('const ddx=P.x-o.x,ddy=(P.y-o.y)/TILT,dd=Math.hypot(ddx,ddy);if(dd<105&&P.hp>0)hurt(ddx/(dd||1),ddy/(dd||1),70,2.8)','allT(()=>{const ddx=P.x-o.x,ddy=(P.y-o.y)/TILT,dd=Math.hypot(ddx,ddy);if(dd<105&&P.hp>0)hurt(ddx/(dd||1),ddy/(dd||1),70,2.8)})',1),
('const ddx=Q.x-B.x,ddy=(Q.y-B.y)/TILT;if(Math.hypot(ddx,ddy)<135){let a=Math.abs(Math.atan2(ddy,ddx)-Math.atan2(B.ay,B.ax));a=Math.min(a,6.283-a);if(a<1.5){const l=Math.hypot(ddx,ddy)||1;bHurt(Q,ddx/l,ddy/l,36,1.5)}}','for(const Q of hitSetT()){const ddx=Q.x-B.x,ddy=(Q.y-B.y)/TILT;if(Math.hypot(ddx,ddy)<135){let a=Math.abs(Math.atan2(ddy,ddx)-Math.atan2(B.ay,B.ax));a=Math.min(a,6.283-a);if(a<1.5){const l=Math.hypot(ddx,ddy)||1;bHurt(Q,ddx/l,ddy/l,36,1.5)}}}',2),
('const ddx=Q.x-B.sx,ddy=(Q.y-B.sy)/TILT;if(Math.hypot(ddx,ddy)<44){const l=Math.hypot(ddx,ddy)||1;bHurt(Q,ddx/l,ddy/l,30,2.5)}','for(const Q of hitSetT()){const ddx=Q.x-B.sx,ddy=(Q.y-B.sy)/TILT;if(Math.hypot(ddx,ddy)<44){const l=Math.hypot(ddx,ddy)||1;bHurt(Q,ddx/l,ddy/l,30,2.5)}}',2),
('if(!B.h1&&Math.hypot(Q.x-B.x,(Q.y-B.y)/TILT)<50){B.h1=true;bHurt(Q,B.ax,B.ay,40,1.6)}','for(const Q of hitSetT()){if(!B.h1&&Math.hypot(Q.x-B.x,(Q.y-B.y)/TILT)<50){B.h1=true;bHurt(Q,B.ax,B.ay,40,1.6)}}',2),
("if(Math.hypot(ddx,ddy)<30&&!(T==='out'?B.h1:B.h2)){if(T==='out')B.h1=true;else B.h2=true;const l=Math.hypot(ddx,ddy)||1;bHurt(Q,ddx/l,ddy/l,26,2.5)}","for(const Q of hitSetT()){const ddx=Q.x-hx,ddy=(Q.y-hy)/TILT;if(Math.hypot(ddx,ddy)<30&&!(T==='out'?B.h1:B.h2)){if(T==='out')B.h1=true;else B.h2=true;const l=Math.hypot(ddx,ddy)||1;bHurt(Q,ddx/l,ddy/l,26,2.5)}}",2),
("\n  if(!o.bh&&o.t<.55&&P.hp>0){const ddx=P.x-o.x,ddy=(P.y-o.y)/TILT,dd=Math.hypot(ddx,ddy);let a=Math.abs(Math.atan2(ddy,ddx)-Math.atan2(o.ay,o.ax));a=Math.min(a,6.283-a);\n   if(dd<300&&a<.5){o.bh=true;if(P.dash<=0&&!(P.inv>0)&&P.frz<=0){P.frz=2.2;P.dash=0;P.atk=0;A.on=false;FAIM.on=false;SND.play('mfreeze');iceShards(P.x,P.y,18);SHK=Math.max(SHK,5)}}}","\n  if(!o.bh&&o.t<.55&&P.hp>0){let hh=false;allT(t=>{const ddx=P.x-o.x,ddy=(P.y-o.y)/TILT,dd=Math.hypot(ddx,ddy);let a=Math.abs(Math.atan2(ddy,ddx)-Math.atan2(o.ay,o.ax));a=Math.min(a,6.283-a);\n   if(dd<300&&a<.5){hh=true;if(t==='A'){hitAlly(BSW,ddx/(dd||1),ddy/(dd||1),1.6)}else if(P.dash<=0&&!(P.inv>0)&&P.frz<=0){P.frz=2.2;P.dash=0;P.atk=0;A.on=false;FAIM.on=false;SND.play('mfreeze');iceShards(P.x,P.y,18);SHK=Math.max(SHK,5)}}});if(hh)o.bh=true}",1),
("SG={grass:.11,snow:.12,path:.09,wood:.1}","SG={grass:.065,snow:.09,path:.07,wood:.08}",1),
("EXPL.push({x:P.x,y:P.y,R:R0,life:.45,water:1});","EXPL.push({x:P.x,y:P.y,R:R0,life:.45,water:1});pudMake(P.x,P.y,R0);",1),
("LIGHTS.push({k:'bolt',paths,life:.26,l0:.26,w:ch?1.7:1});","LIGHTS.push({k:'bolt',paths,life:.26,l0:.26,w:ch?1.7:1});pudZapLine(P.x,P.y,ux0,uy0,R);",1),
("function zap(q){","function zap(q){pudZapQ(q);",1),
("if(MAP==='forest'&&GATE.fire&&inC(GATE.x,GATE.y+30,130))gateQuench();","if(MAP==='forest'&&GATE.fire&&inC(GATE.x,GATE.y+30,130))gateQuench();for(const q of PUD)if(q.m===MAP&&inC(q.x,q.y,q.R*.7))pudFreeze(q);",1),
(" if(P.dash>0){P.dash-=dt;vx=P.fx*560;vy=P.fy*560*TILT}"," if(P.dash>0){P.dash-=dt;vx=P.fx*560;vy=P.fy*560*TILT}if(P.slip>0){P.slip-=dt;vx=P.sv[0];vy=P.sv[1];P.sv[0]*=.96;P.sv[1]*=.96;P.walk+=dt*30}",1),
("bT=()=>({x:W-58,y:H-150,r:28});","bT=()=>talkBtnPos()||({x:W-58,y:H-150,r:28});",1),
("function save(){if(SCR!=='play'||P.hp<=0||EDIT)return;","function save(){if(SCR!=='play')return;if(P.hp<=0&&DS.done)return;",1),
("rs:RESTED,hp:P.hp,","rs:RESTED,hp:P.hp,die:P.hp<=0?1:0,",1),
("if(d.hp>0)P._lhp=","if(d.die)P._die=1;if(d.hp>0)P._lhp=",1),
("if(cont)applySave(getSave());","if(cont){applySave(ed&&getEdSave()||getSave());if(P._die){P._die=0;P.hp=0;P.dead=2;DS.t=DS.T-.4;DS.done=false}}",1),
("P.flash=.5;P.inv=1;P.x+=dx*k;P.y+=dy*k*TILT;","P.flash=.5;P.inv=1;pKnock(dx,dy,k);",1),
(" riverPush(P);if(inHS(P.x,P.y,12))"," if(eBlkM('forest',P.x,P.y)){if(!eBlkM('forest',P.x,py0))P.y=py0;else if(!eBlkM('forest',px0,P.y))P.x=px0;else{P.x=px0;P.y=py0}}riverPush(P);if(inHS(P.x,P.y,12))",1),
("if(qAtk&&P.acd<=0&&P.dash<=0&&P.atk<=0){P.atk=.25;","if(qAtk&&P.acd<=0&&P.dash<=0&&P.atk<=0){lockFace();P.atk=.25;",1),
("if(!P.hitDone&&P.atk<.17){P.hitDone=true;","if(!P.hitDone&&P.atk<.17){lockFace();fsSnap();P.hitDone=true;",1),
("meat:{n:'Raw Meat',eff:8,known:1,d:'Chewy and raw. Restores 8 health. Hunt with fire to get it cooked.'},\n cmeat:{n:'Cooked Meat',eff:25,known:1,d:'Roasted by fire. Restores 25 health.'},","meat:{n:'Raw Meat',eff:30,known:1,d:'Chewy and raw. Restores 30 health. Hunt with fire to get it cooked.'},\n cmeat:{n:'Cooked Meat',eff:40,known:1,d:'Roasted by fire. Restores 40 health.'},\n dmeat:{n:'Raw Venison',eff:40,known:1,d:'A hearty cut of deer meat. Restores 40 health. Hunt with fire to get it cooked.'},\n cdmeat:{n:'Cooked Venison',eff:50,known:1,d:'Deer meat roasted by fire. Restores 50 health.'},",1),
("meat:0,cmeat:0,frostfruit:0}","meat:0,cmeat:0,dmeat:0,cdmeat:0,frostfruit:0}",1),
("else if(id==='meat'||id==='cmeat'){const ck=id==='cmeat';","else if(id==='meat'||id==='cmeat'||id==='dmeat'||id==='cdmeat'){const ck=id==='cmeat'||id==='cdmeat';",1),
("y:a.y+4,id:fire?'cmeat':'meat',t:WT}","y:a.y+4,id:a.k==='deer'?(fire?'cdmeat':'dmeat'):(fire?'cmeat':'meat'),t:WT}",1),
("if(SCR!=='play'||paused)return;const[x,y]=pp(e);if(hit(bP(),x,y)){","if(SCR!=='play'||paused)return;const[x,y]=pp(e);if(lockDown(x,y))return;if(hit(bP(),x,y)){",1),
("['q1','Food 2',()=>bQ(1)]]","['q1','Food 2',()=>bQ(1)],['lock','Lock on',()=>bLk()]]",1),
("if(isAim()){P.fx=A.dx;P.fy=A.dy;if(Math.abs(A.dx)>.2)P.fs=A.dx>0?1:-1}qAtk=true","if(isAim()){P.fx=A.dx;P.fy=A.dy;if(Math.abs(A.dx)>.2)P.fs=A.dx>0?1:-1}else lockFace();qAtk=true",1),
("if(k==='j'||k==='k')qAtk=true;","if(k==='j'||k==='k'){lockFace();qAtk=true}",1),
("berry:{unk:'Strange Berries',n:'Glowberries',eff:20,d:'Sweet and warm. Restores 20 health.'","berry:{unk:'Strange Berries',n:'Glowberries',eff:35,d:'Sweet and warm. Restores 35 health.'",1),
("const n=6;P.hp=Math.max(0,P.hp-n)","const n=RK2&&MAP==='reaper'?7:6;P.hp=Math.max(0,P.hp-n)",1),
(" Object.assign(o,{x:RKB.x,y:RKB.y-RKB.d/2,z:RKB.ht,hp:o.max,_ph:o.max,"," if(!o.max0)o.max0=o.max;o.max=Math.round(o.max0*(RK2?1.15:1));Object.assign(o,{x:RKB.x,y:RKB.y-RKB.d/2,z:RKB.ht,hp:o.max,_ph:o.max,",1),
("function bnTarget(){let best=null,bd=260;for(const o of[...ARS,...SWS]){","function bnTarget(){let best=null,bd=260;for(const o of[...ARS,...SWS,...allyHere()]){",1),
("if(T===P)hurt(ddx/l,ddy/l,32,1.4);else hitAny(T,24,ddx/l,ddy/l,'bn')","if(T===P)hurt(ddx/l,ddy/l,32,1.4);else if(isAlly(T))bnHitAlly(T,ddx/l,ddy/l,1.6,1);else hitAny(T,24,ddx/l,ddy/l,'bn')",1),
("if(T===P)hurt(BN.ax,BN.ay,24,1.3);else hitAny(T,20,BN.ax,BN.ay,'bn')","if(T===P)hurt(BN.ax,BN.ay,24,1.3);else if(isAlly(T))bnHitAlly(T,BN.ax,BN.ay,1.4,0);else hitAny(T,20,BN.ax,BN.ay,'bn')",1),
("function fWalk(x,y,fly){if(x<FX0+16||x>FX0+FW-16||y<16||y>FH-12)return false;","function fWalk(x,y,fly){if(x<FX0+16||x>FX0+FW-16||y<16||y>FH-12)return false;if(!fly&&eBlkM('frost',x,y))return false;",1),
("function rWalk(x,y,fly){if(x<RX0+20||x>RX0+RW-20||y<24||y>RH-14)return false;","function rWalk(x,y,fly){if(x<RX0+20||x>RX0+RW-20||y<24||y>RH-14)return false;if(!fly&&eBlkM('reaper',x,y))return false;",1),
("if(!fly&&gateHit(x,y,6))return true;","if(!fly&&eBlkM('forest',x,y))return true;if(!fly&&gateHit(x,y,6))return true;",1),
("function rkBurnP(s){","function rkBurnP(s){if(BSW&&!BSWH)return;",1),
("function rkTick(dt){updRKFire(dt);updRKBomb(dt);const o=RK;","function rkTick(dt){RKM=RK2?1.15:1;try{updRKFire(dt);updRKBomb(dt);bossSwap(RK,rkTick2,dt)}finally{RKM=1}}\nfunction rkTick2(dt){const o=RK;",1),
("if(dd<b.R&&P.hp>0){const h0=P.hp;hurt(ddx/(dd||1),ddy/(dd||1),64,3);if(P.hp<h0)rkBurnP(3)}","if(dd<b.R&&P.hp>0){const h0=P.hp;hurt(ddx/(dd||1),ddy/(dd||1),64,3);if(P.hp<h0)rkBurnP(3)}for(const a of allyHere()){if(a.hp<=0)continue;const ax=a.x-b.x1,ay=(a.y-b.y1)/TILT,ad=Math.hypot(ax,ay);if(ad<b.R)hitAlly(a,ax/(ad||1),ay/(ad||1),2.4)}",1),
("if(o.boss){updBoss(dt,o);return}","if(o.boss){bossSwap(o,t=>updBoss(t,o),dt);return}",1),
("for(const a of DA)if(a.hp>0&&hitC(a.x,a.y))hitAlly","for(const q of PUD)if(q.m===MAP&&hitC(q.x,q.y))pudFreeze(q);for(const a of allyHere())if(a.hp>0&&hitC(a.x,a.y))hitAlly",1),
("for(const a of DA){const ax=a.x-q.x","for(const a of allyHere()){const ax=a.x-q.x",2),
("for(const a of DA)if(segD(","for(const a of allyHere())if(segD(",1),
("for(const a of DA)if(a.hp>0&&a.m==='cave')MARKS.push","for(const a of allyHere())if(a.hp>0&&a.m==='cave')MARKS.push",1),
("RKDEAD=false;rkReset()","RKDEAD=false;RK2=false;rkReset()",1),
("rk:RKDEAD?1:0,","rk:RKDEAD?1:0,rk2:RK2?1:0,",1),
("RKDEAD=!!d.rk;","RKDEAD=!!d.rk;RK2=!!d.rk2;",1),
("function enterReaper(fromDeath){MAP='reaper';","function enterReaper(fromDeath){if(fromDeath&&RKDEAD){RKDEAD=false;RK2=true;rkReset()}MAP='reaper';",1),
("S0=o.st,rage=o.hp<o.max*.5,sp=rage?.8:1;\n const mv=(ux,uy,v)=>{const nx=o.x+ux*v*dt,ny=o.y+uy*v*dt*TILT;if(rWalk(nx","S0=o.st,rage=o.hp<o.max*.5,sp=(rage?.8:1)*(RK2?.63:1);\n const mv=(ux,uy,v)=>{const nx=o.x+ux*v*dt,ny=o.y+uy*v*dt*TILT;if(rWalk(nx",1),
("mv(dx/d,dy/d,rage?128:105)","mv(dx/d,dy/d,(rage?128:105)*(RK2?1.61:1))",1),
("o.cd=(rage?.35:.6)+Math.random()*.4","o.cd=((rage?.35:.6)+Math.random()*.4)*(RK2?.57:1)",1),
("if(rage&&o.cd<=0&&o.fcd<=0","if(RK2&&rk2Move(o,d,dx,dy,dt))return;if((rage||RK2)&&o.cd<=0&&o.fcd<=0",1),
(" if(S0==='stuck'){o.t-=dt;if(o.t<=0){o.st='move';o.cd=.45}return}"," if(S0==='stuck'){o.t-=dt;if(o.t<=0){o.st='move';o.cd=.45}return}\n if(rk2St(o,S0,dt,dx,dy,d,sp))return;",1),
("o.st='roar';o.t=4.9;","o.st='roar';o.t=RK2?1.8:4.9;",1),
("o.spT=0;try{SND.voice('voRK',['rk01'])}catch(e){}","o.spT=0;try{SND.voice('voRK',[RK2?'rk02':'rk01'])}catch(e){}",1),
("if(o.spT>=0&&o.spT<8){const T=o.spT,two=T>=2.85,","if(o.spT>=0&&o.spT<(RK2?4:8)){const T=o.spT,two=!RK2&&T>=2.85,",1),
(":['I have been waiting for you.']",":RK2?[\"This time, I won't let you escape.\"]:['I have been waiting for you.']",1),
("Math.min(T,2.85-T)","Math.min(T,(RK2?4:2.85)-T)",1),
("function hurt(dx,dy,k,n=1){if(P.inv>0||P.dash>0||P.hp<=0)return;","function hurt(dx,dy,k,n=1){n*=RKM;if(BSW){hitAlly(BSW,dx,dy,n*.9);return}if(P.inv>0||P.dash>0||P.hp<=0)return;{const _s=fwShieldHit(dx,dy,Math.max(1,n*20-DEFT()));if(_s<=0){P.inv=Math.max(P.inv,.25);return}n*=_s}{const _c=clsHurt(dx,dy,k,n);if(_c===true)return;n*=_c}",1),
("if(!t.pl&&o._ph>0&&o.hp<=0){if(!o._byBN","if(!t.pl&&o._ph>0&&o.hp<=0){clsKill(o);if(!o._byBN",1),
("if(t.o._soft){t.o._soft=false;if(t.o.hp>0){nums.push({x:t.o.x+(Math.random()-.5)*14,y:t.o.y,z:22*t.s+40,t:'-'+Math.round(n0),life:.7,col:'#ff9a3c'});for(let i=0;i<6;i++)parts.push({x:t.o.x+(Math.random()-.5)*10*t.s,y:t.o.y,z:14+Math.random()*26*t.s,vx:(Math.random()-.5)*30,vy:(Math.random()-.5)*20,vz:60+Math.random()*90,k:'bone',col:['#ff9a3c','#f6d35c','#e0552f'][i%3]",
 "if(t.o._soft){t.o._soft=false;const pz=t.o._pz;t.o._pz=false;if(t.o.hp>0){nums.push({x:t.o.x+(Math.random()-.5)*14,y:t.o.y,z:22*t.s+40,t:'-'+Math.round(n0),life:.7,col:pz?'#a6e36a':'#ff9a3c'});for(let i=0;i<6;i++)parts.push({x:t.o.x+(Math.random()-.5)*10*t.s,y:t.o.y,z:14+Math.random()*26*t.s,vx:(Math.random()-.5)*30,vy:(Math.random()-.5)*20,vz:60+Math.random()*90,k:'bone',col:(pz?['#a6e36a','#6fbf4a','#c9a0e6']:['#ff9a3c','#f6d35c','#e0552f'])[i%3]",1),
("o._icf=FRN;let k=1;\n if(o.frzT>0){","o._icf=FRN;let k=1;\n if(o.rootT>0){o.rootT-=dt;k=0}else if(o.frzT>0){",1),
("const n=Math.max(1,Math.round(14*NS()*(m||1)));a.hp-=n;","const n=Math.max(1,Math.round(14*NS()*(m||1)*(a.dr||1)));a.hp-=n;",1),
("for(const a of DA){if(a.hp<=0||a.m!==MAP)continue;","for(const a of DA.concat(PLN,FWC)){if(a.hp<=0||a.m!==MAP)continue;",2),
("if(!id||P.hp<=0||dlgOpen||paused||P.frz>0)return;const S=ABX[id];","if(!id||P.hp<=0||dlgOpen||paused||P.frz>0)return;if(CLSAB[id]){clsCast(id);return}const S=ABX[id];",1),
("btn(b,id==='hart'?'rgba(238,214,170,.95)':'rgba(196,232,242,.95)',cd?1:0)","btn(b,CLSAB[id]?'rgba(204,234,166,.95)':id==='hart'?'rgba(238,214,170,.95)':'rgba(196,232,242,.95)',cd?1:0)",1),
("g.strokeStyle=id==='hart'?'#d9954a':'#4aa9d0';","g.strokeStyle=CLSAB[id]?'#5f9a3a':id==='hart'?'#d9954a':'#4aa9d0';",1),
("function icon(id){if(ICN[id])return ICN[id];","function icon(id){const _fm=fsMark(id);if(_fm)return _fm;if(ICN[id])return ICN[id];if(CLSIC[id]){const c=clsIconCanvas(id);ICNC[id]=c;return ICN[id]=c.toDataURL()}",1),
("const it=ITEMS[id];if(!it||!OWN.has(id)||it.slot==='key')return;","const it=ITEMS[id];if(!it||!(OWN.has(id)||clsOwn(id))||it.slot==='key')return;",1),
("&&!OWN.has(SEL)&&!FOOD[SEL]","&&!OWN.has(SEL)&&!clsOwn(SEL)&&!FOOD[SEL]",1),
("if(SEL!=='fists'&&!worn&&it.slot!=='key')h+=' <button class=\"mb\" id=\"dropB\">Drop</button>'","if(SEL!=='fists'&&!worn&&it.slot!=='key'&&!it.cls)h+=' <button class=\"mb\" id=\"dropB\">Drop</button>'",1),
("const d={x:MAP==='cave'?CV.x","const d={cls:clsSave(),fs:fsSave(),rn:rnSave(),x:MAP==='cave'?CV.x",1),
("function applySave(d){if(!d)return;","function applySave(d){if(!d)return;clsLoad(d.cls);fsLoad(d.fs);rnLoad(d.rn);",1),
("GEAR[k]=d.gear&&OWN.has(d.gear[k])?d.gear[k]:null","GEAR[k]=d.gear&&(OWN.has(d.gear[k])||clsOwn(d.gear[k]))?d.gear[k]:null",1),
("function resetWorld(){MAP='forest';","function resetWorld(){clsReset();fsReset();rnReset();MAP='forest';",1),
("nearGR()||nearCH()||nearBed(),bT=","nearGR()||nearCH()||nearCR()||nearET()||nearBed(),bT=",1),
("if(MAP==='home'){if(nearCH()){openChest();return}","if(MAP==='home'){if(nearCR()){openCrystal();return}if(nearET()){openEnch();return}if(nearCH()){openChest();return}",1),
("if(nearCH()){btn(b,'rgba(196,182,240,.96)',0);","if(nearCR()){drawCrBtn(b);return}if(nearET()){drawEtBtn(b);return}if(nearCH()){btn(b,'rgba(196,182,240,.96)',0);",1),
("if(e.key==='Escape'){if(chestOpen)closeChest();","if(e.key==='Escape'){if(CRY.open)closeCrystal();else if(chestOpen)closeChest();",1),
("addEventListener('keydown',e=>{if(SCR!=='play')return;if(!paused&&(e.key==='1'","addEventListener('keydown',e=>{if(SCR!=='play')return;if(CRY.open&&e.key!=='Escape')return;if(!paused&&(e.key==='1'",1),
("trackHits();updFX(dt)","safeUpd(dt);trackHits();updFX(dt)",1),
("all.sort((a,b)=>a.y-b.y).forEach(o=>o.f())","const _n0=all.length;clsDraw(all);edgeList(all);pudList(all);fwList(all);fsList(all);lockList(all);safeList(all,_n0);all.sort((a,b)=>a.y-b.y).forEach(o=>o.f())",1),
("const all=objs.filter(o=>o.x>cam.x-80","const all=objs.filter(o=>!o.awk&&o.x>cam.x-80",1),
("if(o.k==='bush')continue;if(Math.hypot(x-o.x,(y-o.y)/TILT)<o.cr+4)return true","if(o.k==='bush'||o.awk)continue;if(Math.hypot(x-o.x,(y-o.y)/TILT)<o.cr+4)return true",2),
("for(const o of objs){if(o.k==='bush')continue;const dx=P.x-o.x","for(const o of objs){if(o.k==='bush'||o.awk)continue;const dx=P.x-o.x",1),
("for(const o of FT)if(inV(o.x,o.y))all.push({y:o.y,f:()=>drawFTree(o)})","for(const o of FT)if(!o.awk&&inV(o.x,o.y))all.push({y:o.y,f:()=>drawFTree(o)})",1),
("for(const o of FT)if(Math.abs(o.x-x)<34&&","for(const o of FT)if(!o.awk&&Math.abs(o.x-x)<34&&",1),
("function igniteTree(o,quiet){if(!o||(o.k!=='pine'&&o.k!=='round')||o.k0)return;","function igniteTree(o,quiet){if(!o||(o.k!=='pine'&&o.k!=='round')||o.k0||o.awk)return;",1),
("<button class=\"tab\" id=\"tabBooks\">Books</button>","<button class=\"tab\" id=\"tabBooks\">Books</button><button class=\"tab\" id=\"tabCls\" hidden>Class</button><button class=\"tab\" id=\"tabSt\" hidden>Feid Stones</button>",1),
("<div id=\"books\" class=\"books\" hidden></div>","<div id=\"books\" class=\"books\" hidden></div><div id=\"clsTab\" class=\"clsTab\" hidden></div><div id=\"stTab\" class=\"stTab\" hidden></div>",1),
("$('books').hidden=t!=='books';","$('books').hidden=t!=='books';$('clsTab').hidden=t!=='cls';$('tabCls').hidden=!CLS.un.size;$('tabCls').classList.toggle('on',t==='cls');$('stTab').hidden=t!=='st';$('tabSt').hidden=true;",1),
("else if(t==='books')renderBooks();else renderInv()}","else if(t==='books')renderBooks();else if(t==='cls')renderClsTab();else if(t==='st')renderStTab();else renderInv()}",1),
("function drawFrostAimBtn(){if(!FAIM.on)return;","function drawFrostAimBtn(){drawDAimBtn();drawLockBtn();if(!FAIM.on)return;",1),
("function abDown(i,e){const id=i?GEAR.active2:GEAR.active;if(id!=='frostc'){useAbility(i);return}","function abDown(i,e){const id=i?GEAR.active2:GEAR.active;if(AIMAB[id]){daimStart(i,id,e);return}if(id!=='frostc'){useAbility(i);return}",1),
("for(const o of RTR)if(inV(o.x,o.y,160))all.push({y:o.y,f:()=>drawRTree(o)})","for(const o of RTR)if(!o.awk&&inV(o.x,o.y,160))all.push({y:o.y,f:()=>drawRTree(o)})",1),
("for(const o of RTR)if(Math.abs(o.x-x)<30&&","for(const o of RTR)if(!o.awk&&Math.abs(o.x-x)<30&&",1),
("function goHome(){","function goHome(){if(CRY.open){CRY.open=false;$('crys').hidden=true}",1),
]
def build(src,dst):
  s=open(src,encoding='utf8').read()
  k='id="voRK">{"rk01": "'
  if k in s:
    import base64;s=s.replace(k,'id="voRK">{"rk02": "'+base64.b64encode(open('/home/claude/snd/out/rk02.mp3','rb').read()).decode()+'", "rk01": "',1)
  k='id="voTom">{'
  if k in s:
    import base64;add=''.join('"%s": "%s", '%(t,base64.b64encode(open('/home/claude/cls/vo/%s.mp3'%t,'rb').read()).decode()) for t in ['tom13','tom14','tom15','tom16'])
    s=s.replace(k,k+add,1)
  k='id="sfxFx">{'
  if k in s:
    import base64;add=''.join('"%s": "%s", '%(t,base64.b64encode(open('/home/claude/sfx/g_%s.mp3'%f,'rb').read()).decode()) for t,f in [('sw1','sword1'),('sw2','sword2'),('lsw','lsword'),('arw','arrow'),('pun','punch'),('yice','ice'),('ham','hammer'),('bkh','boneking'),('gsk','giant')])
    s=s.replace(k,k+add,1)
  for a,b,n in P:
    c=s.count(a)
    if c!=n: print('PATCH COUNT',c,'!=',n,':',a[:90]);sys.exit(1)
    s=s.replace(a,b)
  k='<div id="chest" class="cover" hidden>'
  assert s.count(k)==1;s=s.replace(k,HTML+k)
  i=s.find('<script type="text/plain"');j=s.rfind('\n</script>',0,i)
  assert j>0
  s=s[:j]+JS+WIRE+s[j:]
  import json
  for o,n in []: # hero art from ChatGPT reverted (kept in hero_patch.json)
   for _ in json.load(open('/home/claude/cls/hero_patch.json',encoding='utf8')):
    assert s.count(o)==1,('HERO PATCH',o[:80]);s=s.replace(o,n)
  POST=[("const sc=Math.min(w/44,h/86);x.translate(w/2,h*.88);x.scale(sc,sc);","const sc=Math.min(w/90,h/(GEAR.head?120:104));x.save();x.font='600 '+Math.round(Math.max(14,Math.min(w*.11,h*.075)))+'px \"Patrick Hand\",system-ui';x.textAlign='center';x.textBaseline='bottom';x.lineWidth=4;x.lineJoin='round';x.strokeStyle='rgba(243,232,198,.95)';x.fillStyle='#2e2418';const ny=Math.max(Math.max(14,Math.min(w*.11,h*.075))+4,h*.84-(GEAR.head?78:62)*sc);x.strokeText('Stuph',w/2,ny);x.fillText('Stuph',w/2,ny);x.restore();x.translate(w/2,h*.84);x.scale(sc,sc);")]
  for o,n in POST:
    assert s.count(o)==1,('POST',o[:80]);s=s.replace(o,n)
  for o,n in []: # punch/bag patch reverted (kept in user_patch2.json)
   for _ in json.load(open('/home/claude/cls/user_patch2.json',encoding='utf8')):
    assert s.count(o)==1,('USER PATCH 2',o[:80]);s=s.replace(o,n)
  import base64
  s=s.replace('__INTRO_SRC__','intro.mp4' if '/pub/' in dst else 'data:video/mp4;base64,'+base64.b64encode(open('/home/claude/pub/intro.mp4','rb').read()).decode())
  pub='/pub/' in dst
  s=s.replace('__LOGO_SRC__','logo.webp' if pub else 'data:image/webp;base64,'+base64.b64encode(open('/home/claude/pub/logo.webp','rb').read()).decode())
  s=s.replace('__HOME_SRC__','home.mp4' if pub else 'data:video/mp4;base64,'+base64.b64encode(open('/home/claude/pub/home.mp4','rb').read()).decode())
  s=s.replace('__HOME_POSTER__','home.jpg' if pub else 'data:image/jpeg;base64,'+base64.b64encode(open('/home/claude/pub/home.jpg','rb').read()).decode())
  open(dst,'w',encoding='utf8').write(s);print('built',dst,len(s))
build('/home/claude/game_v125_backup.html','/home/claude/work/game_v2.html')
build('/home/claude/pub_v125_backup.html','/home/claude/pub/index.html')
