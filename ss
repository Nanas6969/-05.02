<!DOCTYPE html>
<html lang="ru">
<head>
<meta charset="UTF-8">
<style>
.w{font-family:'Trebuchet MS',sans-serif;width:340px;padding:16px;border-radius:22px;background:linear-gradient(180deg,#3b82f6,#1d4ed8);color:#fff;box-shadow:0 12px 30px rgba(0,0,0,.4);text-align:center;user-select:none;border:3px solid #facc15}
.h{display:flex;justify-content:space-between;align-items:center;margin-bottom:10px;font-size:15px;font-weight:900;text-shadow:1px 2px 0 #1e3a8a}
.badges{display:flex;gap:6px}
.s{background:#1e3a8a;padding:4px 10px;border-radius:12px;color:#facc15;border:2px solid #facc15;font-size:13px}
.b{width:308px;height:360px;margin:0 auto;border-radius:16px;overflow:hidden;position:relative;border:3px solid #fff;box-shadow:inset 0 0 15px rgba(0,0,0,.3)}
canvas{display:block;width:100%;height:100%}
.o{position:absolute;inset:0;background:rgba(30,58,138,.78);backdrop-filter:blur(2px);display:flex;flex-direction:column;justify-content:center;align-items:center;z-index:10}
.o h3{margin:0 0 8px;font-size:22px;color:#facc15;text-shadow:2px 2px 0 #991b1b}
.o p{margin:0 0 16px;font-size:13px;color:#fff;padding:0 16px;font-weight:700}
.btn{padding:11px 26px;border:3px solid #fff;border-radius:14px;background:linear-gradient(180deg,#ef4444,#b91c1c);color:#fff;font-weight:900;cursor:pointer;font-size:15px;box-shadow:0 5px 0 #7f1d1d}
.btn:active{transform:translateY(3px);box-shadow:0 2px 0 #7f1d1d}
.hint{font-size:12px;color:#dbeafe;margin-top:10px;font-weight:700}
</style>
</head>
<body>
<div class="w">
  <div class="h"><span>🍄 ЧЕРНЫЙ Перехват</span><div class="badges"><span class="s">🪙 <span id="cn">0</span></span><span class="s"><span id="sc">0</span> м</span></div></div>
  <div class="b">
    <canvas id="c" width="308" height="360"></canvas>
    <div class="o" id="ov"><h3 id="tt">Гонка начинается!</h3><p id="sb">Уходи на карте от фургона «ФМС», собирай монетки и объезжай трубы!</p><button class="btn" id="btn">СТАРТ!</button></div>
  </div>
  <div class="hint">Управление: ← / → или клик по краям экрана</div>
</div>
<script>
const c=document.getElementById('c'),x=c.getContext('2d'),ov=document.getElementById('ov'),tt=document.getElementById('tt'),sb=document.getElementById('sb'),btn=document.getElementById('btn'),sc=document.getElementById('sc'),cn=document.getElementById('cn'),W=308,H=360,HY=108;
let lane=1,px=0,vx=0,tilt=0,items=new Array(),run=false,spd=0.015,dist=0,coins=0,off=0,st=0,tk=0;
function proj(u,z){const s=0.14+Math.pow(z,1.55)*0.86;return{x:W/2+u*(W*0.44)*s,y:HY+Math.pow(z,1.35)*(H-HY),s:s}}
function draw(){
  const sky=x.createLinearGradient(0,0,0,HY);sky.addColorStop(0,'#38bdf8');sky.addColorStop(1,'#bae6fd');x.fillStyle=sky;x.fillRect(0,0,W,HY);
  x.fillStyle='#fff';const cx1=(tk*0.2)%(W+80)-40;x.beginPath();x.arc(cx1,35,14,0,7);x.arc(cx1+14,32,18,0,7);x.arc(cx1+30,36,13,0,7);x.fill();
  const cx2=(tk*0.12+160)%(W+80)-40;x.beginPath();x.arc(cx2,55,11,0,7);x.arc(cx2+12,52,14,0,7);x.arc(cx2+24,55,10,0,7);x.fill();
  x.fillStyle='#22c55e';x.beginPath();x.arc(55,HY+12,48,Math.PI,0);x.arc(165,HY+18,62,Math.PI,0);x.arc(270,HY+10,45,Math.PI,0);x.fill();
  x.fillStyle='#16a34a';x.beginPath();x.arc(110,HY+15,38,Math.PI,0);x.arc(225,HY+15,42,Math.PI,0);x.fill();
  const gnd=x.createLinearGradient(0,HY,0,H);gnd.addColorStop(0,'#4ade80');gnd.addColorStop(1,'#16a34a');x.fillStyle=gnd;x.fillRect(0,HY,W,H-HY);
  const tL=proj(-1.15,0),tR=proj(1.15,0),bL=proj(-1.15,1),bR=proj(1.15,1);x.fillStyle='#475569';x.beginPath();x.moveTo(tL.x,tL.y);x.lineTo(tR.x,tR.y);x.lineTo(bR.x,bR.y);x.lineTo(bL.x,bL.y);x.fill();
  for(let i=0;i<16;i++){
    const z1=((i+off)%16)/16,z2=Math.min(1,z1+0.032);if(z2<=z1)continue;
    const p1L=proj(-1.14,z1),p2L=proj(-1.14,z2),p1R=proj(1.14,z1),p2R=proj(1.14,z2);
    x.strokeStyle=i%2===0?'#ef4444':'#ffffff';x.lineWidth=Math.max(3,8*p1L.s);x.beginPath();x.moveTo(p1L.x,p1L.y);x.lineTo(p2L.x,p2L.y);x.moveTo(p1R.x,p1R.y);x.lineTo(p2R.x,p2R.y);x.stroke();
    const d1a=proj(-0.37,z1),d1b=proj(-0.37,z2),d2a=proj(0.37,z1),d2b=proj(0.37,z2);
    x.strokeStyle='#facc15';x.lineWidth=Math.max(1.5,4*d1a.s);x.beginPath();x.moveTo(d1a.x,d1a.y);x.lineTo(d1b.x,d1b.y);x.moveTo(d2a.x,d2a.y);x.lineTo(d2b.x,d2b.y);x.stroke();
  }
  items.sort((a,b)=>a.z-b.z);
  items.forEach(o=>{
    const p=proj((o.l-1)*0.72,o.z);
    if(o.t==='pipe'){
      const pw=56*p.s,ph=52*p.s;x.fillStyle='rgba(0,0,0,0.3)';x.beginPath();x.ellipse(p.x,p.y,pw*0.6,6*p.s,0,0,7);x.fill();
      const pg=x.createLinearGradient(p.x-pw/2,0,p.x+pw/2,0);pg.addColorStop(0,'#15803d');pg.addColorStop(0.35,'#4ade80');pg.addColorStop(1,'#14532d');
      x.fillStyle=pg;x.fillRect(p.x-pw*0.42,p.y-ph,pw*0.84,ph);x.fillRect(p.x-pw*0.52,p.y-ph,pw*1.04,ph*0.28);
      x.strokeStyle='#052e16';x.lineWidth=1.5;x.strokeRect(p.x-pw*0.42,p.y-ph,pw*0.84,ph);x.strokeRect(p.x-pw*0.52,p.y-ph,pw*1.04,ph*0.28);
    }else{
      const cw=26*p.s*Math.abs(Math.cos(tk*0.12)),ch=32*p.s,fy=p.y-18*p.s+Math.sin(tk*0.15)*4*p.s;
      x.fillStyle='rgba(0,0,0,0.25)';x.beginPath();x.ellipse(p.x,p.y,14*p.s,4*p.s,0,0,7);x.fill();
      x.fillStyle='#facc15';x.strokeStyle='#b45309';x.lineWidth=2;x.beginPath();x.ellipse(p.x,fy,Math.max(3,cw/2),ch/2,0,0,7);x.fill();x.stroke();
    }
  });
  const pp=proj(px,0.72),kw=82*pp.s,kh=46*pp.s;x.save();x.translate(pp.x,pp.y);x.rotate(tilt*0.09);
  x.fillStyle='rgba(0,0,0,0.35)';x.beginPath();x.ellipse(0,0,kw*0.58,8*pp.s,0,0,7);x.fill();
  x.fillStyle='#1e293b';x.fillRect(-kw*0.54,-kh*0.38,kw*0.22,kh*0.42);x.fillRect(kw*0.32,-kh*0.38,kw*0.22,kh*0.42);
  x.fillStyle='#ef4444';x.fillRect(-kw*0.42,-kh*0.52,kw*0.84,kh*0.35);x.fillStyle='#fff';x.fillRect(-kw*0.36,-kh*0.42,kw*0.72,kh*0.12);
  x.fillStyle='#94a3b8';x.fillRect(-kw*0.28,-kh*0.68,kw*0.1,kh*0.25);x.fillRect(kw*0.18,-kh*0.68,kw*0.1,kh*0.25);
  x.fillStyle='#2563eb';x.fillRect(-kw*0.22,-kh*0.85,kw*0.44,kh*0.35);
  x.fillStyle='#fed7aa';x.beginPath();x.arc(0,-kh*0.98,kw*0.18,0,7);x.fill();
  x.fillStyle='#dc2626';x.beginPath();x.arc(0,-kh*1.05,kw*0.19,Math.PI,0);x.fill();x.restore();
  const vp=proj(vx,0.93),vw=104*vp.s,vh=76*vp.s,by=vp.y+Math.sin(tk*0.25)*2.5;
  x.fillStyle='rgba(0,0,0,0.35)';x.beginPath();x.ellipse(vp.x,vp.y,vw*0.58,9*vp.s,0,0,7);x.fill();
  x.fillStyle='#1e293b';x.fillRect(vp.x-vw*0.5,by-vh*0.22,vw*0.18,vh*0.26);x.fillRect(vp.x+vw*0.32,by-vh*0.22,vw*0.18,vh*0.26);
  x.fillStyle='#fff';x.strokeStyle='#1e293b';x.lineWidth=2;x.fillRect(vp.x-vw/2,by-vh,vw,vh*0.85);x.strokeRect(vp.x-vw/2,by-vh,vw,vh*0.85);
  x.fillStyle='#f59e0b';x.fillRect(vp.x-vw/2+1,by-vh*0.52,vw-2,vh*0.24);
  x.fillStyle='#facc15';x.fillRect(vp.x-vw*0.42,by-vh*0.92,vw*0.84,vh*0.34);x.strokeStyle='#78350f';x.strokeRect(vp.x-vw*0.42,by-vh*0.92,vw*0.84,vh*0.34);
  x.fillStyle='#090d16';x.font='900 '+Math.floor(18*vp.s)+'px sans-serif';x.textAlign='center';x.textBaseline='middle';x.fillText('ФМС',vp.x,by-vh*0.74);
  const on=Math.sin(tk*0.22)>0;x.fillStyle=on?'#ef4444':'#7f1d1d';x.fillRect(vp.x-vw*0.35,by-vh*1.08,vw*0.22,vh*0.09);
  x.fillStyle=!on?'#facc15':'#78350f';x.fillRect(vp.x+vw*0.13,by-vh*1.08,vw*0.22,vh*0.09);
}
function start(){items=new Array();lane=1;px=0;vx=0;tilt=0;spd=0.015;dist=0;coins=0;st=0;sc.textContent='0';cn.textContent='0';ov.style.display='none';run=true}
function loop(){
  requestAnimationFrame(loop);tk++;
  if(run){
    off=(off+spd*14)%16;dist+=spd*45;sc.textContent=Math.floor(dist);spd+=0.000004;
    const target=(lane-1)*0.72;tilt=(target-px)*2.5;px+=(target-px)*0.18;vx+=(px-vx)*0.075;
    if(++st>Math.max(25,Math.floor(52-spd*1100))){items.push({l:Math.floor(Math.random()*3),z:0.02,t:Math.random()<0.38?'coin':'pipe'});st=0}
    for(let i=items.length-1;i>=0;i--){
      items[i].z+=spd*(0.4+items[i].z*1.1);
      if(items[i].l===lane&&items[i].z>0.66&&items[i].z<0.77){
        if(items[i].t==='coin'){coins++;cn.textContent=coins;items.splice(i,1);continue}
        else{run=false;tt.textContent='Финиш! ПИЗДУЙ ДОМОЙ!';sb.textContent='Дистанция: '+Math.floor(dist)+' м • Монет: '+coins;btn.textContent='Ещё узбек!';ov.style.display='flex';break}
      }
      if(items[i].z>1.05)items.splice(i,1);
    }
  }
  draw();
}
document.addEventListener('keydown',e=>{if(run&&e.key==='ArrowLeft'&&lane>0)lane--;if(run&&e.key==='ArrowRight'&&lane<2)lane++});
c.addEventListener('click',e=>{if(!run)return;const r=c.getBoundingClientRect();if(e.clientX-r.left<r.width/2&&lane>0)lane--;else if(lane<2)lane++});
btn.addEventListener('click',start);draw();loop();
</script>
</body>
</html>
