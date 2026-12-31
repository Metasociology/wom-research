use strict;use warnings FATAL=>'all';use Kit;use Args;
run(
'C23.control'=>sub{my($t)=arity(shift,1);my @r=map {[bit($_->[1]),bit($_->[2])*bit($_->[3]),number($_->[4],0)]} keyed($t,5);
 O(efficacy=>compare(map {[$_->[0],1-$_->[1],$_->[2]]} @r),ties=>compare(map {[$_->[1],1-$_->[0],$_->[2]]} @r))},
'C23.tasks'=>sub{my($t)=arity(shift,1);my(%seen,%m);for(rows($t,3)){my($p,$k)=map {str($_)} @$_[0,1];need(!$seen{$p}{$k}++);$m{$k}//=[];my $b=maybe($_->[2],\&bit);push @{$m{$k}},$b if defined $b}
 [map {[S($_),R(mean(@{$m{$_}})),I(scalar @{$m{$_}})]} by_text(keys %m)]},
'C23.places'=>sub{my($e,$t)=arity(shift,2);my @r=keyed($t,2);my @names=heads(@r);my @size=map {whole($_->[1])} @r;need(!grep {!$_} @size);my @n=map {[0,0]} @r;
 for(rows($e,2)){my($h,$p)=map {at_name(\@names,$_)} @$_;$n[$p][0]++;$n[$h][1]++}[map {my $i=$_;[S($names[$i]),map {R($_/$size[$i])} @{$n[$i]}]} 0..$#r]},
'C23.feedback'=>sub{my @x=arity(shift,6);my $n=count(pop @x,50);need($n>0);my($d,$c,$t,$f,$back)=map {number($_,-10,10)} @x;
 # Two paths that cancel must leave nothing, since later periods multiply what is left.
 my $whole=exact($c,1,$t,$f);my $first=$whole*$d;my $r=$f*$back;my $g=0;my(@e,@y);for(1..$n){push @e,R($t*$d+$back*($first*$g));$g=1+$r*$g;push @y,R($first*$g)}
 O(efficacy=>\@e,violence=>\@y,mediated=>R($first==0?undef:exact($t,$f)/$whole))},
);
