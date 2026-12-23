// Original electric-piano miniature. Render to PCM on demand, without a network request.
function blueHour() {
 const rate=24000, beat=.75, size=rate*48, out=new Float32Array(size)
 const samples=new Map()
 function note(n,start,gain){
  if(!samples.has(n)){
   const data=new Float32Array(rate*3),f=2*Math.PI*440*2**((n-69)/12)
   for(let i=0;i<data.length;i++){
    const t=i/rate,x=t*f
    data[i]=Math.min(1,t*85)*Math.exp(-1.55*t)*(Math.sin(x+.43*Math.sin(x*2)*Math.exp(-4*t))+.22*Math.sin(x*1.002)+.07*Math.sin(3*x))*Math.min(1,(3-t)*7)
   }
   samples.set(n,data)
  }
  const data=samples.get(n)
  for(let i=0,p=Math.round(start*beat*rate);i<data.length&&p+i<size;i++)out[p+i]+=gain*data[i]
 }
 const chords=[[38,57,61,66,69],[42,57,61,64,71],[35,54,57,62,66],[40,55,59,62,66],[43,59,62,66,69],[42,57,61,64,69],[40,55,59,62,66],[33,55,59,62,64]]
 const tunes=[[78,76,73],[76,73,69],[71,73,78],[76,74,71],[74,76,81],[80,76,73],[71,74,78],[76,73,69]]
 for(let i=0;i<16;i++){
  let b=i*4,k=i===15?0:i%8,H=chords[k]
  note(H[0],b,.27)
  H.slice(1).forEach((n,j)=>note(n,b+j*.035,.097))
  if(i===15)continue
  note(H[1],b+2,.11);note(H[3],b+2.54,.09)
  tunes[k].forEach((n,j)=>note(n,b+[.52,1.5,3][j],.135))
  if(i>7)note(H[4]+12,b+3.53,.064)
 }
 const buf=new ArrayBuffer(44+size*2),d=new DataView(buf)
 const label=(p,s)=>[...s].forEach((c,i)=>d.setUint8(p+i,c.charCodeAt(0)))
 label(0,'RIFF');label(8,'WAVEfmt ');label(36,'data')
 for(let [p,n] of [[4,36+size*2],[16,16],[24,rate],[28,rate*2],[40,size*2]])d.setUint32(p,n,true)
 for(let [p,n] of [[20,1],[22,1],[32,2],[34,16]])d.setUint16(p,n,true)
 for(let i=0;i<size;i++){
  if(i>9000)out[i]+=.19*out[i-9000]
  d.setInt16(44+2*i,Math.tanh(out[i])*29000*Math.min(1,(size-i)/rate),true)
 }
 return new Blob([buf],{type:'audio/wav'})
}
