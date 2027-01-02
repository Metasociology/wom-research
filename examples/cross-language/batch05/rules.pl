use strict;use warnings FATAL=>'all';use Kit;use Args;use Math::BigInt;
# The number as written, in units of 1e-330.
sub units {my($p,@d)=written($_[0]);Math::BigInt->new(($_[0]<0?'-':'').join('',reverse @d).'0'x(330+$p))}
run(
'C07.moves'=>sub{my($f,$g)=arity(shift,2);my $age=maybe($g,\&str);my $seen=!defined $age;my %total;
 for(rows($f,4)){my($p,$q,$o)=map {str($_)} @$_[0..2];my $n=whole($_->[3]);$total{$_}//=[0,0] for $p,$q;next if defined $age&&$o ne $age;$seen=1;next if $p eq $q;$total{$q}[0]+=$n;$total{$p}[1]+=$n}
 need($seen);[map {my($i,$o)=@{$total{$_}};[S($_),I($i),I($o),I($i-$o)]} by_text(keys %total)]},
'C07.position'=>sub{my($t)=arity(shift,1);my @r=keyed($t,4);need(@r>0);my @n=map {[map {whole($_)} @$_[1..3]]} @r;my @who=heads(@r);
 my @lead=map {my $k=$_;my($top)=sort {$b<=>$a} map {$_->[$k]} @n;[map {S($_)} by_text(map {$who[$_]} grep {$n[$_][$k]==$top} 0..$#n)]} 0..2;
 O(residents=>$lead[0],arrivals=>$lead[1],departures=>$lead[2],net=>[map {[S($who[$_]),I($n[$_][1]-$n[$_][2])]} 0..$#n])},
'C09.composition'=>sub{my($r)=arity(shift,1);compare(map {[str($_->[2]),1-bit($_->[1]),bit($_->[3])]} keyed($r,4))},
'C09.pathway'=>sub{my($x,$z,$y)=map {number($_,-1,1)} arity(shift,3);need(abs($x)<1);
 # Near one the differences lose their digits in floats. They are taken from the numbers as written and rounded once.
 my($a1,$b1,$c1,$one,$slack)=map {units($_)} $x,$y,$z,1,1e-12;need($one*($one*$one-$a1*$a1-$b1*$b1-$c1*$c1+$one*$slack)+2*$a1*$b1*$c1>=0);
 my $rest=exact(1,1,$x,-$x);my $second=exact($y,1,$x,-$z)/$rest;O(direct=>R(exact($z,1,$x,-$y)/$rest),second=>R($second),through=>R($x*$second))},
);
