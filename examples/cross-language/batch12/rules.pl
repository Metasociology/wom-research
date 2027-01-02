use strict;use warnings FATAL=>'all';use Kit;use Args;
sub sizes {[map {I($_)} sort {$a<=>$b} map {scalar @$_} @_]}
sub kind {my $s=count($_[0],2);need($s>0);$s}
sub ones {my $x=shift;my $k=0;while($x){$x&=$x-1;$k++}$k}
run(
'F02.structure'=>sub{my($w,$t)=arity(shift,2);my @who=names($w);my @ties=rows($t,3);my @hard=grep {kind($_->[2])==2} @ties;my $all=graph(\@who,\@ties);my $strong=graph(\@who,\@hard);my %every=map {$_=>1} 0..$#who;
 my $open=sub{my $g=shift;my $n=0;for my $s(@$strong){my @s=keys %$s;for my $b(@s){for my $c(@s){$n++ if $c<$b&&!$g->[$b]{$c}}}}I($n)};my @odd;
 for(@hard){my($i,$j)=map {at_name(\@who,$_)} @$_[0,1];next if grep {$all->[$j]{$_}} keys %{$all->[$i]};push @odd,[by_text(@who[$i,$j])] if keys(%{$strong->[$i]})+keys(%{$strong->[$j]})>2}
 my @g=components($strong,\%every);my $cliques=!grep {my $c=$_;grep {keys(%{$strong->[$_]})!=@$c-1} @$c} @g;
 O(forbidden=>$open->($all),strongForbidden=>$open->($strong),exceptions=>[map {[map {S($_)} @$_]} sort {$a->[0] cmp $b->[0]||$a->[1] cmp $b->[1]} @odd],groups=>sizes(components($all,\%every)),strongGroups=>sizes(@g),cliques=>B($cliques))},
'F02.transmission'=>sub{my($w,$t,$c,$s)=arity(shift,4);my @who=names($w);my @ties=rows($t,3);my $m=@ties;need($m<=12);my @kind=map {kind($_->[2])} @ties;my $p=number($c,0,1);need($p>0&&$p<1);my $steps=maybe($s,\&whole)//$m;graph(\@who,\@ties);
 my(%no,@e);for(@ties){my($i,$j)=map {at_name(\@who,$_)} @$_[0,1];for($i,$j){my $n=keys %no;$no{$_}//=$n}push @e,[@no{$i,$j}]}
 # Pairs in reach for every set of working ties. Then what each tie adds, without subtracting two totals.
 my(@reach,@ones);for my $set(0..(1<<$m)-1){$ones[$set]=ones($set);my @on=grep {$set>>$_&1} 0..$m-1;my @seen=map {1<<$_} 0..keys(%no)-1;
  for(my $k=0;$k<$steps;$k++){my @now=@seen;for(@on){my($i,$j)=@{$e[$_]};$now[$i]|=$seen[$j];$now[$j]|=$seen[$i]}my $same=!grep {$now[$_]!=$seen[$_]} 0..$#now;last if $same;@seen=@now}my $n=0;$n+=ones($_)-1 for @seen;push @reach,$n}
 my $chance=sub{my($k,$n)=@_;$p**$k*(1-$p)**($n-$k)};my @l=([],[],[]);
 for my $i(0..$m-1){push @{$l[$kind[$i]]},$p*summed(map {($reach[$_|1<<$i]-$reach[$_])/2*$chance->($ones[$_],$m-1)} grep {!($_>>$i&1)} 0..$#reach)}
 O(pairs=>R(summed(map {$reach[$_]/2*$chance->($ones[$_],$m)} 0..$#reach)),weakLoss=>R(mean(@{$l[1]})),strongLoss=>R(mean(@{$l[2]})))},
);
