// Draw the record, interference lines and cover locally, even offline.
(()=>{
const disk=document.getElementById('vinyl'), c=disk.getContext('2d')
let seed=17
function rand(){seed=(seed*16807)%2147483647;return seed/2147483647}
const pi=Math.PI, tau=2*pi
c.translate(540,540)
function disc(r,color,stroke,width=1){
 c.beginPath();c.arc(0,0,r,0,tau)
 if(color){c.fillStyle=color;c.fill()}
 if(stroke){c.strokeStyle=stroke;c.lineWidth=width;c.stroke()}
}
function gradient(g,stops){stops.forEach((v,i)=>g.addColorStop(i/(stops.length-1),v));return g}
disc(539,'#151729','#4c536a',2)
const gloss=gradient(c.createConicGradient(.35,0,0),['#090c17','#191c2b','#434855','#131621','#070911','#101321','#292c3c','#626572','#343745','#0f1421','#080a13','#171b29','#45495a','#1a1f2a','#0b0e17','#151722','#333745','#636875','#3a3d4e','#0e1220','#090c17'])
disc(535,gloss,'#797d8a',2)
for(let i=529;i>202;i-=1.6+rand()*1.8){
 disc(i,null,'rgba(0,1,12,'+(.24+rand()*.44)+')',1.6)
 disc(i-1.2,null,'rgba(209,222,255,'+(.03+rand()*.16)+')',.8)
}
for(let i of [526,463,397,329,266,211]){
 disc(i,null,'#070917ab',5);disc(i-3,null,'#c4ccdb61',1)
}
disc(204,gloss,'#080914',4);disc(182,null,'#d4def853',2)
disc(176,gradient(c.createLinearGradient(-75,-150,90,160),['#73aaff','#3268ff','#163fda']),'#09143b',3)
disc(166,null,'#c8e1ff88',1.3)
c.save();c.rotate(-.07)
c.fillStyle='#fff';c.textAlign='center';c.font='italic 800 38px Arial, sans-serif';c.fillText('BlueRoom',0,-56)
c.strokeStyle='white';c.lineWidth=5;c.lineCap='round'
;[10,24,40,22,32,14].forEach((h,i)=>{c.beginPath();c.moveTo(-26+i*10,73-h/2);c.lineTo(-26+i*10,73+h/2);c.stroke()})
c.restore()
disc(22,'#1436be', '#aacaff',1)
disc(15,gradient(c.createLinearGradient(-10,-10,11,11),['#f9faff','#7c869d','#e5ebff','#687597']),'#10182a',2)
const wave=document.getElementById('waves'),w=wave.getContext('2d')
function paint(){
 if(!wave.offsetWidth)return
 const W=wave.width=wave.offsetWidth*2,H=wave.height=wave.offsetHeight*2
 for(let j=0;j<48;j++){
  let k=j/47
  w.beginPath();w.moveTo(0,H*(.52+k*.35))
  w.bezierCurveTo(.25*W,(1.22-k*.48)*H,.36*W,(1.2+k*.12)*H,.55*W,(.51+k*.32)*H)
  w.bezierCurveTo(.72*W,(-.22+k*.31)*H,.74*W,(.19+k*.76)*H,W,(.07+k*.38)*H)
  w.strokeStyle='rgba(255,255,255,'+(.26+.3*k)+')';w.lineWidth=1.4;w.stroke()
 }
}
new ResizeObserver(paint).observe(wave);paint()
const a=document.getElementById('cover').getContext('2d')
a.fillStyle=gradient(a.createLinearGradient(0,0,0,220),['#5372db','#a6bffc','#ffe5e2','#8aa5ed','#2a479e']);a.fillRect(0,0,220,220)
a.fillStyle='#fff0cf';a.beginPath();a.arc(145,90,19,0,tau);a.fill()
for(let j=0;j<6;j++){
 a.beginPath();a.moveTo(0,220)
 for(let i=0;i<=220;i++)a.lineTo(i,102+17*j+14*Math.sin(i/46+j*3)+6*Math.sin(i/23+j)+rand()*3)
 a.lineTo(220,220);a.fillStyle=['#9fa7e6','#8392ce','#647cce','#4c65b6','#303f8c','#172957'][j];a.fill()
}
})()
