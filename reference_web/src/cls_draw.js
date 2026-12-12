
// ---- Druid drawing
function vineSeg(x0,y0,x1,y1,c,w){g.lineCap='round';g.strokeStyle=INK;g.lineWidth=w+3;g.beginPath();g.moveTo(x0,y0);g.lineTo(x1,y1);g.stroke();g.strokeStyle=c;g.lineWidth=w;g.stroke()}
function rootCurl(bx,by,h,ang,p,w){if(p<=0)return;const tx=bx+Math.cos(ang)*h*.55*p,ty=by-h*p,cx=bx+Math.cos(ang)*h*.9,cy=by-h*.45*p;g.lineCap='round';
 g.strokeStyle=INK;g.lineWidth=w+3.2;g.beginPath();g.moveTo(bx,by);g.quadraticCurveTo(cx,cy,tx,ty);g.stroke();g.strokeStyle='#7a5634';g.lineWidth=w;g.stroke();g.strokeStyle='rgba(205,170,120,.55)';g.lineWidth=Math.max(1,w*.3);g.beginPath();g.moveTo(bx,by);g.quadraticCurveTo(cx-1.5,cy-1,tx,ty);g.stroke()}
function drawCreature(a){const ts=performance.now(),tr=a.k==='tree',sz=a.ft||a.rt?(a.src.sz||1):1;g.save();
 const pul=.5+Math.sin(ts/300+a.sd)*.5;g.fillStyle=a.rt?'rgba(170,120,240,'+(.16+pul*.08).toFixed(3)+')':'rgba(166,227,106,'+(.16+pul*.08).toFixed(3)+')';g.beginPath();g.ellipse(a.x,a.y,(tr?32:20)*sz,(tr?11:7)*sz,0,0,7);g.fill();g.strokeStyle='rgba(214,245,160,.55)';g.lineWidth=1.4;g.stroke();
 const st=a.st==='run'?Math.sin(a.walk):0;g.translate(a.x,a.y);for(const s of[-1,1]){const lx=s*(tr?8:6)*sz,fx=lx+s*3+st*s*(tr?7:5);vineSeg(lx,-7*sz,fx,2,'#6b4a2c',tr?4.2:3)}g.restore();
 const bob=a.st==='run'?Math.abs(Math.sin(a.walk))*(tr?3:2.4):Math.sin(ts/450+a.sd)*.8,sw=a.sw>0?Math.sin((1-a.sw/.28)*Math.PI):0,lean=sw*.16*a.fs+(a.wake>0?Math.sin(ts/30)*.05*a.wake:0);
 g.save();g.translate(a.x,a.y);g.rotate(lean);g.translate(-a.x,-a.y-bob-(a.wake>0?(1-a.wake)*0:0));
 const pr=Object.create(a.src);pr.x=a.x;pr.y=a.y;pr.sh=0;if(a.rt)drawRTree(pr);else if(a.ft)drawFTree0(pr);else drawObj0(pr,ts);
 if(a.fl>0){g.globalAlpha=Math.min(.5,a.fl*3);g.fillStyle='#fff';g.beginPath();g.ellipse(a.x,a.y-(tr?50:14)*sz,(tr?26:18)*sz,(tr?40:12)*sz,0,0,7);g.fill();g.globalAlpha=1}
 const ey=(a.rt?-66:tr?(a.src.k==='round'?-44:-38):-13)*sz,ex=a.x+a.fs*(tr?4:3),gap=(tr?7:5)*sz,er=(tr?3.4:2.6)*sz,mad=!!a.sw||a.st==='run';
 if(tr){for(const s of[-1,1]){const ax=a.x+s*5*sz,ay=a.y-16*sz,sw2=s===a.fs?sw:0,an=s*(1.9-sw2*1.4)+(s>0?0:0),L=20*sz;vineSeg(ax,ay,ax+Math.cos(-Math.PI/2+an)*L,ay+Math.sin(-Math.PI/2+an)*L*.8+6,a.rt?'#2a2226':'#6b5238',3.6);g.fillStyle=a.rt?'#4a3a5a':'#7f9a4c';g.strokeStyle=INK;g.lineWidth=1.6;g.beginPath();g.ellipse(ax+Math.cos(-Math.PI/2+an)*L,ay+Math.sin(-Math.PI/2+an)*L*.8+5,4,2.6,an,0,7);g.fill();g.stroke()}}
 for(const s of[-1,1]){const x=ex+s*gap;g.fillStyle=a.rt?'rgba(190,130,255,.45)':'rgba(246,226,122,.35)';g.beginPath();g.arc(x,a.y+ey,er*2.1,0,7);g.fill();g.fillStyle=a.rt?'#c9a0ff':'#f6e27a';g.strokeStyle=INK;g.lineWidth=1.6;g.beginPath();g.ellipse(x,a.y+ey,er,er*(mad?.75:1),0,0,7);g.fill();g.stroke();g.fillStyle=INK;g.beginPath();g.arc(x+a.fs*er*.35,a.y+ey+.4,er*.42,0,7);g.fill();
  if(mad){g.strokeStyle=INK;g.lineWidth=1.8;g.beginPath();g.moveTo(x+s*er*1.4,a.y+ey-er*2.1);g.lineTo(x-s*er*.9,a.y+ey-er*1.2);g.stroke()}}
 g.strokeStyle=INK;g.lineWidth=1.6;g.beginPath();g.arc(ex,a.y+ey+er*2.2,er*1.1,.2,Math.PI-.2);g.stroke();
 g.restore();
 if(a.hp<a.max||a.stk>0){const w=tr?40:28,y=a.y-(a.rt?150:tr?(a.src.k==='round'?104:100):40)*sz-bob;g.fillStyle=INK;g.fillRect(a.x-w/2-1.5,y-1.5,w+3,7);g.fillStyle='#3a2f22';g.fillRect(a.x-w/2,y,w,4);g.fillStyle='#8fd06a';g.fillRect(a.x-w/2,y,w*Math.max(0,a.hp/a.max),4);
  if(a.stk>0){g.font='12px "Patrick Hand",system-ui';g.textAlign='center';g.textBaseline='bottom';g.lineWidth=3;g.strokeStyle=INK;g.strokeText('✦'+a.stk,a.x,y-1);g.fillStyle='#d7f5b0';g.fillText('✦'+a.stk,a.x,y-1)}}}
function drawRootFx(r){const ts=performance.now();if(r.ph==='under'){const x=r.x,y=r.y,q=Math.sin(ts/60)*1.5;g.save();g.translate(x+q,y);
   g.fillStyle='#5a4330';g.strokeStyle=INK;g.lineWidth=2.4;g.beginPath();g.ellipse(0,0,24,8,0,Math.PI,0);g.quadraticCurveTo(14,4,0,5);g.quadraticCurveTo(-14,4,-24,0);g.fill();g.stroke();g.fillStyle='#7a5e42';g.beginPath();g.ellipse(-6,-3,8,2.6,0,0,7);g.fill();
   for(let k=0;k<4;k++){const an=k*1.6+ts/500;rootCurl(Math.cos(an)*16,Math.sin(an)*4,16+Math.sin(ts/140+k)*5,an+1.6,1,3)}g.restore();return}
 const o=r.o;if(!o||o.hp<=0||o.ug)return;const big=r.big,p=Math.min(1,(r.T-r.t)/.3),out=Math.min(1,r.t/.35),R=(big?(o===B?50:isBoss(o)?32:26):16),H=big?(o===B?44:isBoss(o)?32:30):30;
 g.save();g.translate(o.x,o.y);g.globalAlpha=Math.max(0,out);g.fillStyle='rgba(70,50,30,.35)';g.beginPath();g.ellipse(0,2,R+8,(R+8)*.34,0,0,7);g.fill();
 const n=big?7:5;for(let k=0;k<n;k++){const an=k/n*6.283+.3,bx=Math.cos(an)*R,by=Math.sin(an)*R*.34+2;rootCurl(bx,by,H*(.75+.25*Math.sin(k*2.1)),an+Math.PI*.85,p,big?4.5:3.6)}
 if(r.th)for(let k=0;k<5;k++){const an=k*1.3+ts/200;g.fillStyle='#c8e08a';g.beginPath();g.arc(Math.cos(an)*R*.8,-H*.4+Math.sin(an)*8,2,0,7);g.fill()}
 g.restore()}
function drawCloud(c){const ts=performance.now()/1000,a=Math.min(1,(c.T-c.t)/.4,c.t/.8);g.save();g.translate(c.x,c.y);g.globalAlpha=a;
 g.save();g.scale(1,TILT);g.fillStyle='rgba(120,160,70,.16)';g.beginPath();g.arc(0,0,c.R,0,7);g.fill();g.setLineDash([6,8]);g.lineDashOffset=-ts*14;g.strokeStyle='rgba(200,235,140,.55)';g.lineWidth=2;g.stroke();g.setLineDash([]);g.restore();
 for(let k=0;k<9;k++){const an=k*.7+ts*(.25+k%3*.07)+c.ph,rr=c.R*(.25+.55*((k*37)%10)/10),x=Math.cos(an)*rr,y=Math.sin(an)*rr*TILT-14-(k%3)*8+Math.sin(ts*1.3+k)*3,s=c.R*(.22+.08*(k%3));
  g.fillStyle=k%3===2?'rgba(150,115,190,.22)':'rgba(160,205,95,.26)';g.beginPath();g.ellipse(x,y,s,s*.68,0,0,7);g.fill()}
 g.fillStyle='rgba(220,250,170,.85)';for(let k=0;k<10;k++){const an=k*2.4+c.ph,rr=c.R*((k*13)%10)/11,up=((ts*22+k*17)%46);g.beginPath();g.arc(Math.cos(an)*rr,Math.sin(an)*rr*TILT-up,1.6,0,7);g.fill()}
 g.restore()}
function drawBloomF(b){const ts=performance.now()/1000,gr=Math.min(1,b.age/.5),fd=b.fade?Math.max(0,1-b.fade/.8):1,s=b.s*gr;g.save();g.translate(b.x,b.y);g.globalAlpha=fd;
 const pu=b.left>0?Math.max(0,1-b.next/1.5):0;g.fillStyle='rgba(246,226,122,'+(.12+.1*Math.sin(ts*3)).toFixed(3)+')';g.save();g.scale(1,TILT);g.beginPath();g.arc(0,0,b.R*gr,0,7);g.fill();g.strokeStyle='rgba(246,226,122,.45)';g.lineWidth=2;g.setLineDash([3,9]);g.stroke();g.setLineDash([]);g.restore();
 g.scale(s,s);g.fillStyle='rgba(30,20,12,.28)';g.beginPath();g.ellipse(0,1,22,6,0,0,7);g.fill();
 g.lineCap='round';g.strokeStyle=INK;g.lineWidth=6;g.beginPath();g.moveTo(0,0);g.quadraticCurveTo(-6,-24,2,-48);g.stroke();g.strokeStyle='#6f9a42';g.lineWidth=3.4;g.stroke();
 for(const sx of[-1,1]){g.save();g.translate(sx*2,-16-(sx>0?8:0));g.rotate(sx*.7);poly([[0,0],[sx*10,-6],[sx*22,0],[sx*10,5]],'#7fae4c');g.restore()}
 g.translate(2,-52);g.rotate(Math.sin(ts*1.2)*.06);const op=.85+.15*Math.sin(ts*2.2);
 for(let k=0;k<8;k++){g.save();g.rotate(k/8*6.283+ts*.15);g.scale(op,op);g.beginPath();g.ellipse(0,-15,7.5,14,0,0,7);g.fillStyle=k%2?'#f7b8cb':'#fde3ea';g.fill();g.strokeStyle=INK;g.lineWidth=2;g.stroke();g.restore()}
 g.beginPath();g.arc(0,0,8,0,7);g.fillStyle='#f6c94c';g.fill();g.strokeStyle=INK;g.lineWidth=2;g.stroke();g.fillStyle='#fff3b8';g.beginPath();g.arc(-2,-2,2.6,0,7);g.fill();
 if(pu>.8){g.globalAlpha=fd*(pu-.8)*5;g.fillStyle='rgba(255,246,190,.8)';g.beginPath();g.arc(0,0,16,0,7);g.fill()}
 g.restore();if(fd>0&&Math.random()<.15)parts.push({x:b.x+(Math.random()-.5)*30*s,y:b.y,z:40*b.s+Math.random()*20,vx:(Math.random()-.5)*20,vy:(Math.random()-.5)*10,vz:30+Math.random()*30,k:'bone',col:['#f7b8cb','#f6e27a','#d7f5b0'][Math.random()*3|0],sz:1.6,life:.9,land:0,rot:0})}
function drawRot(t){const ts=performance.now()/1000,a=Math.min(1,(t.T-t.t)/.4,t.t/.6);g.save();g.translate(t.x,t.y);g.globalAlpha=a;g.save();g.scale(1,TILT);g.fillStyle='rgba(140,100,170,.16)';g.beginPath();g.arc(0,0,t.R,0,7);g.fill();g.strokeStyle='rgba(190,150,220,.45)';g.lineWidth=1.6;g.setLineDash([4,7]);g.lineDashOffset=ts*10;g.stroke();g.setLineDash([]);g.restore();
 const gr=Math.min(1,(t.T-t.t)/.5);g.scale(gr,gr);for(const sx of[-1,1]){g.save();g.rotate(sx*.5);poly([[0,0],[sx*5,-10],[sx*3,-22],[0,-6]],'#6e8c3e');g.restore()}
 g.beginPath();g.ellipse(0,-14,9,11,0,0,7);g.fillStyle='#8a5aa8';g.fill();g.strokeStyle=INK;g.lineWidth=2.2;g.stroke();g.fillStyle='#b98ad6';g.beginPath();g.ellipse(-3,-18,3,4,-.3,0,7);g.fill();
 g.fillStyle='#c8e08a';for(const[x,y]of[[-4,-8],[4,-12],[1,-21]]){g.beginPath();g.arc(x,y,1.6,0,7);g.fill()}
 g.fillStyle='rgba(180,220,110,.5)';for(let k=0;k<4;k++){const up=(ts*18+k*12)%40;g.beginPath();g.arc(Math.sin(ts*2+k*1.7)*8,-26-up,3+up*.08,0,7);g.fill()}g.restore()}
function drawThorns(front){const S=ABX.d_thorn;if(!(S.t>0)||P.hp<=0)return;const ts=performance.now()/1000,a=Math.min(1,(S.dur-S.t)/.3,S.t/.4),bl=S.t<1.5&&Math.sin(ts*30)<0?.5:1;g.save();g.translate(P.x,P.y);g.globalAlpha=a*bl;
 for(const[h,rx,ph]of[[-10,24,0],[-30,21,1.4],[-48,15,2.6]]){const pts=[];for(let k=0;k<=28;k++){const an=k/28*6.283+ts*(.8+ph*.1)+ph,y=Math.sin(an);if((y>0)!==front)continue;pts.push([Math.cos(an)*rx,h+y*rx*.34+Math.sin(an*5+ts*3)*1.2,an])}
  if(pts.length<2)continue;g.lineCap='round';g.strokeStyle=INK;g.lineWidth=5.4;g.beginPath();pts.forEach((q,i)=>g[i?'lineTo':'moveTo'](q[0],q[1]));g.stroke();g.strokeStyle='#5f7d36';g.lineWidth=3;g.stroke();
  g.fillStyle='#e8f0c0';g.strokeStyle=INK;g.lineWidth=1.2;pts.forEach((q,i)=>{if(i%3)return;const nx=Math.cos(q[2]),ny=Math.sin(q[2])*.34;g.beginPath();g.moveTo(q[0]-ny*2,q[1]+nx*2-1);g.lineTo(q[0]+nx*7,q[1]+ny*7-3);g.lineTo(q[0]+ny*2,q[1]-nx*2-1);g.closePath();g.fill();g.stroke()})}
 g.restore()}
function drawPoisonMk(o){const ts=performance.now()/1000,big=isBig(o),h=o===B?-150:big?-100:-74;g.save();g.translate(o.x,o.y);g.globalAlpha=Math.min(1,o.psn*1.5);
 g.fillStyle='rgba(140,200,80,.22)';g.beginPath();g.ellipse(0,2,big?30:18,big?10:6,0,0,7);g.fill();
 for(let k=0;k<4;k++){const up=(ts*26+k*11)%34,x=Math.sin(ts*2+k*1.9)*(big?14:9);g.fillStyle=k%2?'rgba(166,227,106,.9)':'rgba(190,150,220,.85)';g.strokeStyle=INK;g.lineWidth=1;g.beginPath();g.arc(x,h-up,2.2+up*.05,0,7);g.fill();g.stroke()}g.restore()}
function drawLink(L){const p=L.life;g.save();if(L.link){g.globalAlpha=Math.min(1,p*4);g.fillStyle='#b9f08a';g.beginPath();g.arc(P.x,P.y-74-(1-p)*20,3,0,7);g.fill();g.restore();return}
 if(L.pod){const t=1-Math.min(1,p/.3),x=L.x0+(L.x1-L.x0)*t,y=L.y0+(L.y1-L.y0)*t-Math.sin(t*Math.PI)*50;g.fillStyle='#7fae4c';g.strokeStyle=INK;g.lineWidth=2;g.beginPath();g.ellipse(x,y,6,4.5,t*6,0,7);g.fill();g.stroke();g.restore();return}
 g.globalAlpha=Math.min(1,p*3);if(L.vine){vineSeg(L.x0,L.y0,L.x1,L.y1,'#6f9a42',3);g.restore();return}
 g.lineCap='round';g.strokeStyle='rgba(166,227,106,.45)';g.lineWidth=9;g.beginPath();g.moveTo(L.x0,L.y0);g.quadraticCurveTo((L.x0+L.x1)/2,Math.min(L.y0,L.y1)-30,L.x1,L.y1);g.stroke();g.strokeStyle='rgba(235,255,200,.95)';g.lineWidth=2.6;g.stroke();g.restore()}
function drawRing(r){const p=1-r.life/(r.heal?.7:r.thorn?.5:.45);g.save();g.translate(r.x,r.y);g.scale(1,TILT);g.globalAlpha=Math.max(0,1-p);g.strokeStyle=r.col;g.lineWidth=r.heal?3:6*(1-p)+1;g.beginPath();g.arc(0,0,r.R*(r.heal?.2+p*.8:.4+p*.6),0,7);g.stroke();if(r.heal){g.globalAlpha=(1-p)*.18;g.fillStyle=r.col;g.fill()}g.restore()}
function drawCrHint(){if(!(OWN.has('mbone')&&!CLS.un.has('druid')))return;const t=performance.now()/1000,cx=TB.x+4,cy=TB.y-77,pu=.5+Math.sin(t*3)*.5;g.save();
 const gl=g.createRadialGradient(cx,cy,2,cx,cy,60);gl.addColorStop(0,'rgba(166,227,106,'+(.35+pu*.25).toFixed(3)+')');gl.addColorStop(1,'rgba(166,227,106,0)');g.fillStyle=gl;g.beginPath();g.arc(cx,cy,60,0,7);g.fill();
 g.font='bold 26px "Patrick Hand",system-ui';g.textAlign='center';g.textBaseline='middle';g.lineWidth=4;g.strokeStyle=INK;g.strokeText('!',cx,cy-34-pu*4);g.fillStyle='#d7f5b0';g.fillText('!',cx,cy-34-pu*4);g.restore()}
function drawCrBtn(b){btn(b,'rgba(150,196,240,.96)',0);g.save();g.translate(b.x,b.y+1);poly([[-9,10],[9,10],[6,5],[-6,5]],'#b08a4a');const gr=g.createRadialGradient(-3,-5,1,0,-3,10);gr.addColorStop(0,'#e8f4ff');gr.addColorStop(.5,'#9cc8f2');gr.addColorStop(1,'#4d63b8');g.fillStyle=gr;g.beginPath();g.arc(0,-3,9,0,7);g.fill();g.strokeStyle=INK;g.lineWidth=2;g.stroke();g.fillStyle='#fff';g.beginPath();g.arc(-3,-6,2,0,7);g.fill();g.restore()}
function clsDraw(all){const vw=W/S,vh=H/S,iv=(x,y,m=140)=>x>cam.x-m&&x<cam.x+vw+m&&y>cam.y-m&&y<cam.y+vh+m*1.6;
 if(MAP==='home')all.push({y:TB.y+.5,f:drawCrHint});
 for(const a of PLN)if(a.m===MAP&&iv(a.x,a.y))all.push({y:a.y,f:()=>drawCreature(a)});
 for(const c of CLOUDS)if(c.m===MAP&&iv(c.x,c.y,c.R+60))all.push({y:c.y-c.R*TILT*.6,f:()=>drawCloud(c)});
 for(const b of BLOOMS)if(b.m===MAP&&iv(b.x,b.y,b.R))all.push({y:b.y,f:()=>drawBloomF(b)});
 for(const t of TOXP)if(t.m===MAP&&iv(t.x,t.y))all.push({y:t.y,f:()=>drawRot(t)});
 for(const r of RTS){const x=r.ph==='under'?r.x:r.o.x,y=r.ph==='under'?r.y:r.o.y;if(iv(x,y))all.push({y:y+.04,f:()=>drawRootFx(r)})}
 for(const o of allyFoes())if(o.psn>0&&iv(o.x,o.y))all.push({y:o.y+.03,f:()=>drawPoisonMk(o)});
 if(ABX.d_thorn.t>0){all.push({y:P.y-.3,f:()=>drawThorns(false)});all.push({y:P.y+.45,f:()=>drawThorns(true)})}
 for(const r of RINGS)all.push({y:-1.4,f:()=>drawRing(r)});if(DAIM.on)all.push({y:99991,f:drawDAim});for(const L of LINKS)all.push({y:99990,f:()=>drawLink(L)})}
