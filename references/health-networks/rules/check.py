# SPDX-License-Identifier: Apache-2.0
"""A single UTF-8 JSON Lines set for comparing existing ports. No grammar decisions."""
from pathlib import Path
from collections import Counter
import json,csv,math,subprocess,sys,runpy,io
BASE=Path(__file__).resolve().parent

def read(name):return (BASE/name).read_text(encoding='utf-8-sig')
def rows(name):return list(csv.DictReader(io.StringIO(read(name)),delimiter='\t'))
def encode(x):return json.dumps(x,ensure_ascii=False,separators=(',',':'),allow_nan=False)
def tagged(v):
    if v in ('!invalid','invalid'):return {'state':'invalid'}
    if v is None:return {'state':'unresolved'}
    return {'state':'value','value':v}
def equal(a,b):
    if type(b) in (float,int):
        return type(a) in (int,float) and math.isclose(a,b,rel_tol=1e-10,abs_tol=1e-10)
    if isinstance(b,list):
        return isinstance(a,list) and len(a)==len(b) and all(equal(x,y) for x,y in zip(a,b))
    if isinstance(b,dict):
        return isinstance(a,dict) and a.keys()==b.keys() and all(equal(a[k],b[k]) for k in a)
    return type(a)==type(b) and a==b

def pyanswer(g,mod,name,inputs):
    if g in ('a','c'):return mod['evaluate'](name,inputs)
    try:return mod[name](*inputs)
    except ValueError as err:
        if g=='b' and str(err)=='invalid observation':return '!invalid'
        raise

def jsanswers(g,tasks):
    if g=='b':
        args=['node','--input-type=module','-e',"""
import {readFileSync} from 'node:fs';
import * as f from './rules.mjs';
const requests=JSON.parse(readFileSync(0,'utf8'));
console.log(JSON.stringify(requests.map(([name,args])=>{
  try {
    const v=f[name](...args);
    if (v===undefined) throw Error(name);
    return v;
  } catch(e){
    if(e instanceof RangeError && e.message==='invalid observation')return '!invalid';
    throw e;
  }
}),(k,v)=>{if(typeof v==='number'&&!Number.isFinite(v))throw Error('not finite');return v}));
"""]
    else:
        args=['node','rules.mjs']+(['--check'] if g=='d' else [])
    return json.loads(subprocess.check_output(args,cwd=BASE/g,input=encode(tasks).encode('utf8'),timeout=35))


def boundary_cases():
    # All identifiers are synthetic. Compare each slot through both JSON entry points.
    data=json.loads(read('input-boundaries.json'))
    blanks=data['blank_codepoints']
    assert blanks==[*range(9,14),*range(28,33),133,160,5760,*range(8192,8203),
                    8232,8233,8239,8287,12288,65279]
    refs={row['rule']:row['locator'] for row in rows('coverage.tsv')}
    assert data['locations']=={rule:refs[rule] for rule in
                               ('H25.cut','H27.providers','H28.daily','H30.outside')}
    cases=data['examples'][:]
    assert len(cases)==6
    for marker in ['']+[chr(code) for code in blanks]:
        cases.extend([
            ['H27.providers',[[marker],[],[]],None],
            ['H27.providers',[[],[marker],[]],None],
            ['H27.providers',[['p'],[],[marker]],[1,0,None,None,None]],
            ['H28.daily',[[[marker,True,False]]],None],
            ['H30.outside',[[marker],[],False],None],
            ['H30.outside',[[],[marker],False],None],
        ])
    inputs=[[rule,args] for rule,args,_ in cases]
    assert len(inputs)==len(set(map(encode,inputs)))==192
    commands=([sys.executable,'-I','-B','rules.py'],['node','rules.mjs'])
    for cmd in commands:
        result=subprocess.check_output(cmd,cwd=BASE/'c',input=json.dumps(inputs,ensure_ascii=True).encode('ascii'),timeout=35)
        for (rule,args,expected),got in zip(cases,json.loads(result),strict=True):
            assert equal(got,expected),(rule,ascii(args),expected,got)
    print('192 additional boundary cases in Python and JavaScript')



def main():
    if not __debug__:raise SystemExit('Assertions must be enabled')
    rules=rows('coverage.tsv')
    works={r['id'] for r in rows('../works.tsv')}
    by_key={(r['group'],r['rule']):r for r in rules}
    data=[json.loads(s) for s in read('examples.jsonl').splitlines()]
    assert len(data)==len({x['case_id'] for x in data})==573
    assert len(rules)==len(by_key)==87 and len({r['study'] for r in rules})==31
    assert Counter((x['group'],x['rule']) for x in data)=={k:int(v['cases']) for k,v in by_key.items()}
    for g in 'abcd':
        group=[x for x in data if x['group']==g]
        mod=runpy.run_path(str(BASE/g/'rules.py'))
        out=jsanswers(g,[[x['rule'],x['args']] for x in group])
        for x,js in zip(group,out,strict=True):
            key=x['rule']
            ref=by_key[g,key]
            assert x['study']==ref['study'] and x['study'] in works
            assert x['source_level']==ref['source_for_rule']
            py=pyanswer(g,mod,key,x['args'])
            assert equal(tagged(py),x['expected']) and equal(tagged(js),x['expected']), x['case_id']
    assert not equal(True,1) and not equal(False,0) and not equal(None,False)
    boundary_cases()
    print('87 paired rules, 573 shared cases in Python and JavaScript')

if __name__=='__main__':main()
