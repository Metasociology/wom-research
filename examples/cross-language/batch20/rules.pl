use strict;use warnings FATAL=>'all';use Kit;use Args;
sub part {my($n,$d)=@_;$d?R($n/$d):undef}
sub tied_ {my($g,$i,$j)=@_;$g->[$i]{$j}?1:0}
run(
'R07.kin'=>sub{my($t)=arity(shift,1);my %n=map {$_=>0} 'none','not asked','refused','helped','';for(keyed($t,2)){my $s=maybe($_->[1],\&str)//'';need(exists $n{$s});$n{$s}++}
 O(none=>I($n{none}),notAsked=>I($n{'not asked'}),refused=>I($n{refused}),helped=>I($n{helped}),unknown=>I($n{''}),helpedIfAsked=>part($n{helped},$n{helped}+$n{refused}))},
'R07.disposable'=>sub{my @v=arity(shift,8);my @b=map {maybe($_,\&bit)//'?'} @v[0..4];my($start,$seen)=(number($v[5]),number($v[7]));my $end=maybe($v[6],\&number);need($start<=$seen&&(!defined $end||$start<=$end&&$end<=$seen));
 my($first,$last)=(join('',@b[0..3]),join('',@b[1..4]));O(candidate=>$first=~/0/?B(0):$first=~/\?/?undef:B(1),days=>R(($end//$seen)-$start),ended=>B(defined $end),apart=>$last=~/0/&&$last=~/1/?B(1):$last=~/\?/?undef:B(0))},
'R08.baselines'=>sub{my($t,$u)=arity(shift,2);my @r=keyed($t,3);my @c=map {[str($_->[1]),str($_->[2])]} @r;my $g=graph([heads(@r)],[rows($u,2)]);my @n=map {[0,0,0,0]} 0,1;my $crossing=0;
 for my $i(0..$#c){for my $j(0..$i-1){my $same=$c[$i][0] eq $c[$j][0]?1:0;my $unit=$c[$i][1] eq $c[$j][1];my $tie=tied_($g,$i,$j);$crossing++ if $tie&&!$unit;for my $n($unit?@n:$n[0]){$n->[0]+=$same*$tie;$n->[1]+=$tie;$n->[2]+=$same;$n->[3]++}}}
 my @z=map {my($p,$q,$s,$m)=@$_;O(observed=>part($p,$q),expected=>part($s,$m),excess=>$q?R($p/$q-$s/$m):undef)} @n;O(whole=>$z[0],within=>$z[1],crossing=>I($crossing))},
'R08.consolidation'=>sub{my($t)=arity(shift,1);compare(map {[bit($_->[1]),1-bit($_->[0]),bit($_->[2])]} rows($t,3))},
'R08.turnover'=>sub{my($t)=arity(shift,1);my @n=(0)x4;$n[2*bit($_->[0])+bit($_->[1])]++ for rows($t,2);O(formed=>part($n[2]+$n[3],$n[0]+$n[1]+$n[2]+$n[3]),remaining=>part($n[2],$n[0]+$n[2]),endedSame=>part($n[3],$n[2]+$n[3]),endedDifferent=>part($n[1],$n[0]+$n[1]))},
'R22.formation'=>sub{my($t,$f,$l)=arity(shift,3);my @r=keyed($t,2);my @who=heads(@r);my($old,$new)=map {graph(\@who,[rows($_,2)],1)} $f,$l;my @n=map {[0,0,0,0]} 0,1;
 for my $i(0..$#r){my $h=bit($r[$i][1]);for my $j(0..$#r){$n[$h][2*tied_($old,$i,$j)+tied_($new,$i,$j)]++ if $i!=$j}}my @z=map {O(formed=>part($_->[1],$_->[0]+$_->[1]),kept=>part($_->[3],$_->[2]+$_->[3]))} @n;O(high=>$z[1],low=>$z[0])},
'R22.synthesis'=>sub{my($t,$c,$m)=arity(shift,3);my($trait,$measure)=(str($c),str($m));my(%seen,%studies);my %n=('+'=>0,'-'=>0,ns=>0);
 for(rows($t,5)){my($s,$p,$q,$w,$z)=map {str($_)} @$_;need(exists $n{$z}&&!$seen{$s}{$p}{$q}{$w}++);if($q eq $trait&&$w eq $measure){$n{$z}++;$studies{$s}=1}}
 my($plus,$minus,$ns)=@n{'+','-','ns'};O(studies=>I(scalar keys %studies),positive=>I($plus),negative=>I($minus),ns=>I($ns),reading=>S($plus&&$minus?'conflicting':!$plus&&!$minus?($ns?'not significant':'not assessed'):$ns?'mixed':$plus?'positive':'negative'))},
);
