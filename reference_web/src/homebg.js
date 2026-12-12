// animated home-screen background (user's video), menu moved to the right side
var HMV={on:false};
(function(){const H=$('home');if(!H)return;
 const st=document.createElement('style');st.textContent='#home{justify-content:flex-end!important}#hmain,#cf{margin-left:0!important;margin-right:max(5vw,calc(var(--u,4px)*14))!important;position:relative;z-index:2}#hbg,#hbg video,#hbg .ph,#hbg .sh{position:absolute;inset:0;width:100%;height:100%}#home .hsub{display:none!important}#hlogo{height:calc(var(--u,4px)*36);width:auto;object-fit:contain;margin:calc(var(--u,4px)*-1) 0 calc(var(--u,4px)*-2);pointer-events:none;user-select:none;filter:drop-shadow(0 4px 10px rgba(0,0,0,.45))}#hbg{z-index:0;overflow:hidden;pointer-events:none}#hbg .ph{background:#1d1626 url("__HOME_POSTER__") center/cover no-repeat}#hbg video{object-fit:cover;opacity:0;transition:opacity .6s}#hbg .sh{background:linear-gradient(90deg,rgba(0,0,0,0) 40%,rgba(10,6,16,.55))}#hbg video::-webkit-media-controls,#hbg video::-webkit-media-controls-start-playback-button,#hbg video::-webkit-media-controls-overlay-play-button{display:none!important;-webkit-appearance:none}';document.head.appendChild(st);
 const d=document.createElement('div');d.id='hbg';const ph=document.createElement('div');ph.className='ph';const v=document.createElement('video');const sh=document.createElement('div');sh.className='sh';
 v.muted=true;v.defaultMuted=true;v.loop=true;v.playsInline=true;v.autoplay=true;v.setAttribute('muted','');v.setAttribute('playsinline','');v.setAttribute('webkit-playsinline','');v.controls=false;v.disablePictureInPicture=true;
 v.poster='data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7';
 d.append(ph,v,sh);H.insertBefore(d,H.firstChild);
 v.addEventListener('playing',()=>{v.style.opacity=1;HMV.on=true});
 const go=()=>{const p=v.play();p&&p.catch&&p.catch(()=>{})};
 const SRC='__HOME_SRC__';
 if(SRC.startsWith('data:')){v.src=SRC;go()}else fetch(SRC).then(r=>{if(!r.ok)throw 0;return r.blob()}).then(b=>{v.src=URL.createObjectURL(new Blob([b],{type:'video/mp4'}));go()}).catch(()=>{v.src=SRC;go()});
 // keep it playing when coming back to the menu, pause it while in the game
 setInterval(()=>{if(!v.src)return;const show=SCR!=='play'&&!H.hidden;if(show&&v.paused)go();else if(!show&&!v.paused)v.pause()},700);
 document.addEventListener('pointerdown',()=>{if(SCR!=='play'&&v.src&&v.paused)go()},{passive:true});
 HMV.v=v;HMV.ph=ph})();
