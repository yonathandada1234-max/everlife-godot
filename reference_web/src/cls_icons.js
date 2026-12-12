
// ---- Druid icons (96x96, same ink style as the other item icons)
const CLSIC={
 d_wake(x,P2,L2){P2([[40,92],[56,92],[54,58],[42,58]],'#6b5238');L2([46,64],[22,44],'#6b5238',6);L2([50,62],[74,40],'#6b5238',6);
  x.beginPath();x.arc(48,38,28,0,7);x.fillStyle='#6f8c45';x.fill();x.strokeStyle=INK;x.lineWidth=5;x.stroke();x.fillStyle='#85a556';x.beginPath();x.arc(38,28,11,0,7);x.arc(58,30,9,0,7);x.fill();
  for(const ex of[38,58]){x.fillStyle='rgba(246,226,122,.5)';x.beginPath();x.arc(ex,44,9,0,7);x.fill();x.fillStyle='#f6e27a';x.beginPath();x.ellipse(ex,44,5.5,4.5,0,0,7);x.fill();x.lineWidth=3;x.stroke();x.fillStyle=INK;x.beginPath();x.arc(ex+1,44.5,2.2,0,7);x.fill()}
  x.strokeStyle=INK;x.lineWidth=3;x.beginPath();x.moveTo(31,34);x.lineTo(43,38);x.moveTo(65,34);x.lineTo(53,38);x.stroke()},
 d_root(x,P2,L2){x.fillStyle='#5a4330';x.beginPath();x.ellipse(48,80,38,11,0,0,7);x.fill();x.strokeStyle=INK;x.lineWidth=5;x.stroke();
  for(const[bx,cx,tx,ty]of[[26,10,30,24],[48,70,52,12],[70,88,66,26],[38,24,40,40],[58,74,58,42]]){x.lineCap='round';x.strokeStyle=INK;x.lineWidth=12;x.beginPath();x.moveTo(bx,80);x.quadraticCurveTo(cx,52,tx,ty);x.stroke();x.strokeStyle='#8a6440';x.lineWidth=6.5;x.stroke();x.strokeStyle='rgba(220,185,130,.6)';x.lineWidth=2;x.stroke()}},
 d_spore(x,P2,L2){x.fillStyle='rgba(166,227,106,.5)';for(const[a,b,r]of[[26,28,16],[48,18,18],[70,30,15],[36,44,12],[62,46,12]]){x.beginPath();x.arc(a,b,r,0,7);x.fill()}x.fillStyle='rgba(170,130,210,.5)';x.beginPath();x.arc(58,22,9,0,7);x.arc(30,38,8,0,7);x.fill();
  P2([[42,90],[54,90],[52,62],[44,62]],'#efe6cf');x.beginPath();x.moveTo(18,64);x.quadraticCurveTo(48,26,78,64);x.closePath();x.fillStyle='#9b6ac0';x.fill();x.strokeStyle=INK;x.lineWidth=5;x.stroke();
  x.fillStyle='#e6d6f5';for(const[a,b,r]of[[36,54,4.5],[52,46,5],[64,57,3.5]]){x.beginPath();x.arc(a,b,r,0,7);x.fill()}x.fillStyle='#e8ffc4';for(const[a,b]of[[20,14],[78,16],[48,6],[86,40]]){x.beginPath();x.arc(a,b,2.6,0,7);x.fill()}},
 d_bloom(x,P2,L2){const gl=x.createRadialGradient(48,40,4,48,40,46);gl.addColorStop(0,'rgba(255,240,160,.7)');gl.addColorStop(1,'rgba(255,240,160,0)');x.fillStyle=gl;x.fillRect(0,0,96,96);L2([48,92],[48,52],'#6f9a42',6);
  P2([[48,78],[30,68],[20,74],[34,82]],'#7fae4c');for(let k=0;k<8;k++){x.save();x.translate(48,40);x.rotate(k/8*6.283);x.beginPath();x.ellipse(0,-17,8.5,15,0,0,7);x.fillStyle=k%2?'#f7b8cb':'#fde3ea';x.fill();x.strokeStyle=INK;x.lineWidth=3.5;x.stroke();x.restore()}
  x.beginPath();x.arc(48,40,10,0,7);x.fillStyle='#f6c94c';x.fill();x.strokeStyle=INK;x.lineWidth=3.5;x.stroke();x.fillStyle='#fff3b8';x.beginPath();x.arc(45,37,3.5,0,7);x.fill()},
 d_thorn(x,P2,L2){x.lineCap='round';x.strokeStyle=INK;x.lineWidth=13;x.beginPath();x.arc(48,50,28,0,7);x.stroke();x.strokeStyle='#5f7d36';x.lineWidth=7;x.stroke();x.strokeStyle='#8fb35a';x.lineWidth=2.4;x.beginPath();x.arc(48,50,28,3.6,5.2);x.stroke();
  for(let k=0;k<10;k++){const an=k/10*6.283,c=Math.cos(an),s=Math.sin(an),ox=k%2?1:-1;x.beginPath();x.moveTo(48+c*30-s*5,50+s*30+c*5);x.lineTo(48+c*(k%2?44:16),50+s*(k%2?44:16));x.lineTo(48+c*30+s*5,50+s*30-c*5);x.closePath();x.fillStyle='#e8f0c0';x.fill();x.strokeStyle=INK;x.lineWidth=3;x.stroke()}},
 d_tox(x,P2,L2){x.beginPath();x.moveTo(48,10);x.quadraticCurveTo(78,48,74,62);x.quadraticCurveTo(70,88,48,88);x.quadraticCurveTo(26,88,22,62);x.quadraticCurveTo(18,48,48,10);x.closePath();x.fillStyle='#8e2a24';x.fill();x.strokeStyle=INK;x.lineWidth=5;x.stroke();
  x.save();x.clip();x.fillStyle='#7cbf3e';x.beginPath();x.moveTo(10,62);x.quadraticCurveTo(30,54,48,62);x.quadraticCurveTo(66,70,86,58);x.lineTo(86,96);x.lineTo(10,96);x.closePath();x.fill();x.restore();x.strokeStyle=INK;x.lineWidth=4;x.beginPath();x.moveTo(23,61);x.quadraticCurveTo(30,54,48,62);x.quadraticCurveTo(66,70,74,60);x.stroke();
  x.fillStyle='#d7f5b0';for(const[a,b,r]of[[40,74,4],[56,80,3],[52,70,2.4]]){x.beginPath();x.arc(a,b,r,0,7);x.fill()}x.fillStyle='rgba(255,255,255,.7)';x.beginPath();x.ellipse(38,40,4,9,-.4,0,7);x.fill()},
 d_liv(x,P2,L2){P2([[48,10],[80,22],[76,56],[48,88],[20,56],[16,22]],'#8a6440');x.save();x.beginPath();x.moveTo(48,10);x.lineTo(80,22);x.lineTo(76,56);x.lineTo(48,88);x.lineTo(20,56);x.lineTo(16,22);x.closePath();x.clip();x.strokeStyle='rgba(46,30,16,.55)';x.lineWidth=2.6;for(const a of[30,42,54,66]){x.beginPath();x.moveTo(a,8);x.quadraticCurveTo(a+6,48,a-2,92);x.stroke()}x.restore();
  x.beginPath();x.ellipse(48,48,13,20,.5,0,7);x.fillStyle='#8fd06a';x.fill();x.strokeStyle=INK;x.lineWidth=4;x.stroke();x.strokeStyle='#4f7a2e';x.lineWidth=2.4;x.beginPath();x.moveTo(40,62);x.lineTo(56,34);x.stroke()},
 d_dec(x,P2,L2){x.fillStyle='rgba(190,150,220,.35)';x.beginPath();x.ellipse(48,80,38,10,0,0,7);x.fill();P2([[48,80],[36,66],[30,44],[46,62]],'#6e8c3e');P2([[48,80],[60,66],[68,46],[50,62]],'#6e8c3e');
  x.beginPath();x.ellipse(48,46,17,21,0,0,7);x.fillStyle='#8a5aa8';x.fill();x.strokeStyle=INK;x.lineWidth=5;x.stroke();x.fillStyle='#b98ad6';x.beginPath();x.ellipse(42,38,6,8,-.3,0,7);x.fill();
  x.fillStyle='#c8e08a';for(const[a,b,r]of[[54,52,3.4],[44,58,2.6],[56,36,2.4]]){x.beginPath();x.arc(a,b,r,0,7);x.fill()}x.fillStyle='rgba(180,220,110,.75)';for(const[a,b,r]of[[34,16,6],[54,10,5],[66,20,4]]){x.beginPath();x.arc(a,b,r,0,7);x.fill()}},
 d_anc(x,P2,L2){x.beginPath();x.arc(48,52,34,0,7);x.fillStyle='#d9b27a';x.fill();x.strokeStyle=INK;x.lineWidth=5;x.stroke();x.strokeStyle='#9a7148';x.lineWidth=2.6;for(const r of[26,19,12,6]){x.beginPath();x.ellipse(48+(26-r)*.15,52,r,r*.92,0,0,7);x.stroke()}
  x.strokeStyle='#6b4a2c';x.lineWidth=2;x.beginPath();x.moveTo(48,52);x.lineTo(72,40);x.stroke();P2([[66,26],[86,8],[82,30]],'#8fd06a');L2([60,36],[82,14],'#8fd06a',5)},
 d_bond(x,P2,L2){x.beginPath();x.moveTo(48,84);x.bezierCurveTo(10,58,14,20,36,20);x.bezierCurveTo(44,20,48,28,48,32);x.bezierCurveTo(48,28,52,20,60,20);x.bezierCurveTo(82,20,86,58,48,84);x.closePath();x.fillStyle='#e05a5a';x.fill();x.strokeStyle=INK;x.lineWidth=5;x.stroke();
  x.fillStyle='rgba(255,255,255,.55)';x.beginPath();x.ellipse(32,36,5,8,-.6,0,7);x.fill();x.lineCap='round';x.strokeStyle=INK;x.lineWidth=8;x.beginPath();x.moveTo(14,74);x.quadraticCurveTo(40,58,48,62);x.quadraticCurveTo(62,68,84,48);x.stroke();x.strokeStyle='#6f9a42';x.lineWidth=4;x.stroke();
  for(const[a,b,r]of[[26,66,-.8],[66,60,.6]]){x.save();x.translate(a,b);x.rotate(r);x.beginPath();x.ellipse(0,-7,4.5,8,0,0,7);x.fillStyle='#8fd06a';x.fill();x.strokeStyle=INK;x.lineWidth=2.6;x.stroke();x.restore()}},
 // ---- Feidweaver (purple / deep blue / pale blue / white glow)
 f_clone(x,P2,L2){const gl=x.createRadialGradient(56,46,4,56,46,46);gl.addColorStop(0,'rgba(155,124,240,.55)');gl.addColorStop(1,'rgba(155,124,240,0)');x.fillStyle=gl;x.fillRect(0,0,96,96);
  const man=(cx,col,a)=>{x.globalAlpha=a;x.beginPath();x.arc(cx,26,11,0,7);x.fillStyle=col;x.fill();x.strokeStyle=INK;x.lineWidth=4;x.stroke();x.beginPath();x.moveTo(cx-14,84);x.quadraticCurveTo(cx-16,44,cx,40);x.quadraticCurveTo(cx+16,44,cx+14,84);x.closePath();x.fill();x.stroke();x.globalAlpha=1};
  man(60,'#8f7ae0',.75);man(36,'#4f7570',1);x.fillStyle='#e6dcff';for(const[a,b]of[[78,18],[84,40],[70,62],[88,70]]){x.beginPath();x.arc(a,b,2.6,0,7);x.fill()}},
 f_tk(x,P2,L2){const gl=x.createRadialGradient(48,34,3,48,34,34);gl.addColorStop(0,'rgba(170,140,255,.7)');gl.addColorStop(1,'rgba(170,140,255,0)');x.fillStyle=gl;x.fillRect(0,0,96,96);
  P2([[30,40],[38,24],[54,20],[66,30],[62,46],[42,50]],'#9a968a');x.fillStyle='#bdb9ad';x.beginPath();x.ellipse(44,30,7,4,-.4,0,7);x.fill();
  x.beginPath();x.moveTo(22,92);x.lineTo(26,70);x.quadraticCurveTo(28,62,34,64);x.lineTo(36,60);x.quadraticCurveTo(40,56,44,60);x.lineTo(46,58);x.quadraticCurveTo(50,54,54,58);x.lineTo(56,62);x.quadraticCurveTo(60,60,62,66);x.lineTo(60,80);x.lineTo(58,92);x.closePath();x.fillStyle='#ecc9a0';x.fill();x.strokeStyle=INK;x.lineWidth=4;x.stroke();
  x.strokeStyle='rgba(190,170,255,.95)';x.lineWidth=2.6;for(const[a,b]of[[36,60],[46,57],[56,60]]){x.beginPath();x.moveTo(a,b);x.quadraticCurveTo(a+(48-a)*.5+6,b-10,40+(a-46)*.6,50);x.stroke()}},
 f_shield(x,P2,L2){const gl=x.createLinearGradient(20,10,80,86);gl.addColorStop(0,'#c9b8ff');gl.addColorStop(.5,'#7a62d8');gl.addColorStop(1,'#3a3f9a');
  x.beginPath();x.moveTo(48,8);x.quadraticCurveTo(74,16,82,22);x.quadraticCurveTo(82,64,48,90);x.quadraticCurveTo(14,64,14,22);x.quadraticCurveTo(22,16,48,8);x.closePath();x.fillStyle=gl;x.globalAlpha=.85;x.fill();x.globalAlpha=1;x.strokeStyle=INK;x.lineWidth=5;x.stroke();
  x.strokeStyle='rgba(255,255,255,.85)';x.lineWidth=3;x.beginPath();x.moveTo(30,28);x.quadraticCurveTo(46,20,64,26);x.stroke();x.strokeStyle='rgba(230,220,255,.7)';x.lineWidth=2;x.beginPath();x.moveTo(48,40);x.lineTo(56,52);x.lineTo(50,62);x.stroke()},
 f_push(x,P2,L2){for(let i=0;i<3;i++){x.beginPath();x.arc(20,48,26+i*18,-.75,.75);x.strokeStyle=INK;x.lineWidth=11-i*2;x.stroke();x.strokeStyle=i%2?'#6fb6ff':'#a58cff';x.lineWidth=6-i;x.stroke()}
  x.beginPath();x.moveTo(8,62);x.lineTo(14,40);x.quadraticCurveTo(16,32,22,34);x.lineTo(30,38);x.quadraticCurveTo(34,40,32,46);x.lineTo(28,60);x.closePath();x.fillStyle='#ecc9a0';x.fill();x.strokeStyle=INK;x.lineWidth=3.5;x.stroke();
  x.fillStyle='#e6dcff';for(const[a,b]of[[86,30],[90,52],[82,70]]){x.beginPath();x.arc(a,b,2.8,0,7);x.fill()}},
 f_hole(x,P2,L2){const gl=x.createRadialGradient(48,48,6,48,48,46);gl.addColorStop(0,'rgba(120,90,220,0)');gl.addColorStop(.5,'rgba(120,90,220,.45)');gl.addColorStop(1,'rgba(60,110,220,0)');x.fillStyle=gl;x.fillRect(0,0,96,96);
  for(let k=0;k<2;k++){x.save();x.translate(48,48);x.rotate(k?.5:-.4);x.scale(1,.38);x.beginPath();x.arc(0,0,40-k*6,0,7);x.strokeStyle=INK;x.lineWidth=8;x.stroke();x.strokeStyle=k?'#6fb6ff':'#b69cff';x.lineWidth=4;x.stroke();x.restore()}
  const cg=x.createRadialGradient(42,42,2,48,48,20);cg.addColorStop(0,'#3a2c5c');cg.addColorStop(.7,'#07040e');cg.addColorStop(1,'#000');x.fillStyle=cg;x.beginPath();x.arc(48,48,19,0,7);x.fill();x.strokeStyle='#d8ccff';x.lineWidth=3;x.stroke()},
 f_inf(x,P2,L2){L2([20,82],[70,26],'#c8ccd4',9);L2([30,62],[42,74],'#6b5238',7);L2([16,86],[26,76],'#6b5238',7);
  x.strokeStyle='rgba(170,140,255,.95)';x.lineWidth=3;x.beginPath();x.moveTo(26,74);x.bezierCurveTo(40,50,50,62,62,36);x.bezierCurveTo(66,28,74,30,80,18);x.stroke();
  x.fillStyle='#e6dcff';for(const[a,b]of[[62,36],[80,18],[44,56]]){x.beginPath();x.arc(a,b,3.4,0,7);x.fill()}},
 f_pulse(x,P2,L2){for(let i=0;i<3;i++){x.beginPath();x.ellipse(48,62,16+i*13,(16+i*13)*.45,0,0,7);x.strokeStyle=INK;x.lineWidth=7-i;x.stroke();x.strokeStyle=i%2?'#6fb6ff':'#a58cff';x.lineWidth=3.5-i*.6;x.stroke()}
  x.beginPath();x.moveTo(30,34);x.lineTo(58,34);x.lineTo(50,26);x.moveTo(58,34);x.lineTo(50,42);x.strokeStyle=INK;x.lineWidth=8;x.stroke();x.strokeStyle='#e6dcff';x.lineWidth=4;x.stroke();
  for(const[a,b]of[[24,26],[18,36],[22,46]]){x.strokeStyle='rgba(230,220,255,.8)';x.lineWidth=3;x.beginPath();x.moveTo(a,b);x.lineTo(a-10,b);x.stroke()}},
 f_abs(x,P2,L2){x.beginPath();x.arc(48,52,28,0,7);x.fillStyle='#2b2a44';x.fill();x.strokeStyle=INK;x.lineWidth=5;x.stroke();x.beginPath();x.moveTo(48,52);x.arc(48,52,28,-Math.PI/2,Math.PI*.6);x.closePath();x.fillStyle='#8f7ae0';x.fill();x.stroke();
  x.strokeStyle='#e6dcff';x.lineWidth=3;x.beginPath();x.moveTo(48,52);x.lineTo(48,32);x.moveTo(48,52);x.lineTo(62,58);x.stroke();
  x.fillStyle='rgba(190,175,255,.95)';for(const[a,b,r]of[[14,14,4],[24,24,3],[82,16,4],[72,26,3],[86,82,3.5]]){x.beginPath();x.arc(a,b,r,0,7);x.fill()}},
 f_emp(x,P2,L2){const gl=x.createRadialGradient(48,48,4,48,48,44);gl.addColorStop(0,'rgba(240,217,140,.7)');gl.addColorStop(1,'rgba(155,124,240,0)');x.fillStyle=gl;x.fillRect(0,0,96,96);
  x.beginPath();x.moveTo(48,14);x.quadraticCurveTo(70,40,62,62);x.quadraticCurveTo(56,78,48,80);x.quadraticCurveTo(40,78,34,62);x.quadraticCurveTo(26,40,48,14);x.closePath();x.fillStyle='#b69cff';x.fill();x.strokeStyle=INK;x.lineWidth=4.5;x.stroke();
  x.fillStyle='#f0d98c';x.beginPath();x.arc(48,58,9,0,7);x.fill();x.strokeStyle=INK;x.lineWidth=3;x.stroke();for(let k=0;k<8;k++){const a=k/8*6.283;x.strokeStyle='rgba(240,217,140,.9)';x.lineWidth=3;x.beginPath();x.moveTo(48+Math.cos(a)*36,52+Math.sin(a)*36);x.lineTo(48+Math.cos(a)*44,52+Math.sin(a)*44);x.stroke()}},
 f_dist(x,P2,L2){x.save();x.translate(48,52);for(let i=0;i<4;i++){x.beginPath();for(let k=0;k<=40;k++){const a=k/40*6.283,r=(12+i*10)*(1+.08*Math.sin(a*5+i));x[k?'lineTo':'moveTo'](Math.cos(a)*r,Math.sin(a)*r*.75)}x.strokeStyle=i%2?'rgba(111,182,255,.9)':'rgba(170,140,255,.95)';x.lineWidth=3.2;x.stroke()}
  x.fillStyle='#e6dcff';x.beginPath();x.arc(0,0,5,0,7);x.fill();x.restore();x.strokeStyle=INK;x.lineWidth=4;x.beginPath();x.moveTo(70,16);x.lineTo(84,10);x.stroke();L2([62,22],[74,16],'#c8ccd4',4)}
};
function clsIconCanvas(id){const c=document.createElement('canvas');c.width=c.height=96;const x=c.getContext('2d');x.lineJoin='round';x.lineCap='round';
 const P2=(pts,f)=>{x.beginPath();pts.forEach((q,i)=>x[i?'lineTo':'moveTo'](q[0],q[1]));x.closePath();x.fillStyle=f;x.fill();x.strokeStyle=INK;x.lineWidth=5;x.stroke()};
 const L2=(a,b,c1,w)=>{x.strokeStyle=INK;x.lineWidth=w+6;x.beginPath();x.moveTo(a[0],a[1]);x.lineTo(b[0],b[1]);x.stroke();x.strokeStyle=c1;x.lineWidth=w;x.stroke()};
 CLSIC[id](x,P2,L2);return c}
// ---- class emblems for the Crystal (160x160 data URLs)
const EMB={};
function emblem(k){if(EMB[k])return EMB[k];const c=document.createElement('canvas');c.width=c.height=160;const x=c.getContext('2d');x.lineJoin='round';x.lineCap='round';x.translate(80,84);
 const ln=(w,col)=>{x.strokeStyle=INK;x.lineWidth=w+5;x.stroke();x.strokeStyle=col;x.lineWidth=w;x.stroke()};
 if(k==='druid'){const gl=x.createRadialGradient(0,-6,4,0,-6,76);gl.addColorStop(0,'rgba(166,227,106,.55)');gl.addColorStop(1,'rgba(166,227,106,0)');x.fillStyle=gl;x.fillRect(-80,-84,160,160);
  for(const s of[-1,1]){x.beginPath();x.moveTo(s*10,-8);x.quadraticCurveTo(s*30,-30,s*30,-62);ln(7,'#c9a46a');x.beginPath();x.moveTo(s*24,-36);x.quadraticCurveTo(s*44,-40,s*50,-56);ln(5,'#c9a46a');x.beginPath();x.moveTo(s*29,-52);x.quadraticCurveTo(s*18,-60,s*16,-72);ln(4.5,'#c9a46a')}
  for(const[a,b,r,col]of[[-38,30,-.9,'#7fae4c'],[38,30,.9,'#7fae4c'],[-52,6,-1.4,'#8fd06a'],[52,6,1.4,'#8fd06a'],[0,44,0,'#6f9a42']]){x.save();x.translate(a,b);x.rotate(r);x.beginPath();x.ellipse(0,-12,9,17,0,0,7);x.fillStyle=col;x.fill();x.strokeStyle=INK;x.lineWidth=3.5;x.stroke();x.strokeStyle='rgba(40,70,20,.6)';x.lineWidth=2;x.beginPath();x.moveTo(0,4);x.lineTo(0,-24);x.stroke();x.restore()}
  x.beginPath();x.moveTo(0,-44);x.lineTo(20,-10);x.lineTo(12,30);x.lineTo(0,40);x.lineTo(-12,30);x.lineTo(-20,-10);x.closePath();const cg=x.createLinearGradient(-20,-44,20,40);cg.addColorStop(0,'#e6ffc8');cg.addColorStop(.45,'#8fd06a');cg.addColorStop(1,'#3f7a2a');x.fillStyle=cg;x.fill();x.strokeStyle=INK;x.lineWidth=4.5;x.stroke();
  x.fillStyle='rgba(255,255,255,.7)';x.beginPath();x.moveTo(-4,-34);x.lineTo(-14,-10);x.lineTo(-8,22);x.lineTo(-2,-6);x.closePath();x.fill();x.strokeStyle='rgba(40,70,20,.55)';x.lineWidth=2;x.beginPath();x.moveTo(0,-44);x.lineTo(0,40);x.moveTo(-20,-10);x.lineTo(20,-10);x.stroke()}
 else if(k==='feid'){const gl=x.createRadialGradient(0,-10,4,0,-10,78);gl.addColorStop(0,'rgba(155,124,240,.6)');gl.addColorStop(.6,'rgba(70,90,200,.25)');gl.addColorStop(1,'rgba(70,90,200,0)');x.fillStyle=gl;x.fillRect(-80,-84,160,160);
  // the hand
  x.beginPath();x.moveTo(-30,64);x.lineTo(-26,26);x.quadraticCurveTo(-30,8,-22,6);x.lineTo(-20,-6);x.quadraticCurveTo(-16,-14,-10,-6);x.lineTo(-8,-12);x.quadraticCurveTo(-2,-20,4,-12);x.lineTo(6,-8);x.quadraticCurveTo(12,-14,16,-6);x.lineTo(18,2);x.quadraticCurveTo(26,0,26,10);x.lineTo(22,30);x.lineTo(20,64);x.closePath();x.fillStyle='#d9c3ff';x.fill();x.strokeStyle=INK;x.lineWidth=4.5;x.stroke();
  // the floating orb and its threads
  const og=x.createRadialGradient(-6,-56,3,0,-50,24);og.addColorStop(0,'#ffffff');og.addColorStop(.35,'#bfe0ff');og.addColorStop(.75,'#7a62d8');og.addColorStop(1,'#3a3f9a');x.fillStyle=og;x.beginPath();x.arc(0,-50,22,0,7);x.fill();x.strokeStyle=INK;x.lineWidth=4;x.stroke();
  x.lineWidth=2.6;for(const[fx,fy]of[[-20,-6],[-9,-12],[5,-12],[16,-6]]){x.strokeStyle='rgba(230,220,255,.95)';x.beginPath();x.moveTo(fx,fy-4);x.bezierCurveTo(fx*1.6,fy-20,fx*.6,-34,fx*.35,-40);x.stroke()}
  x.strokeStyle='rgba(111,182,255,.7)';x.lineWidth=2;x.beginPath();x.ellipse(0,-50,36,10,-.3,0,7);x.stroke();
  x.fillStyle='#ffffff';for(const[a,b,r]of[[-44,-62,3],[42,-34,2.6],[36,-70,2.2],[-40,-26,2]]){x.beginPath();x.arc(a,b,r,0,7);x.fill()}}
 else{const sil='#2b2440',rim='rgba(170,150,230,.35)';x.fillStyle=sil;x.strokeStyle=rim;x.lineWidth=3;x.beginPath();
  if(k==='horn'){x.moveTo(-44,40);x.quadraticCurveTo(-60,-20,-20,-60);x.quadraticCurveTo(-36,-10,-14,20);x.lineTo(14,20);x.quadraticCurveTo(36,-10,20,-60);x.quadraticCurveTo(60,-20,44,40);x.closePath()}
  else if(k==='skull'){x.arc(0,-12,38,Math.PI*.85,Math.PI*2.15);x.lineTo(24,30);x.lineTo(-24,30);x.closePath()}
  else if(k==='wing'){x.moveTo(-50,30);x.quadraticCurveTo(-40,-50,40,-56);x.quadraticCurveTo(10,-34,30,-22);x.quadraticCurveTo(0,-12,18,4);x.quadraticCurveTo(-10,10,0,28);x.closePath()}
  else if(k==='flame'){x.moveTo(0,-62);x.quadraticCurveTo(46,-10,30,24);x.quadraticCurveTo(20,46,0,46);x.quadraticCurveTo(-20,46,-30,24);x.quadraticCurveTo(-46,-10,0,-62);x.closePath()}
  else{x.moveTo(-56,0);x.quadraticCurveTo(0,-46,56,0);x.quadraticCurveTo(0,46,-56,0);x.closePath()}
  x.fill();x.stroke();if(k==='skull'){x.fillStyle='#14101f';for(const s of[-1,1]){x.beginPath();x.ellipse(s*14,-10,9,11,0,0,7);x.fill()}}if(k==='eye'){x.fillStyle='#14101f';x.beginPath();x.arc(0,0,16,0,7);x.fill()}
  x.font='bold 44px "Patrick Hand",system-ui';x.textAlign='center';x.textBaseline='middle';x.fillStyle='rgba(200,185,255,.55)';x.fillText('?',0,k==='skull'?-8:-2)}
 return EMB[k]=c.toDataURL()}
