// ---- bag: only Head + Weapon slots; the outfit (scarf, tunic, pants) is now always worn
function invOutfit(){for(const[k,id]of[['cape','cape'],['shirt','tunic'],['pants','pants']]){if(!OWN.has(id))OWN.add(id);if(GEAR[k]!==id)GEAR[k]=id}}
function invSlots(eq){invOutfit();const dl=document.querySelector('.doll'),o=dl&&dl.querySelector('.wsl');if(o)o.remove();
 const mk=(cls,img,lab,nm,sub,sel,fn)=>{const b=document.createElement('button');b.className='bslot '+cls+(sel?' sel':'');
  b.innerHTML='<span class="bsl">'+lab+'</span><span class="bim">'+(img?'<img alt="" src="'+img+'">':'<i></i>')+'</span><b>'+nm+'</b><small>'+sub+'</small>';b.onclick=fn;eq.appendChild(b)};
 const h=GEAR.head;mk('hd'+(h?' has':''),h?icon(h):'','Head',h?ITEMS[h].n:'Empty',h?'Armor '+ITEMS[h].def:'—',h?SEL===h:false,()=>{if(h)tapItem(h)});
 const w=GEAR.weapon;mk('wp has',icon(w||'fists'),'Weapon',w?ITEMS[w].n:'Fists','Attack '+(w?wDmg(ITEMS[w]):wDmg(FISTS)),(w&&SEL===w)||(!w&&SEL==='fists'),()=>tapItem(w||'fists'))}
