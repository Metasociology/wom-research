use strict;use warnings FATAL=>'all';use Kit;use Args;use POSIX ();use List::Util qw(max);
run(
'F08.brokerage'=>sub{my($w,$t,$e,$u)=arity(shift,4);my @who=names($w);my $ego=at_name(\@who,$e);my $g=graph(\@who,[rows($t,2)]);my @near=sort {$a<=>$b} keys %{$g->[$ego]};my %open;
 for my $i(@near){for my $j(@near){$open{"$i $j"}=1 if $i<$j&&!$g->[$i]{$j}}}my $holes=keys %open;my @used=rows($u,2);for(@used){my($i,$j)=sort {$a<=>$b} map {at_name(\@who,$_)} @$_;need(delete $open{"$i $j"})}O(opportunities=>I($holes),used=>I(scalar @used))},
# Sums over pairs with the same human capital, which need no means. The unit is a power of two near the largest difference, so scaling is exact.
'F08.category'=>sub{my($t)=arity(shift,1);my %by;for(keyed($t,4)){my @v=(number($_->[2]),number($_->[3]));push @{$by{str($_->[1])}},\@v}
 my @g=values %by;my($p,$q)=map {my $k=$_;max(0,map {my $g=$_;map {abs $_->[$k]-$g->[0][$k]} @$g} @g)} 0,1;return O(correlation=>undef,value=>undef,slope=>$p?R(0):undef) unless $p&&$q;$_=2**POSIX::floor(log($_)/log 2) for $p,$q;
 my @s;for my $g(@g){my @in=([],[],[]);for my $i(0..$#$g){for my $j(0..$i-1){my $s=($g->[$i][0]-$g->[$j][0])/$p;my $t=($g->[$i][1]-$g->[$j][1])/$q;push @{$in[0]},$s*$s;push @{$in[1]},$t*$t;push @{$in[2]},$s*$t}}push @{$s[$_]},summed(@{$in[$_]})/@$g for 0..2}
 my($xx,$yy,$xy)=map {summed(@$_)} @s;my $r=$xy/sqrt($xx*$yy);O(correlation=>R($r),value=>R(abs $r),slope=>R($xy/$xx*($q/$p)))},
'F08.contingency'=>sub{my($t,$f)=arity(shift,2);my $few=whole($f);compare(map {[bit($_->[2]).' '.bit($_->[3]),whole($_->[1])>$few?1:0,share($_->[4])]} keyed($t,5))},
);
