use strict;use warnings FATAL=>'all';use Kit;use Args;
sub ones {my $x=shift;my $k=0;while($x){$x&=$x-1;$k++}$k}
sub marks {my($k,@r)=@_;map {[map {bit($_)} @$_[1..$k]]} @r}
sub part {my($p,$q)=@_;$p+$q?$p/($p+$q):undef}
# Cells are both quit, ego only, alter only, neither.
sub lag {my($k,@pairs)=@_;my @t=(0)x4;for(@pairs){my($e,$m)=@$_;$t[2*$e->[2]+$m->[$k+1]]++ if $e->[1]&&$m->[$k]}O(table=>[map {I($_)} @t],difference=>R(minus(part($t[0],$t[2]),part($t[1],$t[3]))))}
run(
'C12.clustering'=>sub{my($p,$t,$o)=arity(shift,3);my @r=keyed($p,2);my $n=@r;need($n>=1&&$n<=12);my @s=marks(1,@r);my $d=whole($o);need($d>=1);my $g=graph([heads(@r)],[rows($t,2)]);
 my(@near,@size);my $now=0;for my $i(0..$n-1){my $far=steps($g,$i);$near[$i]=0;$far->{$_}==$d&&($near[$i]|=1<<$_) for keys %$far;$size[$i]=ones($near[$i]);$now|=$s[$i][0]<<$i}
 # Whole numbers of contacts, and of those with smokers, for every placement of the same number of smokers.
 my $count=sub{my $set=shift;my($h,$m)=(0,0);for my $i(grep {$set>>$_&1} 0..$n-1){$h+=ones($near[$i]&$set);$m+=$size[$i]}($h,$m)};
 my($h,$m)=$count->($now);return O(observed=>undef,expected=>undef,excess=>undef,asClustered=>undef) unless $m;
 my $k=ones($now);my($as,@x)=(0);for my $set(0..(1<<$n)-1){next if ones($set)!=$k;my($q,$w)=$count->($set);next unless $w;push @x,$q/$w;$as++ if $q*$m>=$h*$w}
 my $e=mean(@x);O(observed=>R($h/$m),expected=>R($e),excess=>$e?R($h/$m/$e-1):undef,asClustered=>R($as/@x))},
'C12.direction'=>sub{my($p,$t)=arity(shift,2);my @r=keyed($p,4);my @s=marks(3,@r);my $g=graph([heads(@r)],[rows($t,2)],1);my(@named,@by,@mutual);
 for my $i(0..$#s){for my $j(sort {$a<=>$b} keys %{$g->[$i]}){if($g->[$j]{$i}){push @mutual,[@s[$i,$j]]}else{push @named,[@s[$i,$j]];push @by,[@s[$j,$i]]}}}
 my $f=sub{O(same=>lag(1,@_),prior=>lag(0,@_))};O(named=>$f->(@named),namedBy=>$f->(@by),mutual=>$f->(@mutual))},
'C12.collective'=>sub{my($p,@t)=arity(shift,3);my @r=keyed($p,3);my $n=@r;need($n>0);my @s=marks(2,@r);my @who=heads(@r);
 my @w=map {my $k=$_;my %in=map {$_=>1} grep {$s[$_][$k]} 0..$n-1;[components(graph(\@who,[rows($t[$k],2)]),\%in)]} 0,1;my($whole,$part)=(0,0);
 for my $c(@{$w[0]}){my $kept=grep {$s[$_][1]} @$c;$whole++ if !$kept;$part++ if $kept&&$kept<@$c}my @z=map {[sort {$a<=>$b} map {scalar @$_} @$_]} @w;
 O(prevalence=>[map {R(total(@$_)/$n)} @z],sizes=>[map {[map {I($_)} @$_]} @z],meanSize=>[map {R(mean(@$_))} @z],whole=>I($whole),partial=>I($part))},
'C12.position'=>sub{my($p,$t)=arity(shift,2);my @r=keyed($p,2);my $n=@r;need($n>=2&&$n<=12);my @s=marks(1,@r);my $g=graph([heads(@r)],[rows($t,2)]);need(keys %{steps($g,0)}==$n);
 # Square A+I again and again. A power of a million separates nearly equal roots.
 my @i=0..$n-1;my @m=map {my $i=$_;[map {$i==$_||$g->[$i]{$_}?1:0} @i]} @i;
 for(1..20){my @q;my $top=0;for my $i(@i){for my $j(@i){my $v=0;$v+=$m[$i][$_]*$m[$_][$j] for @i;$q[$i][$j]=$v;$top=$v if $v>$top}}@m=map {[map {$_/$top} @$_]} @q}
 my($top)=sort {$b<=>$a} map {$_->[0]} @m;my $of=sub{my $k=shift;mean(map {$m[$_][0]/$top} grep {$s[$_][0]==$k} @i)};O(smokers=>R($of->(1)),others=>R($of->(0)),difference=>R(minus($of->(1),$of->(0))))},
'C12.explanations'=>sub{my($m,$o)=arity(shift,2);my $k=str($m);need($k=~/\A(selection|shared|influence)\z/);my $e=number($o,0,.5);
 O(observed=>R(1-$e),assignedTies=>R($k eq 'selection'?.5:1-$e),separateSettings=>R($k eq 'shared'?.5:1-$e),contactEffect=>R($k eq 'influence'?1-2*$e:0))},
);
