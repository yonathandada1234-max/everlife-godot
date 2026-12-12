// ======== FEID ENCHANTMENT: Feid Stones set into weapons at the Enchantment Table in the cabin.
// To add a stone: add an entry to FSDEF (effect type + values per rank + costs + Feid Level per rank) and a drawing in FSART.
const FSDEF={
 mewen:{n:'Mewen’s Stone',d:'A weathered stone once owned by Mewen. Despite its age, a faint warmth still lingers within its carving.',col:'#f0a83a',glow:'240,168,58',eff:'str',effN:'Strength Enchantment',
  val:[.05,.08,.11,.15,.20],lv:[0,5,10,15,20],cost:[0,30,75,150,300],src:'Tom'},
 life:{n:'Stone of Life',d:'A small, worn stone found beneath an old tree. A quiet pulse of life can still be felt within it.',col:'#b3242c',glow:'214,40,52',eff:'steal',effN:'Lifesteal Enchantment',
  val:[.02,.03,.04,.05,.07],lv:[0,5,10,15,20],cost:[0,30,75,150,300],src:'Granny’s tree'}};
const FSMAX=5,FSRN=['I','II','III','IV','V'];
const FS={own:{},tom:false,life:false,acc:0};
const fsHas=id=>!!FS.own[id];
function fsVal(id,r){const D=FSDEF[id];return D.val[Math.max(0,Math.min(FSMAX,r)-1)]}
function fsEffTxt(id,r){const v=Math.round(fsVal(id,r)*100);return FSDEF[id].eff==='str'?'+'+v+'% Strength':v+'% Lifesteal'}
function fsIn(w){for(const id in FS.own)if(FS.own[id].w===w)return id;return null}      // stone set in weapon w
function fsCur(){const w=GEAR.weapon;return w?fsIn(w):null}                              // stone in the weapon in hand
function fsStrM(){const s=fsCur();return s&&FSDEF[s].eff==='str'?1+fsVal(s,FS.own[s].r):1}
function fsStealP(){const s=fsCur();return s&&FSDEF[s].eff==='steal'?fsVal(s,FS.own[s].r):0}
function fsGive(id){if(FS.own[id])return;FS.own[id]={r:1,w:null};ICN_FS={};SND.play('pick');FS.nw=id;toast('Obtained: '+FSDEF[id].n);save()}
function fsSet(w,id){if(!FS.own[id]||!OWN.has(w))return;const old=fsIn(w);if(old)FS.own[old].w=null;FS.own[id].w=w;SND.play('ward');fsMarkReset();save()}
function fsUnset(w){const s=fsIn(w);if(s){FS.own[s].w=null;fsMarkReset();save()}}
function fsUpgrade(id){const S=FS.own[id];if(!S||S.r>=FSMAX)return false;const D=FSDEF[id],need=D.cost[S.r],lv=D.lv[S.r];if(LUZ<need||LV<lv)return false;LUZ-=need;S.r++;ICN_FS={};fsMarkReset();SND.play('lvl');save();return true}
function fsSave(){const o={};for(const id in FS.own)o[id]=[FS.own[id].r,FS.own[id].w||0];return{o,t:FS.tom?1:0,l:FS.life?1:0}}
function fsLoad(d){fsReset();if(!d||typeof d!=='object')return;FS.tom=!!d.t;FS.life=!!d.l;const used=new Set();
 if(d.o)for(const id in d.o){if(!FSDEF[id])continue;const a=d.o[id]||[];let w=a[1]||null;if(w&&(!ITEMS[w]||ITEMS[w].slot!=='weapon'||used.has(w)))w=null;if(w)used.add(w);FS.own[id]={r:Math.max(1,Math.min(FSMAX,a[0]|0||1)),w}}}
function fsReset(){for(const k in FS.own)delete FS.own[k];FS.tom=false;FS.life=false;FS.acc=0;ICN_FS={}}
// ---- lifesteal: compare enemy health right before and after a weapon blow / weapon projectile step
let FSS=null;
function fsFoes(){let L=[];try{L=burnTargets()}catch(e){}L=L.filter(o=>o&&!ANIM.includes(o)&&(o!==BN||BN.hostile));if(typeof RK!=='undefined'&&MAP==='reaper')L.push(RK);if(typeof WZ!=='undefined'&&!L.includes(WZ))L.push(WZ);return L}
function fsSnap(){if(!fsStealP()||P.hp<=0){FSS=null;return}FSS=new Map();for(const o of fsFoes())if(o.hp>0)FSS.set(o,o.hp)}
function fsSteal(){if(!FSS)return;const p=fsStealP();let src=null,best=0,tot=0;for(const[o,h0]of FSS){const d=h0-Math.max(0,o.hp);if(d>0){tot+=d;if(d>best){best=d;src=o}}}FSS=null;if(!tot||!p||P.hp<=0)return;
 FS.acc+=tot*p;const n=Math.floor(FS.acc);if(n>=1){FS.acc-=n;const h=Math.min(n,HPMAX()-P.hp);if(h>0){P.hp+=h;P._ph=P.hp;nums.push({x:P.x+(Math.random()-.5)*10,y:P.y,z:70,t:'+'+h,life:.9,col:'#7fe05a'})}}
 if(src)for(let k=0;k<6;k++){const dx=P.x-src.x,dy=P.y-src.y;parts.push({x:src.x+(Math.random()-.5)*14,y:src.y,z:26+Math.random()*16,vx:dx*1.9+(Math.random()-.5)*40,vy:dy*1.9+(Math.random()-.5)*30,vz:30,k:'bone',col:k%2?'#ff4a5a':'#ffb0b8',sz:2,life:.48,land:0,rot:0})}}
// ---- stone art: two different natural stones, carving glows a little more with each rank
let ICN_FS={};
const FSART={
 mewen(x,r){const pts=[[-30,-6],[-22,-24],[-2,-30],[18,-24],[31,-10],[28,12],[12,26],[-10,28],[-26,16]];x.beginPath();pts.forEach((p,i)=>x[i?'lineTo':'moveTo'](p[0],p[1]));x.closePath();
  const gr=x.createLinearGradient(-20,-30,20,30);gr.addColorStop(0,'#b3afa4');gr.addColorStop(1,'#7f7b71');x.fillStyle=gr;x.fill();x.save();x.clip();
  x.fillStyle='rgba(60,55,48,.25)';for(let i=0;i<26;i++){x.beginPath();x.arc(Math.sin(i*12.9)*26,Math.cos(i*7.3)*24,1+((i*3)%3)*.6,0,7);x.fill()}
  x.fillStyle='rgba(255,255,255,.22)';x.beginPath();x.ellipse(-12,-16,13,6,-.5,0,7);x.fill();x.fillStyle='rgba(40,36,30,.25)';x.beginPath();x.ellipse(10,18,18,7,-.3,0,7);x.fill();x.restore();
  x.strokeStyle=INK;x.lineWidth=4.5;x.stroke();
  const carve=()=>{x.beginPath();x.moveTo(-14,10);x.lineTo(-4,-16);x.lineTo(6,6);x.lineTo(16,-12);x.moveTo(-10,-2);x.lineTo(12,-2);x.moveTo(-2,14);x.arc(-2,14,4,0,7)};
  x.save();x.shadowColor='rgba(240,168,58,'+(.35+.13*r)+')';x.shadowBlur=4+r*3;carve();x.strokeStyle='#5a3a12';x.lineWidth=4.2;x.stroke();carve();x.strokeStyle='#f0a83a';x.lineWidth=2.2;x.stroke();x.restore()},
 life(x,r){x.beginPath();x.ellipse(0,0,27,24,.25,0,7);const gr=x.createRadialGradient(-8,-10,4,0,0,30);gr.addColorStop(0,'#a8957f');gr.addColorStop(1,'#6e5f52');x.fillStyle=gr;x.fill();x.save();x.clip();
  x.strokeStyle='rgba(60,45,35,.25)';x.lineWidth=1.4;for(let i=0;i<5;i++){x.beginPath();x.arc(4,6,8+i*6,3.6,5.2);x.stroke()}x.fillStyle='rgba(255,255,255,.2)';x.beginPath();x.ellipse(-10,-12,10,5,-.6,0,7);x.fill();x.restore();
  x.strokeStyle=INK;x.lineWidth=4.5;x.beginPath();x.ellipse(0,0,27,24,.25,0,7);x.stroke();
  const carve=()=>{x.beginPath();x.moveTo(0,16);x.lineTo(0,-14);x.moveTo(0,2);x.quadraticCurveTo(-8,-2,-12,-10);x.moveTo(0,-4);x.quadraticCurveTo(8,-8,12,-14);x.moveTo(-10,16);x.quadraticCurveTo(0,10,10,16);x.moveTo(-5,-17);x.arc(0,-17,5,Math.PI,0)};
  x.save();x.shadowColor='rgba(214,40,52,'+(.35+.13*r)+')';x.shadowBlur=4+r*3.2;carve();x.strokeStyle='#3a0c10';x.lineWidth=4.2;x.stroke();carve();x.strokeStyle='#d8323e';x.lineWidth=2.2;x.stroke();x.restore()}};
function fsCanvas(id,r){const k=id+r;if(ICN_FS[k])return ICN_FS[k];const c=document.createElement('canvas');c.width=c.height=96;const x=c.getContext('2d');x.lineJoin='round';x.lineCap='round';x.translate(48,50);
 const gl=x.createRadialGradient(0,0,8,0,0,46);gl.addColorStop(0,'rgba('+FSDEF[id].glow+','+(.08+.05*r)+')');gl.addColorStop(1,'rgba('+FSDEF[id].glow+',0)');x.fillStyle=gl;x.fillRect(-48,-50,96,96);
 x.fillStyle='rgba(46,36,24,.25)';x.beginPath();x.ellipse(3,30,26,6,0,0,7);x.fill();FSART[id](x,r);return ICN_FS[k]=c}
function fsIcon(id,r){return fsCanvas(id,r||(FS.own[id]?FS.own[id].r:1)).toDataURL()}
// weapon icons get a small mark in the colour of the stone's carving
let FSG=false;const FSMK={};
function fsMark(id){if(FSG||!ITEMS[id]||ITEMS[id].slot!=='weapon')return null;const s=fsIn(id);if(!s)return null;const k=id+'|'+s;if(FSMK[k])return FSMK[k];
 FSG=true;try{icon(id)}finally{FSG=false}const b=ICNC[id];if(!b)return null;const c=document.createElement('canvas');c.width=c.height=96;const x=c.getContext('2d');x.drawImage(b,0,0);
 x.beginPath();x.arc(78,78,13,0,7);x.fillStyle=INK;x.fill();x.beginPath();x.arc(78,78,9.5,0,7);x.fillStyle='#8f8a7f';x.fill();x.strokeStyle=FSDEF[s].col;x.lineWidth=3;x.beginPath();x.moveTo(73,82);x.lineTo(78,72);x.lineTo(83,82);x.stroke();
 return FSMK[k]=c.toDataURL()}
function fsMarkReset(){for(const k in FSMK)delete FSMK[k];try{renderInv()}catch(e){}}
function fsWeaponHTML(w){const s=fsIn(w);if(!s)return '';const S=FS.own[s];return '<div class="fswd"><img alt="" src="'+fsIcon(s)+'"><div><b>'+FSDEF[s].n+' · Rank '+FSRN[S.r-1]+'</b><small>'+FSDEF[s].effN+': '+fsEffTxt(s,S.r)+'</small></div></div>'}
// ---- the Enchantment Table in the cabin
const ET={x:HX0+540,y:388};
const nearET=()=>MAP==='home'&&P.hp>0&&Math.hypot(P.x-ET.x,(P.y-(ET.y+30))/TILT)<78;
function etHit(x,y,r){return Math.abs(x-ET.x)<56+r*.4&&y>ET.y-34-r*.3&&y<ET.y+8+r*.4}
function drawET(){const t=performance.now()/1000;g.save();g.translate(ET.x,ET.y);
 g.fillStyle='rgba(46,36,24,.28)';g.beginPath();g.ellipse(0,6,66,14,0,0,7);g.fill();
 // stone legs
 for(const s of[-1,1]){poly([[s*44-10,4],[s*44-12,-26],[s*44+12,-26],[s*44+10,4]],'#8f8a7f');g.strokeStyle='rgba(46,36,24,.35)';g.lineWidth=1.4;g.beginPath();g.moveTo(s*44-8,-12);g.lineTo(s*44+8,-14);g.stroke()}
 // old wooden top
 poly([[-60,-26],[-56,-44],[56,-44],[60,-26]],'#7a5638');poly([[-56,-44],[-48,-54],[48,-54],[56,-44]],'#9a7048');
 g.strokeStyle='rgba(46,36,24,.4)';g.lineWidth=1.3;for(const yy of[-48,-38,-31]){g.beginPath();g.moveTo(-52,yy);g.lineTo(52,yy);g.stroke()}
 // carvings that glow with Feid
 const k=.55+.25*Math.sin(t*2);g.strokeStyle='rgba(176,150,255,'+k.toFixed(2)+')';g.lineWidth=2;g.beginPath();g.moveTo(-30,-35);g.lineTo(-22,-30);g.lineTo(-14,-35);g.moveTo(14,-35);g.lineTo(22,-30);g.lineTo(30,-35);g.moveTo(-4,-31);g.arc(0,-33,4,0,7);g.stroke();
 // a stone bowl and a few small stones on top
 poly([[-14,-54],[-10,-62],[10,-62],[14,-54]],'#a39d90');g.fillStyle='rgba(155,124,240,.5)';g.beginPath();g.ellipse(0,-61,9,2.5,0,0,7);g.fill();
 const st=[[-38,-56,'#9a968a'],[-28,-58,'#7d6f62'],[30,-57,'#8e8a80'],[40,-55,'#a8957f']];for(const[a,b,c]of st){g.beginPath();g.ellipse(a,b,5,3.6,.3,0,7);g.fillStyle=c;g.fill();g.strokeStyle=INK;g.lineWidth=2;g.stroke()}
 // feid wisps
 g.save();g.globalCompositeOperation='lighter';for(let i=0;i<4;i++){const a=t*1.3+i*1.6,yy=-70-((t*14+i*9)%26);g.fillStyle='rgba(170,150,255,'+(.35*(1-((t*14+i*9)%26)/26)).toFixed(2)+')';g.beginPath();g.arc(Math.sin(a)*8,yy,2.4,0,7);g.fill()}g.restore();
 g.restore()}
function drawEtBtn(b){btn(b,'rgba(206,196,240,.96)',0);g.save();g.translate(b.x,b.y+2);const s=b.r/28;g.scale(s,s);poly([[-14,4],[-10,-6],[10,-6],[14,4]],'#9a7048');g.beginPath();g.ellipse(0,-10,6,4.4,.3,0,7);g.fillStyle='#8f8a7f';g.fill();g.strokeStyle=INK;g.lineWidth=2;g.stroke();g.strokeStyle='#b69cff';g.lineWidth=2;g.beginPath();g.moveTo(-3,-9);g.lineTo(0,-13);g.lineTo(3,-9);g.stroke();g.restore()}
// ---- Stone of Life lies by the old woman's tree once Mitzi is home again (no marker, no message)
const FSL={x:GRX-74,y:GRY+26};
function fsLifeHere(){return MAP==='frost'&&!FS.life&&GR.st>=2}
function fsUpd(dt){if(fsLifeHere()&&P.hp>0&&Math.hypot(P.x-FSL.x,(P.y-FSL.y)/TILT)<28){FS.life=true;fsGive('life')}}
function fsList(all){
 if(fsLifeHere()){const t=performance.now()/1000;all.push({y:FSL.y,f:()=>{g.save();g.translate(FSL.x,FSL.y);g.fillStyle='rgba(46,36,24,.25)';g.beginPath();g.ellipse(0,2,10,3.5,0,0,7);g.fill();
   const c=fsCanvas('life',1);g.drawImage(c,-13,-15,26,26);g.globalCompositeOperation='lighter';g.globalAlpha=.16+.1*Math.sin(t*1.7);g.fillStyle='#d6283a';g.beginPath();g.arc(0,-2,9,0,7);g.fill();g.restore()}})}}
// ---- Tom hands over Mewen's Stone
function fsTomTalk(){say('Well, human... you actually defeated him.',[['…',()=>say('I have something for you.',[['…',()=>say('This stone belonged to an old friend of mine, Mewen. That was many years ago...',[['…',()=>say('I think he’d be happy knowing it’s in your hands now.',[['Thank you, Tom.',()=>{FS.tom=true;fsGive('mewen');closeD()}]])]])]])]])}
