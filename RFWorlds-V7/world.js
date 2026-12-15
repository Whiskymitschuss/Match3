'use strict';
const $ = (s,p=document)=>p.querySelector(s);
const $$ = (s,p=document)=>[...p.querySelectorAll(s)];
const root=document.documentElement;
const lang=root.lang;
const text=translations[lang];
const pop=$('#pop'), canvas=$('#canvas'), music=$('#music');
const reduce=matchMedia('(prefers-reduced-motion: reduce)');
let current, view, returnFocus;
const prefs={
 get(key){try{return localStorage.getItem('rfworlds-'+key)}catch{return null}},
 set(key,val){try{localStorage.setItem('rfworlds-'+key,val)}catch{}}
};
const nav=$('#nav'),menu=$('#menubtn'),languages=$('details');
function navOpen(yes){
 nav.classList.toggle('open',yes);
 menu.setAttribute('aria-expanded',yes);
}
menu.onclick=()=>{languages.open=false;navOpen(!nav.classList.contains('open'))};
document.addEventListener('click',e=>{
 if(!e.target.closest('#menubtn'))navOpen(false);
 if(!e.target.closest('details'))languages.open=false;
});
const preferred=prefs.get('language');
if(location.pathname==='/'&&!location.hash&&['it','fr','en','es'].includes(preferred))location.replace('/'+preferred+'/');
$$('[data-lang]').forEach(a=>a.onclick=()=>prefs.set('language',a.dataset.lang));
const motion=$('#motion'),sound=$('#sound');
function setMotion(value){
 root.classList.toggle('still',!value);
 root.classList.toggle('override',value&&reduce.matches);
 motion?.setAttribute('aria-pressed',String(value));
 const art=$('.illustration');
 if(art){art.style.setProperty('--x','0px');art.style.setProperty('--y','0px')}
}
setMotion(!reduce.matches);
reduce.addEventListener('change',()=>setMotion(!reduce.matches));
if(motion){
 motion.onclick=()=>{
  const enabled=motion.getAttribute('aria-pressed')!=='true';
  setMotion(enabled);
 };
 const art=$('.illustration'),hero=$('.hero');
 hero.addEventListener('pointermove',e=>{
  if(e.pointerType!=='mouse'||root.classList.contains('still'))return;
  const r=hero.getBoundingClientRect();
  art.style.setProperty('--x',((e.clientX-r.left)/r.width-.5)*12+'px');
  art.style.setProperty('--y',((e.clientY-r.top)/r.height-.5)*8+'px');
 });
 for(let i=0;i<32;i++){
  const spark=document.createElement('i');
  spark.style.cssText='--w:'+(Math.random()*6+2)+'px;--l:'+Math.random()*100+'%;--t:'+(Math.random()*90+12)+'%;--d:'+(3+Math.random()*5)+'s;--delay:-'+Math.random()*8+'s';
  $('#sparks').append(spark);
 }
 music.volume=.25;
 sound.onclick=async()=>{if(!music.paused)music.pause();else await music.play().catch(()=>{sound.title=text.sound})};
 for(const ev of ['play','pause']) music.addEventListener(ev,()=>sound.setAttribute('aria-pressed',String(!music.paused)));
 document.addEventListener('visibilitychange',()=>{if(document.hidden)music.pause()});
}
function face(kind,i){
 const rows=kind==='enemies'?4:3;
 return '<span class="face" aria-hidden="true" style="--sheet:url(/assets/'+kind+'.webp);--rows:'+rows+';--gx:'+(i%5*25)+'%;--gy:'+(Math.floor(i/5)*100/(rows-1))+'%"></span>';
}
function openPop(mode,markup){
 if(!pop.open)returnFocus=document.activeElement;
 view=mode;pop.className=mode;
 canvas.innerHTML=markup;
 if(!pop.open)pop.showModal();
 pop.scrollTop=0;
}
function closePop(){
 const video=$('video',pop);
 if(video)video.pause();
 canvas.replaceChildren();current=null;
 if(returnFocus?.isConnected)returnFocus.focus({preventScroll:true});
}
pop.addEventListener('close',closePop);
$('.dismiss').onclick=()=>pop.close();
pop.addEventListener('click',e=>{
 if(e.target!==pop)return;
 const b=pop.getBoundingClientRect();
 if(e.clientX<b.left||e.clientX>b.right||e.clientY<b.top||e.clientY>b.bottom)pop.close();
});
function movie(clip=false){
 music?.pause();
 $$('main video').forEach(player=>player.pause());
 openPop('moviepop',$('#movie').innerHTML);
 if(clip){
  $('#modal-title',pop).textContent='Mayhem Survivors · Gameplay';
  const player=$('video',pop);
  player.poster='/assets/scrapyard.webp';
  player.src='/assets/arena.mp4';
  player.loop=true;
 }
 $('video',pop).play().catch(()=>{});
}
function beta(){
 openPop('joinpop',$('#beta-box').innerHTML);
}
function profile(kind,pos){
 const list=roster[kind];
 const index=(pos+list.length)%list.length;
 const d=list[index];
 current={kind,index};
 const arena=kind==='arenas';
 const paging=$('#paging').innerHTML;
 let html;
 if(arena){
  const source='/assets/'+d.id+'.webp';
  html='<img alt="'+text.shots+' · '+d.name+'" src="'+source+'"><div class="shotcopy"><div><h2 id="modal-title">'+d.name+'</h2><p>'+text.arena+' '+d.no+' / 10 · '+text.boss+' '+d.boss+'</p></div><a class="textlink" href="'+source+'" download>'+text.download+' ↓</a></div>';
 }else{
  const hero=kind==='heroes',boss=kind==='bosses';
  const desc=lang==='de'?(hero?d.ability.description:d.description):descriptions[lang][kind][d.tile];
  const ability=hero&&lang==='de'?'<h3>'+d.ability.name+'</h3>':'';
  const vals=hero?[[text.weapon,d.weapon_name],['HP',d.hp],[text.speed,d.speed]]:boss?[[text.wave,d.wave],[d.arena&&d.wave===10?text.arena:'',d.wave===10?roster.arenas.find(a=>a.id===d.id)?.name||'':'']]:[];
  const stats=vals.filter(v=>v[1]).map(([k,v])=>'<span><small>'+k+'</small>'+v+'</span>').join('');
  const save='<button class="saveart" title="'+text.portrait+' · '+text.download+'" aria-label="'+text.portrait+' · '+text.download+'"><svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"><path d="M12 3v12m-5-5 5 5 5-5M4 16v5h16v-5"/></svg></button>';
  const hint=hero?'<p class="hint">'+(['bruiser','sparky'].includes(d.id)?text.free:text.unlock)+'</p>':'';
  html='<article class="profile"><div class="art">'+face(kind,d.tile)+save+'<img class="sprite" width="512" height="512" alt="'+d.name+' · In-game" src="'+d.image+'"></div><div class="bio"><div class="eyebrow">'+text[kind]+'</div><h2 id="modal-title">'+d.name+'</h2><div class="stats">'+(stats||text.enemies+' / '+String(index+1).padStart(2,'0'))+'</div>'+ability+'<p>'+desc+'</p>'+hint+'</div></article>';
 }
 const lastButton=pop.open&&document.activeElement?.classList.contains('arrow')?(document.activeElement.classList.contains('back')?'.back':'.next'):'';
 openPop(arena?'shotpop':'castpop',html+paging);
 if(!arena)$('.saveart',canvas).onclick=()=>saveArt(kind,d);
 $('.pager span').textContent=(index+1)+' / '+list.length;
 $('.pager .back').onclick=()=>profile(kind,index-1);
 $('.pager .next').onclick=()=>profile(kind,index+1);
 if(lastButton)$(lastButton,canvas).focus({preventScroll:true});
}
// Export the same individual portrait used in the character rail.
async function saveArt(kind,d){
 const source=new Image();
 source.src='/assets/'+kind+'.webp';
 await source.decode();
 const w=source.width/5,h=source.height/(kind==='enemies'?4:3);
 const output=document.createElement('canvas');
 output.width=output.height=Math.floor(Math.min(w,h))-5;
 output.getContext('2d').drawImage(source,d.tile%5*w+2.5,Math.floor(d.tile/5)*h+2.5,w-5,h-5,0,0,output.width,output.height);
 output.toBlob(blob=>{
  if(!blob)return;
  const file=URL.createObjectURL(blob);
  const a=document.createElement('a');
  a.download='Mayhem-Survivors-'+d.id+'.png';a.href=file;a.click();
  setTimeout(()=>URL.revokeObjectURL(file),20000);
 });
}
let startPoint=null;
canvas.addEventListener('touchstart',e=>{startPoint=e.touches.length===1?e.touches[0]:null},{passive:true});
canvas.addEventListener('touchend',e=>{
 if(!current||!startPoint||e.touches.length)return;
 const dx=e.changedTouches[0].clientX-startPoint.clientX,dy=e.changedTouches[0].clientY-startPoint.clientY;
 if(Math.abs(dx)>60&&Math.abs(dx)>Math.abs(dy)*1.5)profile(current.kind,current.index-Math.sign(dx));
 startPoint=null;
},{passive:true});
document.addEventListener('keydown',e=>{
 if(e.key==='Escape'){navOpen(false);languages.open=false}
 if(!pop.open||!current||!['ArrowRight','ArrowLeft'].includes(e.key))return;
 e.preventDefault();profile(current.kind,current.index+(e.key==='ArrowRight'?1:-1));
});
document.addEventListener('click',e=>{
 const target=e.target.closest('button');
 if(!target)return;
 if(target.hasAttribute('data-beta'))beta();
 if(target.hasAttribute('data-clip'))movie(true);
 if(target.hasAttribute('data-trailer'))movie();
 if(target.dataset.series)profile(target.dataset.series,+target.dataset.pos);
});
const rosterRail=$('#roster');
function cards(series){
 $$('.tabs button').forEach(b=>b.setAttribute('aria-pressed',String(b.dataset.tab===series)));
 rosterRail.innerHTML=roster[series].map((d,i)=>'<button data-series="'+series+'" data-pos="'+i+'" style="--wait:'+Math.min(5,i)*40+'ms" class="portrait'+(d.name.length>9?' long':'')+'">'+face(series,d.tile)+'<strong>'+d.name+'</strong></button>').join('');
 rosterRail.scrollLeft=0;
 syncRail();
}
function syncRail(){
 if(!rosterRail||!rosterRail.firstChild)return;
 const rail=rosterRail,step=rail.children[1].offsetLeft-rail.children[0].offsetLeft;
 const percent=Math.max(0,Math.min(1,rail.scrollLeft/(rail.scrollWidth-rail.clientWidth||1)));
 const bar=$('.track i');
 const width=100*rail.clientWidth/rail.scrollWidth;
 bar.style.width=width+'%';bar.style.marginLeft=(100-width)*percent+'%';
 const first=Math.round(rail.scrollLeft/step)+1;
 const last=Math.min(rail.children.length,first+Math.round(rail.clientWidth/step)-1);
 $('.roster-base output').textContent=first+'–'+last+' / '+rail.children.length;
}
if(rosterRail){
 cards('heroes');
 $$('[data-tab]').forEach(b=>b.onclick=()=>cards(b.dataset.tab));
 rosterRail.addEventListener('scroll',syncRail,{passive:true});
 window.addEventListener('resize',syncRail);
}
$$('.rail').forEach(rail=>{
 const section=rail.closest('section');
 for(let sign of [-1,1]){
  $(sign===1?'.next':'.back',section).onclick=()=>{
   const limit=rail.scrollWidth-rail.clientWidth;
   const step=rail.children[1].offsetLeft-rail.children[0].offsetLeft;
   const jump=rail===rosterRail?Math.max(1,Math.floor(rail.clientWidth/step)):1;
   let left=rail.scrollLeft+sign*step*jump;
   if(sign===1&&rail.scrollLeft>=limit-2)left=0;
   if(sign===-1&&rail.scrollLeft<=2)left=limit;
   rail.scrollTo({left,behavior:root.classList.contains('still')?'instant':'smooth'});
  };
 }
});
if('IntersectionObserver' in window){
 const sections=new IntersectionObserver(entries=>{
  entries.forEach(e=>{
   if(!e.isIntersecting)return;
   e.target.classList.add('inview');sections.unobserve(e.target);
  });
 },{threshold:.04});
 $$('.band,.recruit,.timeline,.grid').forEach(s=>{if(s.getBoundingClientRect().top>=innerHeight)sections.observe(s)});
 const scrollNav=new IntersectionObserver(()=>{
  const hero=$('.hero');
  if(!hero||document.body.dataset.page!=='index')return;
  const section=['#gameplay','#characters'].find(id=>{const box=$(id).getBoundingClientRect();return box.top<innerHeight*.45&&box.bottom>innerHeight*.45});
  $$('nav a').forEach((a,i)=>{if(section?a.hash===section:i===0&&hero.getBoundingClientRect().bottom>100)a.setAttribute('aria-current','location');else a.removeAttribute('aria-current')});
 },{threshold:[0,.2,.4,.6,.8,1]});
 $$('.hero,#characters,#gameplay').forEach(el=>scrollNav.observe(el));
}
if(location.hash==='#trailer'&&$('.hero'))movie();
if(location.hash==='#beta')beta();
if(location.hash==='#news')location.replace((lang==='de'?'/':'/'+lang+'/')+'news.html');
