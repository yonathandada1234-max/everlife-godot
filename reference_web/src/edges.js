// ---- natural map borders: a visible band of trees / rocks / abyss along the edges of the open maps, and the walls follow it
var EDGE={};
function eCfg(m){return m==='forest'?{t:72,b:58,l:80,r:80}:m==='frost'?{t:74,b:60,l:82,r:0}:m==='reaper'?{t:86,b:72,l:92,r:92}:null}
function eSd(s){return s==='t'?1.3:s==='b'?2.9:s==='l'?4.1:5.7}
function eN(a,s){return Math.sin(a*.011+s)*.55+Math.sin(a*.029+s*2.3)*.3+Math.sin(a*.067+s*4.1)*.15}
function eRect(m){return m==='forest'?{x0:0,x1:WW,y0:0,y1:WH}:m==='frost'?{x0:FX0,x1:FX0+FW,y0:0,y1:FH}:m==='reaper'?{x0:RX0,x1:RX0+RW,y0:0,y1:RH}:null}
// band thickness of side s at position a (x for top/bottom, y for left/right)
function eSide(m,s,a){const c=eCfg(m),B=c&&c[s];if(!B)return 0;let v=B*(1+.42*eN(a,eSd(s)));
 if(m==='forest'){if(s==='t'||s==='b'){const dr=Math.abs(a-riverX(s==='t'?20:WH-20));if(dr<RHW+70)v*=Math.max(0,(dr-RHW-12)/58)}
  if(s==='b'){const dg=Math.abs(a-GATE.x);if(dg<240)v*=Math.max(0,(dg-175)/65)}}
 return Math.max(0,v)}
function eBlkM(m,x,y){try{const r=eRect(m);if(!r)return false;return y<r.y0+eSide(m,'t',x)||y>r.y1-eSide(m,'b',x)||x<r.x0+eSide(m,'l',y)||x>r.x1-eSide(m,'r',y)}catch(e){return false}}
function eGen(m){if(EDGE[m])return EDGE[m];const R=eRect(m),L=[];let s=7771+m.length*313;const q=()=>(s=(s*16807)%2147483647)/2147483647,jp=(p,j)=>p.map(z=>[z[0]+(q()-.5)*j,z[1]+(q()-.5)*j]);
 const fo=(x,y,k)=>{const o={x,y,sh:0,k,cr:12,edge:1};
   if(k==='pine'){o.L=[0,1,2].map(i=>{const b=-22-i*24,w=27-i*5;return jp([[-w,b],[-w*.4,b+4],[0,b-2],[w*.4,b+4],[w,b],[0,b-36]],4)});o.T=jp([[-5,0],[-3,-30],[3,-30],[5,0]],2);o.D=[0,1,2].map(()=>[q()*.3,q()*.3,q()*.3])}
   else if(k==='round'){o.C=jp(Array.from({length:14},(_,i)=>[Math.cos(i/14*6.283)*(30+q()*6),-54+Math.sin(i/14*6.283)*(26+q()*5)]),3);o.T=jp([[-6,0],[-4,-32],[4,-32],[6,0]],2);o.D=Array.from({length:7},()=>[(q()-.5)*44,-54+(q()-.5)*36,q()*6.283])}
   else if(k==='bush'){o.C=jp(Array.from({length:10},(_,i)=>[Math.cos(i/10*6.283)*(15+q()*4),-10+Math.sin(i/10*6.283)*(10+q()*3)]),2);o.D=Array.from({length:3},()=>[(q()-.5)*18,-10+(q()-.5)*10,q()*6.283])}
   else o.C=jp(Array.from({length:7},(_,i)=>[Math.cos(i/7*6.283)*(15+q()*7),-9+Math.sin(i/7*6.283)*(11+q()*4)]),2);
   return{y,f:()=>drawObj0(o,performance.now()),x}};
 const ft=(x,y,sz)=>{const o={x,y,cr:12*sz,sz,ph:q()*6,k:'pine',edge:1,L:[0,1,2].map(i=>{const b=-22-i*24,w=27-i*5,j=()=>(q()-.5)*4;return[[-w+j(),b+j()],[-w*.4+j(),b+4+j()],[j(),b-2+j()],[w*.4+j(),b+4+j()],[w+j(),b+j()],[j(),b-36+j()]]})};o.v=(EFTN++)%12;return{x,y,f:()=>drawEFT(o)}};
 const rt=(x,y)=>{const o={x,y,cr:12,sz:.8+q()*.45,sd:1+Math.floor(q()*9e5),c:null};return{x,y,f:()=>drawRTree(o)}};
 const rk=(x,y,sz)=>{const n=7+(q()*3|0),pts=Array.from({length:n},(_,i)=>{const a=i/n*6.283;return[Math.cos(a)*(20+q()*9)*sz,-12*sz+Math.sin(a)*(13+q()*5)*sz]});return{x,y,f:()=>drawERock(x,y,pts,m)}};
 // what stands along each side
 const pick=(side,x,y)=>{const u=q();
  if(m==='forest'){const plain=x<RXC-RHW-40;if(side==='b')return u<.55?fo(x,y,'bush'):fo(x,y,'rock');if(plain&&u<.45)return u<.25?fo(x,y,'rock'):fo(x,y,'bush');return u<.55?fo(x,y,'pine'):u<.85?fo(x,y,'round'):fo(x,y,'bush')}
  if(m==='frost'){if(side==='b')return rk(x,y,.8+q()*.6);return u<.8?ft(x,y,.85+q()*.45):rk(x,y,.9+q()*.5)}
  if(side==='b')return rk(x,y,.8+q()*.6);return u<.7?rt(x,y):rk(x,y,.9+q()*.6)};
 const sides=['t','b','l','r'];
 for(const sd of sides){if(!eCfg(m)[sd])continue;const horiz=sd==='t'||sd==='b',a0=horiz?R.x0:R.y0,a1=horiz?R.x1:R.y1;
  for(let row=0;row<(sd==='b'?1:2);row++)for(let a=a0+10+q()*20;a<a1-10;a+=(horiz?34:30)+q()*(horiz?22:16)){const th=eSide(m,sd,a);if(th<24)continue;
   const dep=row?th*.45+q()*th*.4:8+q()*14;let x,y;
   if(sd==='t'){x=a;y=R.y0+th-dep}else if(sd==='b'){x=a;y=R.y1-th+dep+4}else if(sd==='l'){y=a;x=R.x0+th-dep}else{y=a;x=R.x1-th+dep}
   if(sd==='t'&&row===0)y=Math.max(y,R.y0+16);L.push(pick(sd,x,y))}}
 return EDGE[m]=L}
function drawERock(x,y,pts,m){g.save();g.translate(x,y);g.globalAlpha=.22;g.fillStyle=INK;g.beginPath();g.ellipse(4,2,26,9,0,0,7);g.fill();g.globalAlpha=1;
 const C=m==='frost'?['#8f9cab','#b3c0cc','#6e7a88']:m==='reaper'?['#2c2833','#403a4a','#1b1820']:['#9a968a','#b8b4a6','#76736a'];
 poly(pts,C[0]);g.save();g.beginPath();pts.forEach((p,i)=>g[i?'lineTo':'moveTo'](p[0],p[1]));g.closePath();g.clip();
 g.fillStyle=C[1];g.beginPath();g.ellipse(pts[4%pts.length][0]*.3-6,-18,16,7,-.3,0,7);g.fill();g.fillStyle=C[2];g.globalAlpha=.6;g.beginPath();g.ellipse(10,-2,18,6,0,0,7);g.fill();g.globalAlpha=1;
 if(m==='frost'){g.fillStyle='#f6fafc';g.beginPath();g.ellipse(-2,-22,20,7,0,0,7);g.fill()}
 if(m==='reaper'){g.strokeStyle='rgba(176,124,255,.35)';g.lineWidth=1.4;g.beginPath();g.moveTo(-8,-14);g.lineTo(-2,-6);g.lineTo(4,-12);g.stroke()}
 g.restore();g.restore()}
// darker ground beyond the border line so the edge reads as a place you can't go
function drawEdgeGround(m){const R=eRect(m),vw=W/S,vh=H/S,cx0=cam.x-40,cx1=cam.x+vw+40,cy0=cam.y-40,cy1=cam.y+vh+40,st=18;
 const C=m==='forest'?['rgba(52,68,30,.88)','rgba(30,40,18,.55)']:m==='frost'?['rgba(176,192,204,.9)','rgba(120,140,158,.5)']:['rgba(5,3,9,.96)','rgba(120,70,190,.45)'];
 const band=(sd)=>{const horiz=sd==='t'||sd==='b';const a0=Math.max(horiz?R.x0:R.y0,horiz?cx0:cy0),a1=Math.min(horiz?R.x1:R.y1,horiz?cx1:cy1);if(a1<=a0)return;
  const pt=a=>sd==='t'?[a,R.y0+eSide(m,sd,a)]:sd==='b'?[a,R.y1-eSide(m,sd,a)]:sd==='l'?[R.x0+eSide(m,sd,a),a]:[R.x1-eSide(m,sd,a),a];
  const far=a=>sd==='t'?[a,Math.min(R.y0,cy0)-60]:sd==='b'?[a,Math.max(R.y1,cy1)+60]:sd==='l'?[Math.min(R.x0,cx0)-60,a]:[Math.max(R.x1,cx1)+60,a];
  const line=[];for(let a=a0;a<=a1+st;a+=st)line.push(pt(Math.min(a,a1)));
  g.beginPath();line.forEach((p,i)=>g[i?'lineTo':'moveTo'](p[0],p[1]));const e1=far(a1),e0=far(a0);g.lineTo(e1[0],e1[1]);g.lineTo(e0[0],e0[1]);g.closePath();g.fillStyle=C[0];g.fill();
  g.beginPath();line.forEach((p,i)=>g[i?'lineTo':'moveTo'](p[0],p[1]));g.strokeStyle=C[1];g.lineWidth=m==='reaper'?14:10;g.lineJoin='round';g.stroke();
  if(m==='reaper'){const t=performance.now()/1000;g.save();g.globalCompositeOperation='lighter';for(let i=0;i<line.length;i+=3){const p=line[i],k=.5+.5*Math.sin(t*1.3+p[0]*.03+p[1]*.02);g.fillStyle='rgba(150,90,230,'+(.06+k*.07).toFixed(3)+')';g.beginPath();g.ellipse(p[0],p[1],34,14,0,0,7);g.fill()}g.restore()}};
 for(const sd of['t','b','l','r'])if(eCfg(m)[sd])band(sd)}
function edgeList(all){const m=MAP;if(!eCfg(m))return;const L=eGen(m),vw=W/S,vh=H/S;all.push({y:-1e7,f:()=>drawEdgeGround(m)});
 for(const it of L)if(it.x>cam.x-90&&it.x<cam.x+vw+90&&it.y>cam.y-30&&it.y<cam.y+vh+260)all.push(it)}
// ---- the player can never get stuck inside a wall: knockback stops at walls, and if somehow outside the walkable area, step back to the nearest free spot
function pOK(x,y){try{switch(MAP){case'cave':return cWalk(x,y,12);case'frost':return fWalk(x,y);case'home':return hWalk(x,y);case'tomb':return tWalk(x,y);case'reaper':return rWalk(x,y);
 default:return x>14&&x<WW-14&&y>14&&y<WH-14&&!gateHit(x,y,12)&&!eBlkM('forest',x,y)&&!inHS(x,y,12)&&!inCave(x,y)}}catch(e){return true}}
function pKnock(dx,dy,k){const n=Math.max(1,Math.ceil(Math.abs(k)/5));for(let i=0;i<n;i++){const nx=P.x+dx*k/n,ny=P.y+dy*k/n*TILT;if(!pOK(nx,ny))break;P.x=nx;P.y=ny}}
var PSTK=0;
function pUnstick(dt){if(P.hp<=0||SCR!=='play'){PSTK=0;return}if(pOK(P.x,P.y)){PSTK=0;return}PSTK+=dt;if(PSTK<.25)return;
 for(let r=8;r<=320;r+=8){for(let j=0;j<16;j++){const a=j/16*6.283,nx=P.x+Math.cos(a)*r,ny=P.y+Math.sin(a)*r*TILT;if(pOK(nx,ny)){P.x=nx;P.y=ny;PSTK=0;return}}}}

// frost border pines are drawn from a few cached pictures (drawing each one by hand every frame was slow)
var EFTC={},EFTN=0;
function eftCanvas(o){let c=EFTC[o.v];if(c)return c;const sc=2;c=document.createElement('canvas');c.width=100*sc;c.height=140*sc;const g0=g;
 try{g=c.getContext('2d');g.scale(sc,sc);g.translate(50,122);drawFTree0({x:0,y:0,sz:1,ph:o.ph,L:o.L,sh:0})}catch(e){}finally{g=g0}return EFTC[o.v]=c}
function drawEFT(o){const c=eftCanvas(o);g.save();g.translate(o.x,o.y);g.scale(o.sz,o.sz);g.rotate(Math.sin(performance.now()/1430+o.ph)*.012);g.drawImage(c,-50,-122,100,140);g.restore()}
