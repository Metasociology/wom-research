use strict;use warnings FATAL=>'all';use Kit;use Args;
sub chance {1/(1+exp(-$_[0]))}
run(
'C11.gap'=>sub{my($c,$t,$e,$m,$lo,$hi)=map {number($_,-50,50)} arity(shift,6);need($lo<$hi);my @g=map {$e+$m*$_} $lo,$hi;my @z=map {$c+$t*$_} $lo,$hi;
 O(logOdds=>[map {R($_)} @g],probability=>[map {R(chance($z[$_]+$g[$_])-chance($z[$_]))} 0,1])},
'C11.pooled'=>sub{my($t)=arity(shift,1);my @r=map {[str($_->[0]),str($_->[1]),maybe($_->[2],\&number)]} keyed($t,3);
 [map {my($p,$q)=@$_;my @in=grep {$_->[1] eq $q&&defined $_->[2]} @r;[S($p),R(mean(map {$_->[2]} @in)),R(mean(map {$_->[2]} grep {$_->[0] ne $p} @in))]} @r]},
);
