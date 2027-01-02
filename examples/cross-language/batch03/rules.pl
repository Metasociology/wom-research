use strict;use warnings FATAL=>'all';use Kit;use Args;use Math::BigInt;
sub big {Math::BigInt->new($_[0])}
use constant D=>120;
sub times_ {my($p,$q)=@_;($p*$q)->brsft(D,10)}
sub unit {my $z=$_[0]->copy;$z->blsft(D,10)}
# The coefficients of det(tI-M) and of adj(tI-M)1 are whole numbers. Newton steps on t start above every root.
sub leading {my($w)=@_;my $n=@$w;return () unless $n;my @i=0..$n-1;my @m=map {my $i=$_;[map {big($i==$_?1:0)} @i]} @i;my(@c,@v);$c[$n]=big(1);
 for my $k(1..$n){my @a;my $trace=big(0);
  for my $i(@i){$v[$n-$k][$i]=big(0);$v[$n-$k][$i]+=$_ for @{$m[$i]};for my $j(@i){my $s=big(0);$s+=$m[$_][$j]*$w->[$i][$_] for grep {$w->[$i][$_]} @i;$a[$i][$j]=$s}$trace+=$a[$i][$i]}
  $c[$n-$k]=-$trace/$k;$a[$_][$_]+=$c[$n-$k] for @i;@m=@a}
 my($top)=sort {$b<=>$a} map {total(@$_)} @$w;my $t=unit(big($top));my $stride=2;my $small=big(10)**(D-70);
 while(1){my($p,$q)=(unit(big(1)),big(0));for my $e(reverse @i){$q=times_($q,$t)+$p;$p=times_($p,$t)+unit($c[$e])}
  $stride=1 if $p->is_neg; # a double step went past the leading root
  my $d=unit($p*$stride)/$q;$t-=$d;last if $d->copy->babs<=$small}
 my @y=map {my $i=$_;my $s=big(0);$s=times_($s,$t)+unit($v[$_][$i]) for reverse @i;$s} @i;my($max)=sort {$b<=>$a} @y;
 map {("".($_->copy->blsft(60,10)/$max))/1e60} @y}
run(
'C01.project'=>sub{my($r,$o)=arity(shift,2);my $year=whole($o);my @r=map {[str($_->[0]),str($_->[1]),whole($_->[2])]} rows($r,3);uniq(map {length($_->[0]).":$_->[0]$_->[2] $_->[1]"} @r);
 my %crew;for(@r){my($c,$p,$y)=@$_;$crew{$c}{$p}=1 if $y<=$year&&$y>=$year-2}my @n=by_text(keys %crew);need(@n>=1&&@n<=12);my(@w,@g,%on,@shared);
 for my $i(0..$#n){$g[$i]//={};$w[$i][$i]=0;for my $j($i+1..$#n){my $s=grep {$crew{$n[$j]}{$_}} keys %{$crew{$n[$i]}};$w[$i][$j]=$w[$j][$i]=$s;next unless $s;$g[$i]{$j}=$g[$j]{$i}=$on{$i}=$on{$j}=1;push @shared,[S($n[$i]),S($n[$j]),I($s)]}}
 my @c=components(\@g,\%on);return O(shared=>\@shared,centrality=>undef) if @c>1;my @k=sort {$a<=>$b} keys %on;my @v=(0)x@n;@v[@k]=leading([map {[@{$w[$_]}[@k]]} @k]);
 O(shared=>\@shared,centrality=>[map {[S($n[$_]),R($v[$_])]} 0..$#n])},
'C02.status'=>sub{my($casts,$o)=arity(shift,2);my $w=number($o,0);my %below;for(lst($casts)){my @s=names($_);for my $i(0..$#s){$below{$s[$i]}//={};$below{$s[$i]}{$_}=1 for @s[$i+1..$#s]}}
 my @n=by_text(keys %below);my $n=@n;need($n>=1&&$n<=12);my @m=map {my $i=$_;[(map {($i==$_?1:0)-($below{$n[$i]}{$n[$_]}?$w:0)} 0..$n-1),1]} 0..$n-1;
 for my $k(0..$n-1){need($m[$k][$k]>1e-12);for my $i(0..$n-1){my $f=$m[$i][$k]/$m[$k][$k];next if $i==$k||!$f;$m[$i][$_]-=$f*$m[$k][$_] for 0..$n}}
 [map {[S($n[$_]),R($m[$_][$n]/$m[$_][$_]),I(scalar keys %{$below{$n[$_]}})]} 0..$n-1]},
);
