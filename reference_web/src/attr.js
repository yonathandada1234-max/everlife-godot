// ---- Agility as a gate (like Strength for heavy objects). Use agiReq(n) on any future obstacle, ledge or secret passage.
function agiReq(n,silent){if(ATTR.agi>=n)return true;if(!silent)toast('Too tricky to get past. (Agility '+n+')');return false}
// the cave boulder: with Agility 4 you can squeeze through the gap beside it
function caveBlk(q){return Math.hypot(q.x-CV.x,(q.y-(CV.y+20))/TILT)<q.r+30}
function caveSqueeze(q){if(!caveBlk(q)||!agiReq(4,true)||P.hp<=0)return false;SND.play('dash');for(let i=0;i<5;i++)PUFF.push({x:q.x+q.r*.8+(i-2)*6,y:q.y+8,life:.45,r:6});toast('You squeeze through the gap beside the boulder.');enterCave();return true}
