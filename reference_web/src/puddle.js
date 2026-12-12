// ---- water puddles: the Tide Charm soaks the ground. Water puts out fire (incl. the magic fire at Myrel's gate),
// lightning electrifies it (hurts everyone standing in it), ice / frost freezes it into slippery ice.
var PUD=[];
function pudIn(q,x,y,m=0){const dx=(x-q.x)/(q.R+m),dy=(y-q.y)/((q.R+m)*TILT);return dx*dx+dy*dy<1}
function pudMake(x,y,R){if(PUD.length>=6)PUD.shift();const q={x,y,R:R*.92,m:MAP,t:30,st:'water',st_t:0,tick:0,sh:(()=>{const a=Math.random()*6,b=Math.random()*6;return Array.from({length:36},(_,i)=>{const an=i/36*6.283;return .9+.07*Math.sin(an*3+a)+.05*Math.sin(an*5+b)})})(),ph:Math.random()*6};PUD.push(q);
 if(MAP==='forest'&&GATE.fire&&Math.hypot(GATE.x-x,(GATE.y+30-y)/TILT)<q.R+150)gateQuench();
 pudDouse(q);return q}
// water puts out burning and Athronos' ground fire inside the puddle
function pudDouse(q){if(q.st==='ice')return;if(pudIn(q,P.x,P.y))P.burn=0;try{for(const o of lockFoes())if(o.burn>0&&pudIn(q,o.x,o.y))o.burn=0}catch(e){}
 if(MAP==='reaper'&&typeof RKF!=='undefined')for(let i=RKF.length-1;i>=0;i--){const f=RKF[i];if(pudIn(q,f.x,f.y,10)){PUFF.push({x:f.x,y:f.y,life:.5,r:12});RKF.splice(i,1)}}}
function pudZap(q){if(q.st==='ice')return;const fresh=q.st!=='shock';q.st='shock';q.st_t=3;if(fresh){q.tick=0;SND.play('zap',q.x,q.y);LIGHTS.push({k:'ring',x:q.x,y:q.y,life:.4,l0:.4,r:q.R})}}
function pudFreeze(q){if(q.st==='ice')return;q.st='ice';q.t=Math.max(q.t,12);SND.play('icex',q.x,q.y);iceShards(q.x,q.y,16);for(let k=0;k<6;k++)PUFF.push({x:q.x+(Math.random()-.5)*q.R,y:q.y+(Math.random()-.5)*q.R*TILT,life:.5,r:10})}
// a lightning line from (x,y) in direction (ux,uy) of length R (player's staff)
function pudZapLine(x,y,ux,uy,R){for(const q of PUD){if(q.m!==MAP)continue;const rx=q.x-x,ry=(q.y-y)/TILT,t=Math.max(0,Math.min(R,rx*ux+ry*uy)),px=rx-ux*t,py=ry-uy*t;if(Math.hypot(px,py)<q.R)pudZap(q)}}
// Dark Wizard strikes: bolt / nova (point + radius) or beam (segment)
function pudZapQ(q0){for(const q of PUD){if(q.m!==MAP)continue;if(q0.x!==undefined){if(Math.hypot(q.x-q0.x,(q.y-q0.y)/TILT)<q.R+(q0.r||40))pudZap(q)}else if(q0.x0!==undefined&&segD(q.x,q.y,[q0.x0,q0.y0],[q0.x1,q0.y1])<q.R)pudZap(q)}}
function pudUpd(dt){const mx=P.x-(P._lx??P.x),my=P.y-(P._ly??P.y);P._lx=P.x;P._ly=P.y;const moving=Math.hypot(mx,my)>40*dt;
 for(let i=PUD.length-1;i>=0;i--){const q=PUD[i];q.t-=dt;if(q.t<=0){PUD.splice(i,1);continue}if(q.m!==MAP)continue;
  if(q.st==='shock'){q.st_t-=dt;q.tick-=dt;
   if(q.tick<=0){q.tick=.5;const n=Math.round(9*FB());
    try{for(const o of lockFoes())if(o.hp>0&&pudIn(q,o.x,o.y)){hitAny(o,n,0,0,'p')}}catch(e){}
    for(const a of allyHere())if(a.hp>0&&pudIn(q,a.x,a.y))hitAlly(a,0,0,.5);
    if(P.hp>0&&P.dash<=0&&pudIn(q,P.x,P.y))hurt(0,0,0,.45)}
   if(q.st_t<=0){q.st='water'}}
  else if(q.st==='water'){if(Math.random()<dt*2)pudDouse(q)}
  else if(q.st==='ice'){
   if(P.hp>0&&!(P.slip>0)&&P.dash<=0&&moving&&pudIn(q,P.x,P.y)&&Math.random()<dt*.9){P.slip=.75;P.sv=[mx/dt*1.15,my/dt*1.15];P.atk=0;SND.play('dash');toast('You slipped on the ice!')}
   try{for(const o of lockFoes()){if(o.hp<=0||!pudIn(q,o.x,o.y)||(o._slp||0)>WT)continue;if(Math.random()<dt*.7){o._slp=WT+2;if(isBoss(o))o.slowT=Math.max(o.slowT||0,1.2);else o.frzT=Math.max(o.frzT||0,.8);PUFF.push({x:o.x,y:o.y,life:.4,r:9})}}}catch(e){}}}}
function pudList(all){for(const q of PUD)if(q.m===MAP)all.push({y:-5e6,f:()=>drawPud(q)})}
function drawPud(q){const t=performance.now()/1000,a=Math.min(1,q.t/3),n=q.sh.length;g.save();g.translate(q.x,q.y);g.globalAlpha=a;
 const path=(k=1)=>{g.beginPath();for(let i=0;i<=n;i++){const an=i/n*6.283,r=q.R*q.sh[i%n]*k;g[i?'lineTo':'moveTo'](Math.cos(an)*r,Math.sin(an)*r*TILT)}g.closePath()};
 if(q.st==='ice'){path();g.fillStyle='rgba(206,236,250,.78)';g.fill();g.strokeStyle='rgba(255,255,255,.95)';g.lineWidth=2.5;g.stroke();
  g.strokeStyle='rgba(120,170,205,.7)';g.lineWidth=1.3;for(let i=0;i<6;i++){const an=q.ph+i*1.05;g.beginPath();g.moveTo(0,0);g.lineTo(Math.cos(an)*q.R*.45,Math.sin(an)*q.R*.45*TILT);g.lineTo(Math.cos(an+.3)*q.R*.8,Math.sin(an+.3)*q.R*.8*TILT);g.stroke()}
  g.fillStyle='rgba(255,255,255,.6)';g.beginPath();g.ellipse(-q.R*.3,-q.R*.15*TILT,q.R*.28,q.R*.07,-.3,0,7);g.fill()}
 else{path();g.fillStyle=q.st==='shock'?'rgba(56,118,200,.6)':'rgba(52,132,205,.5)';g.fill();g.strokeStyle='rgba(205,236,248,.55)';g.lineWidth=2;g.stroke();
  g.strokeStyle='rgba(225,245,252,.45)';g.lineWidth=1.4;for(let i=0;i<3;i++){const k=((t*.35+i/3+q.ph)%1);g.globalAlpha=a*(1-k)*.8;path(.25+k*.7);g.stroke()}g.globalAlpha=a;
  g.fillStyle='rgba(255,255,255,.35)';g.beginPath();g.ellipse(-q.R*.3,-q.R*.18*TILT,q.R*.25,q.R*.06,-.3,0,7);g.fill();
  if(q.st==='shock'){g.save();g.globalCompositeOperation='lighter';const gl=g.createRadialGradient(0,0,4,0,0,q.R);gl.addColorStop(0,'rgba(255,240,140,.35)');gl.addColorStop(1,'rgba(140,200,255,0)');g.fillStyle=gl;path();g.fill();
   g.strokeStyle='rgba(255,250,190,.95)';g.lineWidth=2;for(let i=0;i<5;i++){const s0=Math.floor(t*14)+i*7;let an=(s0*2.399)%6.283,r=q.R*.15,x=Math.cos(an)*r,y=Math.sin(an)*r*TILT;g.beginPath();g.moveTo(x,y);for(let j=0;j<4;j++){an+=(((s0+j)*1.7)%1-.5)*1.4;r+=q.R*.18;x=Math.cos(an)*r;y=Math.sin(an)*r*TILT;g.lineTo(x,y)}g.stroke()}g.restore()}}
 g.restore()}
