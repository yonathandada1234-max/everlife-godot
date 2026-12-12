
// ======== CLASS SYSTEM: the Crystal, classes, class levels, Druid
// ---- config (balance here)
const CLSCFG={need:l=>Math.round(40*Math.pow(l,1.45)),maxLv:60,killXP:o=>Math.max(4,Math.round((o.xp||(isBoss(o)?120:10))*.8)),abPool:60,abRegen:1};
// ---- Feidweaver balance (all numbers in one place)
const FWCFG={
 clone:{cd:22,dur:15,durR:3,pct:.5,pctR:.1,cdR:.1},
 tk:{cd:5,lift:.25,reach:220,reachR:.2,cap:1,impR:.15,dmg:{stone:52,branch:32,coal:24},spd:560,mag:.008},
 shield:{cd:14,dur:4,durR:1,hp:110,hpR:.25,arc:.8,arcR:.15,rad:46},
 push:{cd:10,range:170,rangeR:.2,arc:.6,dmg:10,dmgR:.2,kb:520,kbR:.25,mag:.008},
 hole:{cd:18,dur:4,durR:1,R:150,RR:.15,dps:12,dpsR:.2,aim:330,mag:.008},
 inf:{pct:.03,pctR:.01,ch:.005},
 pulse:{dmg:8,dmgR:.15,R:72,RR:.15,slow:.05,mag:.006},
 absorb:{s:2,sR:1,ovf:.05},
 emp:{pct:.05,pctR:[0,.07,.09,.12],R:220,RR:.2,dur:4},
 dist:{slow:.15,slowR:.05,R:120,RR:.15,delay:2,delayR:.25}};
// ---- classes. A locked slot only needs {lock:1,sil}. A new class = a new entry + its abilities in CLSAB + a bone item.
const CLASSES=[
 {id:'druid',n:'Druid',bone:'mbone',col:'#8fd06a',sub:'Keeper of the Green',d:'The Druid speaks for the old forest. Trees and bushes wake at their call, roots drag enemies under the earth, and poison spreads wherever they walk.',boneTxt:'Myrel’s Luz Bone'},
 {id:'feid',n:'Feidweaver',bone:'mbone',col:'#9b7cf0',sub:'Weaver of the Feid',d:'Feidweavers manipulate the very essence of existence, bending matter, energy and space to their will.',boneTxt:'Myrel’s Luz Bone'},
 {lock:1,sil:'horn'},{lock:1,sil:'skull'},{lock:1,sil:'wing'},{lock:1,sil:'flame'}];
const CLSBY={};CLASSES.forEach(c=>{if(c.id)CLSBY[c.id]=c});
// ---- abilities. nodes: t=tier (1,2,3), max=ranks, ex=exclusive group (pick one), req=[node ids, any one]
const CLSAB={
 d_wake:{cls:'druid',ty:'active',n:'Nature Awakening',cd:30,
  d:'Strike a nearby tree or bush with living magic. It tears its roots free and fights beside you until it falls. You can keep 1 tree and 2 bushes awake. Waking more replaces the oldest.',
  chips:['Wakes a tree or bush','Trees fight like swordsmen','Bushes hit for a third','Cooldown 30s'],
  nodes:[{id:'pow',t:1,max:3,n:'Heartwood Fury',d:'+10% attack for your creatures.'},
   {id:'hp',t:1,max:3,n:'Ironbark',d:'+15% health for your creatures.'},
   {id:'kin',t:1,max:2,n:'Bramble Kin',d:'Bushes grow fiercer: each rank adds a sixth of a tree’s attack.'},
   {id:'grove',t:2,max:2,n:'Grove Keeper',d:'You can keep 1 more tree and 1 more bush awake.'},
   {id:'slam',t:2,max:1,ex:'beh',n:'Root Slam',d:'Every third blow of a tree shakes the ground and hits every enemy close to it.'},
   {id:'vine',t:2,max:1,ex:'beh',n:'Lashing Vines',d:'Your creatures lash from twice as far, and every hit slows the enemy.'},
   {id:'elder',t:3,max:1,req:['slam','vine'],n:'Elder Bark',d:'Your creatures slowly regrow their health and take 20% less damage.'}]},
 d_root:{cls:'druid',ty:'active',n:'Root Ambush',cd:12,
  d:'Roots burst from the ground under an enemy. Smaller foes are dragged below and crushed for a few seconds, then thrown back up if they survive. Large enemies and bosses can’t be pulled under: the roots hold them in place instead.',
  chips:['Drags a small enemy under · 3s','Holds large enemies · 2.5s','Cooldown 12s'],
  nodes:[{id:'deep',t:1,max:2,n:'Deep Hollow',d:'Enemies stay underground 1 second longer.'},
   {id:'crush',t:1,max:2,n:'Crushing Grip',d:'+10% damage underground.'},
   {id:'hold',t:1,max:2,n:'Binding Roots',d:'Large enemies and bosses are held 1.5 seconds longer.'},
   {id:'web',t:2,max:1,ex:'grab',n:'Root Web',d:'The roots also seize up to 2 more enemies close to the target and hold them still.'},
   {id:'thorn',t:2,max:1,ex:'grab',n:'Thorned Hold',d:'Large enemies and bosses take heavy damage while the roots hold them.'},
   {id:'old',t:2,max:2,n:'Old Growth',d:'Underground, enemies also lose 2% of their full health each second. Stronger against tough enemies.'},
   {id:'maw',t:3,max:1,req:['web','thorn'],n:'Hungry Earth',d:'When an enemy dies underground, the Mana you spent on Root Ambush comes back to you.'}]},
 d_spore:{cls:'druid',ty:'active',n:'Spore Cloud',cd:14,
  d:'Throw a pod that bursts into a cloud of poisonous spores. Enemies inside are poisoned and keep losing health for a while after they leave it.',
  chips:['Poison cloud · 6s','3 poison / s','Cooldown 14s'],
  nodes:[{id:'wide',t:1,max:2,n:'Wide Bloom',d:'+15% cloud size.'},
   {id:'vir',t:1,max:3,n:'Virulence',d:'+1 poison damage each second.'},
   {id:'lin',t:1,max:2,n:'Lingering Haze',d:'The cloud lasts 2 seconds longer.'},
   {id:'burst',t:2,max:1,ex:'spr',n:'Spore Burst',d:'Poisoned enemies burst into spores when they die, poisoning everyone near them.'},
   {id:'choke',t:2,max:1,ex:'spr',n:'Choking Spores',d:'Enemies inside the cloud are slowed.'},
   {id:'rot',t:2,max:2,n:'Deep Rot',d:'Poison also eats 0.4% of the enemy’s full health each second. Far stronger against big enemies.'},
   {id:'drift',t:3,max:1,req:['burst','choke'],n:'Drifting Cloud',d:'The cloud slowly drifts after the nearest enemy.'}]},
 d_bloom:{cls:'druid',ty:'active',n:'Bloom of Life',cd:24,
  d:'A great flower grows out of the ground and pulses with healing light. Every pulse heals you and every creature you awakened that stands near it.',
  chips:['4 healing pulses','Heals 12 each','Heals your creatures','Cooldown 24s'],
  nodes:[{id:'nect',t:1,max:3,n:'Sweet Nectar',d:'+3 healing per pulse.'},
   {id:'pulse',t:1,max:2,n:'Long Bloom',d:'+2 pulses.'},
   {id:'rad',t:1,max:2,n:'Open Petals',d:'+15% healing radius.'},
   {id:'wild',t:2,max:1,ex:'fl',n:'Wild Pollen',d:'Each pulse makes your creatures 8% stronger for 5 seconds. Stacks up to 3 times.'},
   {id:'grace',t:2,max:1,ex:'fl',n:'Morning Dew',d:'Each pulse also washes fire and frost off you.'},
   {id:'sap',t:2,max:2,n:'Rich Sap',d:'Your creatures are healed 30% more.'},
   {id:'twin',t:3,max:1,req:['wild','grace'],n:'Twin Flower',d:'A second, smaller flower grows beside the first.'}]},
 d_thorn:{cls:'druid',ty:'active',n:'Thorn Armor',cd:25,dur:10,
  d:'Thorny vines wrap around your body for 10 seconds. Every enemy that strikes you is cut by the thorns.',
  chips:['Armor · 10s','Cuts attackers for 8','Cooldown 25s'],
  nodes:[{id:'spike',t:1,max:3,n:'Sharper Thorns',d:'+3 thorn damage.'},
   {id:'venom',t:1,max:2,n:'Venom Barbs',d:'Each rank adds a 20% chance to poison an enemy that strikes you.'},
   {id:'last',t:1,max:2,n:'Evergreen',d:'The armor lasts 3 seconds longer.'},
   {id:'nova',t:2,max:1,ex:'end',n:'Thorn Nova',d:'When the armor ends, the thorns burst outward and cut every enemy nearby.'},
   {id:'bark',t:2,max:1,ex:'end',n:'Barkskin',d:'You take 15% less damage while the armor holds.'},
   {id:'nrad',t:3,max:2,req:['nova'],n:'Wide Burst',d:'The burst reaches 20% farther and cuts 6 harder.'},
   {id:'regrow',t:3,max:1,req:['bark'],n:'Living Bark',d:'Every cut the thorns make heals you for 10% of it.'}]},
 d_tox:{cls:'druid',ty:'passive',n:'Toxic Blood',
  d:'Your blood has turned bitter. When an enemy strikes you, there is a 20% chance it is poisoned.',
  chips:['20% chance','3 poison / s','4s'],
  nodes:[{id:'ch',t:1,max:2,n:'Bitter Blood',d:'+8% chance to poison.'},
   {id:'pot',t:1,max:2,n:'Potent Blood',d:'+2 poison damage each second.'},
   {id:'dur',t:1,max:2,n:'Slow Venom',d:'The poison lasts 2 seconds longer.'},
   {id:'spread',t:2,max:1,n:'Contagion',d:'The poison also jumps to one more enemy close by.'}]},
 d_liv:{cls:'druid',ty:'passive',n:'Living Armor',
  d:'While one of your awakened creatures lives, the blows meant for you strike it instead. It shields you until it falls.',
  chips:['Needs an awakened creature','Takes your damage'],
  nodes:[{id:'share',t:1,max:2,n:'Thick Sap',d:'The creature takes 8% less of each blow.'},
   {id:'tough',t:1,max:2,n:'Stout Guardian',d:'+10% health for your creatures.'},
   {id:'many',t:2,max:1,n:'Shared Roots',d:'Each blow is split between all your creatures.'},
   {id:'gift',t:2,max:1,n:'Last Gift',d:'When a creature dies shielding you, it heals you for 25 and poisons the enemies around it.'}]},
 d_dec:{cls:'druid',ty:'passive',n:'Decomposition',
  d:'When an enemy dies while poisoned, a small rot plant grows where it fell. It breathes poison on every enemy near it.',
  chips:['Rot plant · 8s','3 poison / s'],
  nodes:[{id:'life',t:1,max:2,n:'Slow Decay',d:'The plant lives 4 seconds longer.'},
   {id:'pot',t:1,max:2,n:'Foul Bloom',d:'+2 poison damage each second.'},
   {id:'area',t:1,max:2,n:'Wide Rot',d:'+20% poison area.'},
   {id:'spread',t:2,max:1,n:'Creeping Rot',d:'An enemy that dies near a rot plant grows a new one.'}]},
 d_anc:{cls:'druid',ty:'passive',n:'Ancient Growth',
  d:'Every time one of your creatures kills an enemy, it grows: +5% health and attack. The growth stays while it lives, up to 10 times.',
  chips:['+5% per kill','Up to 10 times'],
  nodes:[{id:'per',t:1,max:2,n:'Deep Feeding',d:'+2% more growth per kill.'},
   {id:'cap',t:1,max:2,n:'Endless Rings',d:'+3 more growths.'},
   {id:'big',t:2,max:1,n:'Titan Sap',d:'Killing a large enemy or boss gives 3 growths.'},
   {id:'fast',t:2,max:1,n:'Hungry Roots',d:'Your creatures also grow when any enemy dies close to them.'}]},
 d_bond:{cls:'druid',ty:'passive',n:'Nature’s Bond',
  d:'When your creatures hurt an enemy, 6% of the damage flows back to you as health.',
  chips:['6% of their damage','Heals you'],
  nodes:[{id:'pct',t:1,max:3,n:'Deep Bond',d:'+2% more healing.'},
   {id:'chorus',t:1,max:1,n:'Chorus of Leaves',d:'+1% for each other creature you have awake.'},
   {id:'sweep',t:2,max:1,n:'Wide Harvest',d:'+20% healing when a blow hits more than one enemy.'},
   {id:'low',t:2,max:1,n:'Last Light',d:'Healing is doubled while you are below 35% health.'}]},
 f_clone:{cls:'feid',ty:'active',n:'Feid Clone',cd:22,
  d:'Weave a perfect copy of yourself out of Feid. It carries your weapon and fights on its own beside you, then unravels after a while or when it falls. Only one copy can exist at a time.',
  chips:['A copy of you · 15s','50% of your strength','Cooldown 22s'],
  nodes:[{id:'pow',t:1,max:3,n:'Power',d:'Rank I 60% · Rank II 70% · Rank III 80% of your strength.'},
   {id:'dur',t:1,max:3,n:'Duration',d:'The copy lasts 3 seconds longer per rank.'},
   {id:'rec',t:1,max:3,n:'Energy Efficiency',d:'Rank I −10% · Rank II −20% · Rank III −30% Mana to summon the copy.'}]},
 f_tk:{cls:'feid',ty:'active',n:'Telekinesis',cd:5,
  d:'Hold to aim. Aim at a stone, branch or piece of charcoal and release to lift it: it floats beside you and follows you. Aim at an enemy and release to hurl everything you carry at it. Branches break on impact. Stones fall and can be lifted again.',
  chips:['Lift 1 object','Stone 52 · Branch 32','Cooldown 5s after a throw'],
  nodes:[{id:'cap',t:1,max:3,n:'Capacity',d:'Carry one more object per rank (up to 4).'},
   {id:'imp',t:1,max:3,n:'Impact',d:'+15% throw damage per rank.'},
   {id:'reach',t:1,max:3,n:'Reach',d:'+20% lift and aim range per rank.'}]},
 f_shield:{cls:'feid',ty:'active',n:'Feid Shield',cd:14,
  d:'Hold to raise a wall of Feid in front of you and drag to turn it. It stops blows, arrows, fire and lightning from that side only, and enemies cannot walk through it. It cracks as it takes damage and breaks when it can take no more.',
  chips:['Front only','Holds up to 4s','Cooldown 14s'],
  nodes:[{id:'res',t:1,max:3,n:'Resistance',d:'+25% durability per rank.'},
   {id:'sus',t:1,max:3,n:'Sustain',d:'Holds 1 second longer per rank.'},
   {id:'cov',t:1,max:3,n:'Coverage',d:'15% wider per rank.'}]},
 f_push:{cls:'feid',ty:'active',n:'Feid Push',cd:10,
  d:'Hold to aim, release to send out a wave of Feid. Small enemies are thrown back, sturdier ones are stopped in their tracks. It strikes every enemy in its path.',
  chips:['Wave · many enemies','Throws back small foes','Cooldown 10s'],
  nodes:[{id:'force',t:1,max:3,n:'Force',d:'Rank I pushes 25% farther · Rank II throws medium enemies · Rank III throws large enemies that are not immune.'},
   {id:'reach',t:1,max:3,n:'Reach',d:'+20% range per rank.'},
   {id:'dest',t:1,max:3,n:'Destruction',d:'+20% damage per rank.'}]},
 f_hole:{cls:'feid',ty:'active',n:'Black Hole',cd:18,
  d:'Hold to aim, release to tear open a sphere of black Feid. It drags small enemies toward its heart and grinds them for a few seconds. It never pulls you, your allies or bosses.',
  chips:['Pulls small enemies','Lasts 4s','Cooldown 18s'],
  nodes:[{id:'grav',t:1,max:3,n:'Gravity',d:'Rank I pulls harder and wider · Rank II pulls medium enemies · Rank III pulls large enemies that are not immune.'},
   {id:'pers',t:1,max:3,n:'Persistence',d:'Lasts 1 second longer per rank.'},
   {id:'sing',t:1,max:3,n:'Singularity',d:'+20% damage per rank.'}]},
 f_inf:{cls:'feid',ty:'passive',n:'Feid Infusion',
  d:'A thread of your Magic runs through your weapon. A small part of it is added to your physical attacks.',
  chips:['3% of Magic','Physical weapons'],
  nodes:[{id:'conv',t:1,max:3,n:'Conversion',d:'Rank I 4% · Rank II 5% · Rank III 6%.'},
   {id:'chg',t:1,max:3,n:'Charged Infusion',d:'Charged attacks convert 0.5% more per rank.'}]},
 f_pulse:{cls:'feid',ty:'passive',n:'Feid Pulse',
  d:'Every dash releases a small wave of Feid that strikes the enemies around you.',
  chips:['One wave per dash','Scales with Magic'],
  nodes:[{id:'pow',t:1,max:3,n:'Pulse Power',d:'+15% damage per rank.'},
   {id:'rad',t:1,max:3,n:'Pulse Radius',d:'+15% radius per rank.'},
   {id:'dis',t:1,max:3,n:'Disruption',d:'Enemies hit are slowed 5% per rank for 1 second.'}]},
 f_abs:{cls:'feid',ty:'passive',n:'Energy Absorption',
  d:'Every enemy you or your summons kill feeds you: each kill gives you back a little Mana.',
  chips:['+2 Mana per kill','You and your summons'],
  nodes:[{id:'abs',t:1,max:3,n:'Absorption',d:'Rank I 3 · Rank II 4 · Rank III 5 Mana per kill.'},
   {id:'ovf',t:1,max:3,n:'Overflow',d:'Rank I 5% · Rank II 10% · Rank III 15% chance that a kill gives twice as much.'}]},
 f_emp:{cls:'feid',ty:'passive',n:'Soul Empowerment',
  d:'When you or your summons kill an enemy, its soul bursts into Feid that strengthens you and every ally close to it: +5% attack for 4 seconds. Another kill renews it.',
  chips:['+5% attack','4s','Allies nearby too'],
  nodes:[{id:'emp',t:1,max:3,n:'Empowerment',d:'Rank I 7% · Rank II 9% · Rank III 12%.'},
   {id:'inf',t:1,max:3,n:'Influence',d:'+20% radius per rank.'},
   {id:'per',t:1,max:3,n:'Persistence',d:'Rank I 5s · Rank II 6s · Rank III 7s.'}]},
 f_dist:{cls:'feid',ty:'passive',n:'Feid Distortion',
  d:'Stand still for 2 seconds and space bends around you. Enemies and hostile missiles inside the ring are slowed by 15%. It fades the moment you move or dash.',
  chips:['Stand still 2s','Slows 15%','Slows missiles too'],
  nodes:[{id:'dis',t:1,max:3,n:'Distortion',d:'Rank I 20% · Rank II 25% · Rank III 30% slow.'},
   {id:'exp',t:1,max:3,n:'Expansion',d:'+15% radius per rank.'},
   {id:'foc',t:1,max:3,n:'Focus',d:'Forms after 1.75s · 1.5s · 1s.'}]}};
const CLSTN=[null,{need:0},{need:3},{need:5}];
const CLS={un:new Set(),cur:null,d:{}};
function clsD(c){return CLS.d[c]||(CLS.d[c]={lv:1,xp:0,pts:0,n:{}})}
function abLearned(id){const A=CLSAB[id];return !!A&&CLS.un.has(A.cls)&&!!clsD(A.cls).n[id]}
function clsOwn(id){return abLearned(id)}
function rk(ab,nd){const A=CLSAB[ab];return A?(clsD(A.cls).n[ab+'.'+nd]|0):0}
function abSpent(ab){const A=CLSAB[ab];if(!A)return 0;const n=clsD(A.cls).n;let s=0;for(const q of A.nodes)s+=n[ab+'.'+q.id]|0;return s}
function worn(id){return GEAR.active===id||GEAR.active2===id||GEAR.passive===id||GEAR.passive2===id}
function pas(id){return (GEAR.passive===id||GEAR.passive2===id)&&abLearned(id)&&CLS.cur===CLSAB[id].cls}
// node state: 'own' (maxed), 'part' (some ranks, can add more), 'ok' (can buy), 'lock' (tier/req not met), 'ex' (other choice taken), 'nolearn'
function nodeSt(ab,q){const A=CLSAB[ab],D=clsD(A.cls),r=rk(ab,q.id);if(!D.n[ab])return 'nolearn';
 if(q.ex){for(const o of A.nodes)if(o!==q&&o.ex===q.ex&&rk(ab,o.id)>0)return 'ex'}
 if(r>=q.max)return 'own';const sp=abSpent(ab);if(sp<CLSTN[q.t].need)return r>0?'part':'lock';if(q.req&&!q.req.some(x=>rk(ab,x)>0))return 'lock';return r>0?'part':'ok'}
function canBuy(ab,q){const st=nodeSt(ab,q);return (st==='ok'||st==='part')&&rk(ab,q.id)<q.max&&clsD(CLSAB[ab].cls).pts>0&&spentOK(ab,q)}
function spentOK(ab,q){return abSpent(ab)>=CLSTN[q.t].need&&(!q.req||q.req.some(x=>rk(ab,x)>0))}
function buyNode(ab,q){if(!canBuy(ab,q))return false;const D=clsD(CLSAB[ab].cls);D.pts--;D.n[ab+'.'+q.id]=(D.n[ab+'.'+q.id]|0)+1;if(ab==='d_wake'||ab==='d_liv'||ab==='d_anc')plRecalc();save();return true}
function learnAb(ab){const A=CLSAB[ab],D=clsD(A.cls);if(D.n[ab]||D.pts<1||!CLS.un.has(A.cls))return false;D.pts--;D.n[ab]=1;save();return true}
// ---- equip (2 active + 2 passive, shared with charms)
function clsEquip(id){const A=CLSAB[id];if(!A||!abLearned(id))return;const a=A.ty,b=a+'2';if(worn(id)){for(const k of[a,b])if(GEAR[k]===id)GEAR[k]=null}else GEAR[!GEAR[a]?a:b]=id;if(A.ty==='active'){const S=ABX[id];if(S)S.nope=0}save()}
function clsUnequipAll(c){for(const k of['active','active2','passive','passive2'])if(GEAR[k]&&CLSAB[GEAR[k]]&&CLSAB[GEAR[k]].cls===c)GEAR[k]=null}
// register abilities as items so the bag, slots and buttons understand them
for(const id in CLSAB){const A=CLSAB[id];ITEMS[id]={n:A.n,slot:A.ty,cls:A.cls,d:A.d,chips:'<span class="chip m">'+CLSBY[A.cls].n+' · '+(A.ty==='active'?'Active':'Passive')+'</span>'+A.chips.map(c=>'<span class="chip d">'+c+'</span>').join('')};
 if(A.ty==='active')ABX[id]={cost:0,dur:A.dur||0,cdMax:A.cd,t:0,cd:0,nope:0,chips:ITEMS[id].chips}}
// ---- XP + levels
const ABXP={pool:CLSCFG.abPool};
function clsXP(c,n,x,y){if(!c||!CLS.un.has(c)||n<=0)return;const D=clsD(c);if(D.lv>=CLSCFG.maxLv)return;n=Math.round(n);D.xp+=n;if(x!==undefined)nums.push({x:x+10,y,z:104,t:'+'+n+' '+CLSBY[c].n,life:1.2,col:'#a6e36a'});
 let up=false;while(D.lv<CLSCFG.maxLv&&D.xp>=CLSCFG.need(D.lv)){D.xp-=CLSCFG.need(D.lv);D.lv++;D.pts++;up=true}if(D.lv>=CLSCFG.maxLv)D.xp=0;
 if(up){SND.play('lvl');toast(CLSBY[c].n+' Level up! '+CLSBY[c].n+' Level '+D.lv);for(let k=0;k<26;k++){const an=k/26*6.283;parts.push({x:P.x,y:P.y,z:20,vx:Math.cos(an)*120,vy:Math.sin(an)*90,vz:140+Math.random()*80,k:'bone',col:['#a6e36a','#f6d35c','#d7f5b0'][k%3],sz:2.2,life:1,land:0,rot:0})}if(CRY.open)crRender()}}
function abXP(n,x,y){if(!CLS.cur)return;const g2=Math.min(n,ABXP.pool);if(g2<1)return;ABXP.pool-=g2;clsXP(CLS.cur,g2,x,y)}
function clsKill(o){const now=performance.now();
 if(CLS.cur&&!o._byBN&&!o._bySk&&!ANIM.includes(o))clsXP(CLS.cur,CLSCFG.killXP(o),o.x,o.y-14);
 if(o.ug)ugRestore(o,true);
 const pz=o.psn>0;o.psn=0;
 if(pz&&o._sb&&CLS.cur==='druid'){const dps=o._sb;for(const q of allyFoes())if(q!==o&&dist(q,o)<95)poison(q,dps,4,0);cloudFx(o.x,o.y,70,'#9bc45a')}
 if(CLS.cur==='druid'){
  if(pz&&pas('d_dec'))rotPlant(o.x,o.y);else if(pas('d_dec')&&rk('d_dec','spread')&&TOXP.some(t=>t.m===MAP&&dist(t,o)<t.R+10))rotPlant(o.x,o.y);
  if(pas('d_anc')){const kl=o._lp&&now-o._lpt<1500&&o._lp.hp>0?o._lp:null,n=rk('d_anc','big')&&isBig(o)?3:1;if(kl)plGrow(kl,n);if(rk('d_anc','fast'))for(const a of PLN)if(a!==kl&&a.hp>0&&a.m===MAP&&dist(a,o)<160)plGrow(a,1)}
  if(o._ugk&&rk('d_root','maw')){const n=feCost('d_root');feGain(n);nums.push({x:P.x,y:P.y,z:80,t:'+'+n+' Mana',life:1,col:'#b9a8ff'});o._ugk=0}}
 if(!o._byBN&&!o._bySk&&!ANIM.includes(o))fwKill(o);
 o._lp=null}
// ---- save / load / reset
function clsSave(){const d={};for(const c in CLS.d){const D=CLS.d[c];d[c]={l:D.lv,x:Math.round(D.xp),p:D.pts,n:{...D.n}}}return{u:[...CLS.un],c:CLS.cur,d}}
function clsLoad(s){clsReset();if(!s||typeof s!=='object')return;if(Array.isArray(s.u))s.u.forEach(c=>{if(CLSBY[c])CLS.un.add(c)});if(CLS.un.has('druid')&&!CLS.un.has('feid')){CLS.un.add('feid');clsD('feid').pts+=1}else if(CLS.un.has('feid')&&!CLS.un.has('druid')){CLS.un.add('druid');clsD('druid').pts+=1}CLS.cur=CLSBY[s.c]&&CLS.un.has(s.c)?s.c:null;
 if(s.d)for(const c in s.d){if(!CLSBY[c])continue;const q=s.d[c]||{},D=clsD(c);D.lv=Math.max(1,Math.min(CLSCFG.maxLv,q.l|0||1));D.xp=Math.max(0,+q.x||0);D.pts=Math.max(0,q.p|0);D.n={};
  if(q.n)for(const k in q.n){const[ab,nd]=k.split('.');const A=CLSAB[ab];if(!A||A.cls!==c)continue;if(!nd){if(q.n[k])D.n[ab]=1}else{const Q=A.nodes.find(z=>z.id===nd);if(Q)D.n[k]=Math.max(0,Math.min(Q.max,q.n[k]|0))}}}}
function clsReset(){CLS.un.clear();CLS.cur=null;for(const k in CLS.d)delete CLS.d[k];for(const id in ABX)if(CLSAB[id]){ABX[id].t=0;ABX[id].cd=0}ABXP.pool=CLSCFG.abPool;fxReset()}
function clsUnlock(c){if(!CLSBY[c]||CLS.un.has(c))return;CLS.un.add(c);clsD(c).pts+=1;save()}
