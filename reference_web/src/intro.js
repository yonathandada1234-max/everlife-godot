// opening cutscene: plays once, right after New Game (not on Continue / Editor). Tap anywhere to skip.
var INTRO=false;
function introPlay(){if(INTRO)return;INTRO=true;
 const ov=document.createElement('div');ov.id='introV';ov.style.cssText='position:fixed;inset:0;background:#000;z-index:99999;overflow:hidden;touch-action:none';
 const w=document.createElement('div'),R=innerHeight>innerWidth;
 w.style.cssText=R?'position:absolute;left:50%;top:50%;width:100vh;height:100vw;transform:translate(-50%,-50%) rotate(90deg)':'position:absolute;inset:0';
 if(!document.getElementById('introCss')){const st=document.createElement('style');st.id='introCss';st.textContent='#introV video::-webkit-media-controls,#introV video::-webkit-media-controls-start-playback-button,#introV video::-webkit-media-controls-overlay-play-button{display:none!important;-webkit-appearance:none}';document.head.appendChild(st)}
 const v=document.createElement('video');v.poster='data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7';v.controls=false;v.disablePictureInPicture=true;v.playsInline=true;v.setAttribute('playsinline','');v.setAttribute('webkit-playsinline','');v.preload='auto';
 v.style.cssText='width:100%;height:100%;object-fit:contain;background:#000;pointer-events:none';
 const sk=document.createElement('div');sk.textContent='Tap to skip';sk.style.cssText='position:absolute;right:18px;bottom:12px;color:#e8dcc8;opacity:0;transition:opacity 1s;font:18px "Patrick Hand",system-ui;pointer-events:none';
 w.append(v,sk);ov.append(w);document.body.appendChild(ov);setTimeout(()=>sk.style.opacity='.55',1200);
 let done=false;const end=()=>{if(done)return;done=true;try{v.pause()}catch(e){}ov.remove();INTRO=false;startPlay(false)};
 v.onended=end;v.onerror=end;ov.addEventListener('pointerdown',e=>{e.preventDefault();e.stopPropagation();end()});
 let t0=performance.now(),lastT=-1;const wd=setInterval(()=>{if(done){clearInterval(wd);return}if(v.currentTime!==lastT){lastT=v.currentTime;t0=performance.now()}else if(v.src&&performance.now()-t0>4500){clearInterval(wd);end()}},500);
 const go=()=>{t0=performance.now();const p=v.play();if(p&&p.catch)p.catch(()=>{v.muted=true;const q=v.play();q&&q.catch&&q.catch(end)})};
 const SRC='__INTRO_SRC__';if(SRC.startsWith('data:'))v.src=SRC,go();
 else{let f=false;go0();function go0(){fetch(SRC).then(r=>{if(!r.ok)throw 0;return r.blob()}).then(bl=>{if(done)return;v.src=URL.createObjectURL(new Blob([bl],{type:'video/mp4'}));go()}).catch(()=>{if(done)return;v.src=SRC;go()})}}}
$('bNew').onclick=()=>{if(getSave()){$('hmain').hidden=true;$('cf').hidden=false}else introPlay()};
$('cfYes').onclick=()=>introPlay();
