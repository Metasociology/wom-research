// SPDX-License-Identifier: Apache-2.0
export function evaluate([name,args]){
  const [a,b,c]=args
  switch(name){
    case 'orientation':
      if (b!==true || !Array.isArray(a) || a.length!==3 || !a.every(Number.isFinite)) return null
      return a.map((x,i)=> Math.sign(i===0?x:-x)===1?'favourable':x===0?'same':'unfavourable')
    case 'rounding':
      if(!args.every(x=>Number.isSafeInteger(x)&&x>=0&&x<=1000000)||b===0) return null
      // Whole numbers, because two ranges can touch in one point.
      return (2*a-1)*20000<=(2*c+1)*(2*b+1) && (2*a+1)*20000>=(2*c-1)*(2*b-1)
    case 'risk':
      if(!Array.isArray(a)||a.length!==2||!a.every(r=>Array.isArray(r)&&r.length===3)) return null
      if(!Number.isSafeInteger(b)||b<=0||!a.flat().every(n=>Number.isSafeInteger(n)&&n>=0&&n<=b))return null
      if (a.flat().reduce((x,y)=>x+y)!==b) return null
      return [a[0][2]+a[1][2],a[1][2],a[0][2]]
    default: throw Error(name)
  }
}
