// ---- big blows feel heavy: a short shake, a tiny freeze and a soft red edge (kept mild on purpose)
var BIGF=0;
function bigHurt(d){const k=Math.min(1,(d-40)/40);SHK=Math.max(SHK,6+3*k);HS=Math.max(HS,.04+.02*k);BIGF=Math.max(BIGF,.32+.12*k)}
function bigDust(x,y,s){s=s||1;LIGHTS.push({k:'ring',x,y,life:.45,l0:.45,r:120*s});for(let i=0;i<6;i++){const a=i/6*6.283;PUFF.push({x:x+Math.cos(a)*34*s,y:y+Math.sin(a)*14*s,life:.45,r:12+6*s})}}
function drawBigF(dt){if(!(BIGF>0))return;BIGF-=dt||.016;const a=Math.max(0,Math.min(1,BIGF/.4));g.save();g.setTransform(1,0,0,1,0,0);const w=g.canvas.width,h=g.canvas.height,r=Math.hypot(w,h)/2;const gr=g.createRadialGradient(w/2,h/2,r*.55,w/2,h/2,r);gr.addColorStop(0,'rgba(170,20,20,0)');gr.addColorStop(1,'rgba(170,20,20,'+(.42*a).toFixed(3)+')');g.fillStyle=gr;g.fillRect(0,0,w,h);g.restore()}
